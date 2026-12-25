import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../data/database.dart';
import '../../../data/providers.dart';
import '../../widgets/bento.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/money.dart';
import '../../widgets/units_scope.dart';
import '../dashboard/glance_logic.dart';
import '../../widgets/grouped.dart';
import '../../design/dates.dart';
import '../insights/insights_logic.dart';

final _month = DateFormat('MMMM');
final _monthYear = DateFormat('MMMM yyyy');

/// Fuel tab: cost per km and its trend up top, two small figures, then
/// fill-ups by month.
class FuelScreen extends ConsumerWidget {
  const FuelScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vehicle = ref.watch(activeVehicleProvider);
    if (vehicle == null) {
      return const GlassScaffold(
        body: SafeArea(
          child: EmptyState(
            title: 'Add a vehicle first',
            message: 'Fuel fill-ups are tracked per vehicle.',
          ),
        ),
      );
    }
    final logs = ref.watch(fuelLogsProvider(vehicle.id));
    return GlassScaffold(
      // Opened from the Home card it has a title bar like the other cards'.
      title: (ModalRoute.canPopOf(context) ?? false) ? 'Fuel' : null,
      body: logs.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, st) => SafeArea(
          child: EmptyState.error(
            title: "Couldn't load fuel logs",
            message: '$e',
          ),
        ),
        data: (entries) => TabPage(
          plate: vehicle.plate,
          title: 'Fuel',
          children: _content(context, vehicle, entries),
        ),
      ),
    );
  }

  List<Widget> _content(
    BuildContext context,
    Vehicle vehicle,
    List<FuelLog> entries,
  ) {
    if (entries.isEmpty) {
      final text = Theme.of(context).textTheme;
      return [
        BentoCard(
          onTap: () => context.push('/fuel/new?vehicle=${vehicle.id}'),
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('No fill-ups yet', style: text.titleMedium),
              const SizedBox(height: 4),
              Text(
                'Log a fill-up (or scan the receipt) to track what fuel '
                'costs per ${unitsOf(context).perDistance}.',
                style: text.bodySmall?.copyWith(fontSize: 14),
              ),
            ],
          ),
        ),
      ];
    }

    final now = DateTime.now();
    final sorted = [...entries]
      ..sort((a, b) {
        final d = b.date.compareTo(a.date);
        return d != 0 ? d : b.odometerKm.compareTo(a.odometerKm);
      });
    final byMonth = <DateTime, List<FuelLog>>{};
    for (final e in sorted) {
      byMonth.putIfAbsent(DateTime(e.date.year, e.date.month), () => []).add(e);
    }
    final thisYear = [
      for (final e in entries)
        if (e.date.year == now.year) e,
    ];
    final yearTotal = thisYear.fold<double>(0, (s, e) => s + e.totalCost);

    return [
      _CostPerKmCard(entries: entries),
      // As a tab, the round + is right there.
      if (ModalRoute.canPopOf(context) ?? false)
        PageAction(
          label: 'Add fill-up',
          path: '/fuel/new?vehicle=${vehicle.id}',
        )
      else
        const SizedBox(height: 12),
      BentoRow(
        left: _SmallStat(
          label: 'Efficiency',
          value: switch (litresPer100Km(entries)) {
            null => '–',
            final v => unitsOf(context).economy(v),
          },
          note: unitsOf(context).economyUnit,
        ),
        right: _SmallStat(
          label: 'Fuel this year',
          value: moneyOf(context).figure(yearTotal),
          prefix: moneyOf(context).symbol,
          note: thisYear.length == 1
              ? '1 fill-up'
              : '${thisYear.length} fill-ups',
        ),
      ),
      for (final MapEntry(key: month, value: logs) in byMonth.entries) ...[
        _MonthHeader(
          month.year == now.year
              ? _month.format(month)
              : _monthYear.format(month),
        ),
        BentoCard(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          child: Column(
            children: [
              for (var i = 0; i < logs.length; i++)
                _FillUpRow(
                  key: ValueKey(logs[i].id),
                  log: logs[i],
                  vehicleId: vehicle.id,
                  divider: i > 0,
                ),
            ],
          ),
        ),
      ],
    ];
  }
}

class _CostPerKmCard extends StatelessWidget {
  const _CostPerKmCard({required this.entries});
  final List<FuelLog> entries;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final units = unitsOf(context);
    final perKm = fuelCostPerKm(entries);
    final series = costPerKmSeries(entries);

    if (perKm == null) {
      return BentoCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CardLabel('Cost per ${units.perDistance}'),
            const SizedBox(height: 8),
            Text(
              'One more fill-up to work it out: cost per '
              '${units.perDistance} needs the distance between two full tanks.',
              style: text.bodyMedium,
            ),
          ],
        ),
      );
    }

    // Latest against the average of the ones before it.
    String? trend;
    if (series.length >= 3) {
      final before = series.sublist(0, series.length - 1);
      final avg = before.reduce((a, b) => a + b) / before.length;
      final change = (series.last - avg) / avg * 100;
      if (change.abs() < 1) {
        trend = 'Steady over ${series.length} fill-ups';
      } else {
        trend =
            '${change < 0 ? 'Down' : 'Up'} ${change.abs().round()}% on '
            'your average';
      }
    }

    return BentoCard(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CardLabel('Cost per ${units.perDistance}'),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: BigFigure(
                  moneyOf(context).perKm(units.costPer(perKm.perKm)),
                  prefix: moneyOf(context).symbol,
                  size: 58,
                ),
              ),
              Text(
                'over ${units.distance(perKm.distanceKm)}',
                style: text.bodySmall,
              ),
            ],
          ),
          if (trend != null) ...[
            const SizedBox(height: 6),
            Text(trend, style: text.bodySmall?.copyWith(fontSize: 13.5)),
          ],
          if (series.length >= 2) ...[
            const SizedBox(height: 14),
            Semantics(
              label:
                  'Cost per ${units.perDistance} over the last '
                  '${series.length} fill-ups',
              excludeSemantics: true,
              child: Sparkline(
                values: series,
                color: scheme.primary,
                height: 64,
                strokeWidth: 2,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _SmallStat extends StatelessWidget {
  const _SmallStat({
    required this.label,
    required this.value,
    required this.note,
    this.prefix,
  });
  final String label;
  final String value;
  final String note;
  final String? prefix;

  @override
  Widget build(BuildContext context) {
    return BentoCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CardLabel(label),
          const SizedBox(height: 14),
          BigFigure(value, prefix: prefix, size: 30),
          const SizedBox(height: 4),
          Text(note, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}

class _MonthHeader extends StatelessWidget {
  const _MonthHeader(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(4, 26, 4, 8),
    child: SectionLabel(text),
  );
}

class _FillUpRow extends StatelessWidget {
  const _FillUpRow({
    super.key,
    required this.log,
    required this.vehicleId,
    required this.divider,
  });
  final FuelLog log;
  final int vehicleId;
  final bool divider;

  @override
  Widget build(BuildContext context) {
    final station = log.station?.trim();
    final note = log.notes?.split('\n').first.trim();
    final subtitle = [
      fmtDayMonth.format(log.date),
      unitsOf(context).volume(log.liters),
      unitsOf(context).distance(log.odometerKm),
    ].join(' · ');
    return BentoListRow(
      title: station == null || station.isEmpty ? 'Fill-up' : station,
      subtitle: subtitle,
      note: note,
      value: moneyOf(context).text(log.totalCost),
      divider: divider,
      onTap: () => context.push('/fuel/${log.id}/edit?vehicle=$vehicleId'),
    );
  }
}
