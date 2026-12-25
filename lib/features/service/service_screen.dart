import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../data/database.dart';
import '../../../data/providers.dart';
import '../../theme.dart';
import '../../widgets/bento.dart';
import '../../widgets/card_expand.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/money.dart';
import '../../widgets/units_scope.dart';
import '../../widgets/grouped.dart';
import '../../design/dates.dart';
import 'service_due.dart';
import 'service_form_logic.dart';

/// History tab: what servicing has cost, then every visit on a timeline
/// with its odometer reading, newest first, one card per year.
class ServiceScreen extends ConsumerWidget {
  const ServiceScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vehicle = ref.watch(activeVehicleProvider);
    if (vehicle == null) {
      return const GlassScaffold(
        body: SafeArea(
          child: EmptyState(
            title: 'Add a vehicle first',
            message: 'Service history is tracked per vehicle.',
          ),
        ),
      );
    }
    final visits = ref.watch(serviceVisitsProvider(vehicle.id));
    return GlassScaffold(
      // Opened from Home's Service row it is named after that row.
      title: (ModalRoute.canPopOf(context) ?? false) ? 'Service' : null,
      body: visits.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, st) => SafeArea(
          child: EmptyState.error(
            title: "Couldn't load service visits",
            message: '$e',
          ),
        ),
        data: (entries) => TabPage(
          plate: vehicle.plate,
          title: 'History',
          children: _content(context, vehicle, entries),
        ),
      ),
    );
  }

  List<Widget> _content(
    BuildContext context,
    Vehicle vehicle,
    List<ServiceVisit> entries,
  ) {
    final text = Theme.of(context).textTheme;
    if (entries.isEmpty) {
      return [
        BentoCard(
          onTap: () => context.push('/service/new?vehicle=${vehicle.id}'),
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('No service records yet', style: text.titleMedium),
              const SizedBox(height: 4),
              Text(
                'Log a service or repair to start its history.',
                style: text.bodySmall?.copyWith(fontSize: 14),
              ),
            ],
          ),
        ),
      ];
    }

    final now = DateTime.now();
    final sorted = [...entries]..sort((a, b) => b.date.compareTo(a.date));
    final counting = {for (final v in currentDues(entries)) v.id};
    final byYear = <int, List<ServiceVisit>>{};
    for (final e in sorted) {
      byYear.putIfAbsent(e.date.year, () => []).add(e);
    }
    final paid = entries.fold<double>(
      0,
      (s, e) => s + (computeNetCost(e.cost, e.discount) ?? 0),
    );
    final saved = entries.fold<double>(0, (s, e) => s + (e.discount ?? 0));
    final costed = entries.where((e) => e.cost != null).length;
    final first = sorted.last.date.year;
    final last = sorted.first;
    final sinceLast = DateTime(now.year, now.month, now.day)
        .difference(DateTime(last.date.year, last.date.month, last.date.day))
        .inDays;

    return [
      BentoCard(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CardLabel('Paid since $first'),
            const SizedBox(height: 10),
            BigFigure(
              moneyOf(context).figure(paid),
              prefix: moneyOf(context).symbol,
              size: 52,
            ),
            const SizedBox(height: 6),
            Text(
              [
                entries.length == 1 ? '1 visit' : '${entries.length} visits',
                if (saved > 0) '${moneyOf(context).text(saved)} saved',
              ].join(' · '),
              style: text.bodySmall?.copyWith(fontSize: 13.5),
            ),
          ],
        ),
      ),
      // As a tab, the round + is right there.
      if (ModalRoute.canPopOf(context) ?? false)
        PageAction(
          label: 'Add service visit',
          path: '/service/new?vehicle=${vehicle.id}',
        )
      else
        const SizedBox(height: 12),
      BentoRow(
        left: BentoCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const CardLabel('Last visit'),
              const SizedBox(height: 14),
              sinceLast <= 0
                  ? const BigFigure('Today', size: 30)
                  : BigFigure(
                      '$sinceLast',
                      unit: sinceLast == 1 ? 'day ago' : 'days ago',
                      size: 30,
                    ),
              const SizedBox(height: 4),
              Text(visitTitle(last), style: text.bodySmall),
            ],
          ),
        ),
        right: BentoCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const CardLabel('Per visit'),
              const SizedBox(height: 14),
              costed == 0
                  ? const BigFigure('–', size: 30)
                  : BigFigure(
                      moneyOf(context).rounded(paid / costed),
                      prefix: moneyOf(context).symbol,
                      size: 30,
                    ),
              const SizedBox(height: 4),
              Text('on average', style: text.bodySmall),
            ],
          ),
        ),
      ),
      for (final MapEntry(key: year, value: visits) in byYear.entries) ...[
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 26, 4, 8),
          child: SectionLabel('$year'),
        ),
        BentoCard(
          padding: const EdgeInsets.fromLTRB(14, 8, 18, 8),
          child: Column(
            children: [
              for (var i = 0; i < visits.length; i++)
                // By visit, not by place: a new date moves it.
                _TimelineRow(
                  key: ValueKey(visits[i].id),
                  visit: visits[i],
                  vehicleId: vehicle.id,
                  counting: counting.contains(visits[i].id),
                  first: i == 0,
                  last: i == visits.length - 1,
                ),
            ],
          ),
        ),
      ],
    ];
  }
}

