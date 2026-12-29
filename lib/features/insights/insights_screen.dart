import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/providers.dart';
import '../../widgets/bento.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/money.dart';
import '../../widgets/units_scope.dart';
import '../service/service_form_logic.dart' show serviceVisitTypeLabel;
import 'care_score.dart';
import '../../widgets/grouped.dart';
import 'insights_logic.dart';
import '../../widgets/spring_card.dart';
import '../../widgets/text_fit.dart';

/// Where the active vehicle's money goes: totals by category, service
/// spend by type, spend over time and fuel cost per km.
class InsightsScreen extends ConsumerStatefulWidget {
  const InsightsScreen({super.key});

  @override
  ConsumerState<InsightsScreen> createState() => _InsightsScreenState();
}

class _InsightsScreenState extends ConsumerState<InsightsScreen> {
  /// Selected year; null means all time.
  int? _year;

  @override
  Widget build(BuildContext context) {
    final vehicle = ref.watch(activeVehicleProvider);
    if (vehicle == null) {
      return GlassScaffold(
        title: 'Insights',
        body: const EmptyState(
          title: 'Add a vehicle first',
          message: 'Insights show what a vehicle costs you to run.',
        ),
      );
    }

    final fuel = ref.watch(fuelLogsProvider(vehicle.id));
    final service = ref.watch(serviceVisitsProvider(vehicle.id));
    final insurance = ref.watch(insurancesProvider(vehicle.id));
    final roadTax = ref.watch(roadTaxesProvider(vehicle.id));
    final sources = [fuel, service, insurance, roadTax];

    Widget body;
    final error = sources.where((s) => s.hasError).firstOrNull;
    if (error != null) {
      body = EmptyState.error(
        title: "Couldn't load insights",
        message: '${error.error}',
      );
    } else if (sources.any((s) => s.value == null)) {
      body = const Center(child: CircularProgressIndicator());
    } else {
      final items = collectCosts(
        fuelLogs: fuel.value!,
        serviceVisits: service.value!,
        insurances: insurance.value!,
        roadTaxes: roadTax.value!,
      );
      final years = yearsWithCosts(items);
      if (years.isEmpty && service.value!.isEmpty) {
        body = const EmptyState(
          title: 'No costs yet',
          message:
              'Log fuel, services, insurance or road tax with a cost to '
              'see where your money goes.',
        );
      } else {
        // A year that no longer has costs (record deleted) falls back.
        final year = years.contains(_year) ? _year : null;
        body = _InsightsBody(
          care: computeCareScore(
            vehicle: vehicle,
            visits: service.value!,
            now: DateTime.now(),
          ),
          years: years,
          year: year,
          summary: summarize(items, year: year),
          perKm: fuelCostPerKm(fuel.value!, year: year),
          onYear: (y) => setState(() => _year = y),
        );
      }
    }

    return GlassScaffold(title: 'Insights', body: body);
  }
}

class _InsightsBody extends StatelessWidget {
  const _InsightsBody({
    required this.care,
    required this.years,
    required this.year,
    required this.summary,
    required this.perKm,
    required this.onYear,
  });

  final CareScoreResult care;
  final List<int> years;
  final int? year;
  final InsightsSummary summary;
  final ({double perKm, int distanceKm})? perKm;
  final ValueChanged<int?> onYear;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    // Grey caps heading and a white rounded group, as on the other tabs.
    Widget section(String title) => Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 7),
      child: SectionLabel(title),
    );
    Widget group(List<Widget> children) => BentoCard(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    );

    return PullToClose(
      builder: (context, physics, controller) => ListView(
        controller: controller,
        physics: physics,
        padding: EdgeInsets.fromLTRB(
          20,
          8,
          20,
          32 + MediaQuery.paddingOf(context).bottom,
        ),
        children: [
          _CareCard(care: care),
          const SizedBox(height: 16),
          if (years.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                'No costs yet. Log fuel, services, insurance or road tax '
                'with a cost to see where your money goes.',
                style: theme.textTheme.bodySmall?.copyWith(fontSize: 14),
              ),
            )
          else ...[
            // Period filter
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  ChoiceChip(
                    label: const Text('All time'),
                    selected: year == null,
                    onSelected: (_) => onYear(null),
                  ),
                  for (final y in years) ...[
                    const SizedBox(width: 8),
                    ChoiceChip(
                      label: Text('$y'),
                      selected: year == y,
                      onSelected: (_) => onYear(y),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Total cost of ownership
            BentoCard(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    year == null
                        ? 'Total spent, all time'
                        : 'Total spent in $year',
                    style: theme.textTheme.bodySmall?.copyWith(fontSize: 13.5),
                  ),
                  const SizedBox(height: 4),
                  // Shrinks for millions of rupiah.
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      moneyOf(context).text(summary.total),
                      key: const Key('insights-total'),
                      style: theme.textTheme.displaySmall?.copyWith(
                        fontSize: 44,
                        fontWeight: FontWeight.w200,
                        letterSpacing: -1.8,
                      ),
                    ),
                  ),
                  if (perKm != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      'Fuel: ${moneyOf(context).symbol} '
                      '${moneyOf(context).perKm(unitsOf(context).costPer(perKm!.perKm))} '
                      'per ${unitsOf(context).perDistance} over '
                      '${unitsOf(context).distance(perKm!.distanceKm)}',
                      key: const Key('insights-per-km'),
                      style: theme.textTheme.bodyMedium,
                    ),
                  ],
                ],
              ),
            ),
            if (summary.missingCostCount > 0)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  summary.missingCostCount == 1
                      ? '1 record has no cost and is not counted.'
                      : '${summary.missingCostCount} records have no cost and '
                            'are not counted.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),

            if (summary.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 24),
                child: Text(
                  'No costs recorded in this period.',
                  style: theme.textTheme.bodySmall?.copyWith(fontSize: 14),
                ),
              )
            else ...[
              section('By category'),
              group([
                for (final e in summary.byCategory.entries)
                  _ShareRow(
                    label: e.key.label,
                    value: e.value,
                    of: summary.total,
                  ),
              ]),

              if (summary.serviceByType.isNotEmpty) ...[
                section('Service & repairs by type'),
                group([
                  for (final e in summary.serviceByType.entries)
                    _ShareRow(
                      label: serviceVisitTypeLabel(e.key),
                      value: e.value,
                      of: summary.byCategory[CostCategory.service]!,
                    ),
                ]),
              ],

              section(year == null ? 'Spend by year' : 'Spend by month'),
              group([
                _Bars(
                  labels: year == null
                      ? [for (final y in summary.byYear.keys) '$y']
                      : const [
                          'J',
                          'F',
                          'M',
                          'A',
                          'M',
                          'J',
                          'J',
                          'A',
                          'S',
                          'O',
                          'N',
                          'D',
                        ],
                  values: year == null
                      ? summary.byYear.values.toList()
                      : summary.byMonth,
                ),
              ]),
            ],
          ],
        ],
      ),
    );
  }
}