/// One visit: odometer on the left, a dot on the line, then what was done
/// and what it cost.
class _TimelineRow extends StatelessWidget {
  const _TimelineRow({
    super.key,
    required this.visit,
    required this.vehicleId,
    required this.counting,
    required this.first,
    required this.last,
  });
  final ServiceVisit visit;
  final int vehicleId;

  /// Its due point is the one that counts, not that of a later visit.
  final bool counting;
  final bool first;
  final bool last;

  @override
  Widget build(BuildContext context) =>
      LaunchSource(fill: solidGlass(context), builder: _row);

  Widget _row(BuildContext context, LaunchOrigin origin) {
    final theme = Theme.of(context);
    final text = theme.textTheme;
    final colors = MilewardColors.of(context);
    final scheme = theme.colorScheme;
    final e = visit;
    final discount = e.discount ?? 0;
    final note = e.notes?.split('\n').first.trim();

    return InkWell(
      onTap: () {
        CardLaunch.mark(origin);
        context.push('/service/${e.id}/edit?vehicle=$vehicleId');
      },
      borderRadius: BorderRadius.circular(12),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              width: 58,
              child: Padding(
                padding: const EdgeInsets.only(top: 14),
                child: e.odometerKm == null
                    ? const SizedBox.shrink()
                    : Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: unitsOf(context).figure(e.odometerKm!),
                              style: text.labelMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            TextSpan(
                              text: '\n${unitsOf(context).distanceUnit}',
                              style: text.labelSmall?.copyWith(
                                color: colors.secondaryLabel,
                              ),
                            ),
                          ],
                        ),
                        textAlign: TextAlign.right,
                      ),
              ),
            ),
            SizedBox(
              width: 30,
              child: CustomPaint(
                painter: _LinePainter(
                  line: colors.separator,
                  dot: scheme.primary,
                  top: !first,
                  bottom: !last,
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 13),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(visitTitle(e), style: text.bodyLarge),
                          const SizedBox(height: 2),
                          Text(
                            fmtDayMonth.format(e.date),
                            style: text.bodySmall,
                          ),
                          if (counting)
                            Text(
                              'Next ${[if (e.nextDueKm != null) unitsOf(context).distance(e.nextDueKm!), if (e.nextDueDate != null) fmtDate.format(e.nextDueDate!)].join(' or ')}',
                              style: text.bodySmall,
                            ),
                          if (note != null && note.isNotEmpty)
                            Text(
                              note,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: text.bodySmall,
                            ),
                        ],
                      ),
                    ),
                    if (e.cost != null) ...[
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            moneyOf(context).text(e.cost!),
                            style: text.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          if (discount > 0)
                            Text(
                              '${moneyOf(context).text(discount)} off',
                              style: text.bodySmall,
                            ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LinePainter extends CustomPainter {
  _LinePainter({
    required this.line,
    required this.dot,
    required this.top,
    required this.bottom,
  });
  final Color line;
  final Color dot;
  final bool top;
  final bool bottom;

  static const _dotY = 22.0;

  // The line stops at the ring's edge: the card behind is see-through.
  static const _gap = 5.5;

  @override
  void paint(Canvas canvas, Size size) {
    final x = size.width / 2;
    final stroke = Paint()
      ..color = line
      ..strokeWidth = 1.5;
    if (top) canvas.drawLine(Offset(x, 0), Offset(x, _dotY - _gap), stroke);
    if (bottom) {
      canvas.drawLine(Offset(x, _dotY + _gap), Offset(x, size.height), stroke);
    }
    canvas.drawCircle(
      Offset(x, _dotY),
      4.5,
      Paint()
        ..color = dot
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
  }

  @override
  bool shouldRepaint(_LinePainter old) =>
      old.top != top || old.bottom != bottom || old.dot != dot;
}