/// Today's care score; not affected by the year filter.
class _CareCard extends StatelessWidget {
  const _CareCard({required this.care});

  final CareScoreResult care;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: scheme.onSurfaceVariant,
    );

    final List<Widget> content = switch (care) {
      CareNotEnoughHistory() => [
        Text('Not enough history yet', style: theme.textTheme.titleMedium),
        const SizedBox(height: 4),
        Text(
          'Log the next service when it is done to see whether it was on '
          'time.',
          style: theme.textTheme.bodyMedium,
        ),
      ],
      CareNoDueDates() => [
        Text('No due dates yet', style: theme.textTheme.titleMedium),
        const SizedBox(height: 4),
        Text(
          'Add when the next one is due to a service visit to see whether '
          'this vehicle is serviced on time.',
          style: theme.textTheme.bodyMedium,
        ),
      ],
      CareScore(
        :final score,
        :final label,
        :final onTime,
        :final intervals,
        :final overdue,
      ) =>
        [
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                '$score',
                key: const Key('care-score'),
                style: theme.textTheme.displaySmall?.copyWith(
                  fontWeight: FontWeight.w300,
                  letterSpacing: -1.2,
                  color: scheme.primary,
                ),
              ),
              Text(' / 100', style: theme.textTheme.titleMedium),
              const Spacer(),
              Text(label, style: theme.textTheme.titleMedium),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '$onTime of $intervals services on time',
            style: theme.textTheme.bodyMedium,
          ),
          Text(
            overdue ? 'A service is overdue' : 'Service is up to date',
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: 8),
          Text(
            '$kCarePunctualityPoints points for servicing by the due '
            'date (plus ${(kCareGrace * 100).round()}% grace), '
            '$kCareUpToDatePoints for not being overdue today.',
            style: muted,
          ),
        ],
    };

    return BentoCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Care score · today', style: muted),
          const SizedBox(height: 4),
          ...content,
        ],
      ),
    );
  }
}

/// A labelled amount with a bar showing its share of [of].
class _ShareRow extends StatelessWidget {
  const _ShareRow({required this.label, required this.value, required this.of});

  final String label;
  final double value;
  final double of;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final share = of > 0 ? value / of : 0.0;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SideBySide(
            gap: 0,
            align: WrapCrossAlignment.center,
            left: Text(label, style: theme.textTheme.bodyLarge),
            right: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  moneyOf(context).text(value),
                  style: theme.textTheme.bodyLarge,
                ),
                SizedBox(
                  width: MediaQuery.textScalerOf(context).scale(48),
                  child: Text(
                    '${(share * 100).round()}%',
                    textAlign: TextAlign.end,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: share,
              minHeight: 6,
              backgroundColor: theme.colorScheme.primaryContainer,
            ),
          ),
        ],
      ),
    );
  }
}

/// Simple vertical bar chart; no chart package needed.
class _Bars extends StatelessWidget {
  const _Bars({required this.labels, required this.values});

  final List<String> labels;
  final List<double> values;

  static const _maxHeight = 120.0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final max = values.fold<double>(0, (m, v) => v > m ? v : m);
    return ConstrainedBox(
      // Taller when the labels are.
      constraints: const BoxConstraints(minHeight: _maxHeight + 24),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (var i = 0; i < values.length; i++)
            Expanded(
              child: Tooltip(
                message: '${labels[i]}: ${moneyOf(context).text(values[i])}',
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      height: max > 0 ? _maxHeight * values[i] / max : 0,
                      // A lone bar shouldn't stretch across the screen.
                      constraints: const BoxConstraints(maxWidth: 40),
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primary,
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(4),
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(labels[i], style: theme.textTheme.labelSmall),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
