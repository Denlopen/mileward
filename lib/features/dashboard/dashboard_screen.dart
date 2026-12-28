import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/database.dart';
import '../../data/providers.dart';
import '../../data/vehicle_kind.dart';
import '../../design/tint.dart';
import '../../theme.dart';
import '../../widgets/bento.dart';
import '../../widgets/money.dart';
import '../../design/units.dart';
import '../../widgets/units_scope.dart';
import '../../widgets/card_expand.dart';
import '../../widgets/glass_sheet.dart';
import '../../widgets/grouped.dart';
import '../insights/insights_logic.dart';
import '../tour/tour.dart';
import '../vehicles/theme_sheet.dart';
import 'due_items.dart';
import '../health/cover_logic.dart';
import '../../design/dates.dart';
import 'glance_logic.dart';
import '../service/service_due.dart';
import '../service/set_due_sheet.dart';
import '../health/tyre_glance.dart';
import '../health/warranty_form_screen.dart' show warrantyTypeLabel;

final _dayMonth = DateFormat('EEE d MMM');

/// Home: the car at a glance as cards of mixed sizes. The most urgent
/// item leads in the car's colour; tyres, cover, fuel and spending follow.
class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vehicles = ref.watch(vehiclesProvider);
    return GlassScaffold(
      body: vehicles.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => _LoadError(message: '$e'),
        data: (list) {
          final active = ref.watch(activeVehicleProvider);
          if (active == null) return const _NoCar();
          return _Home(vehicle: active, count: list.length);
        },
      ),
    );
  }
}

class _Home extends ConsumerWidget {
  const _Home({required this.vehicle, required this.count});
  final Vehicle vehicle;
  final int count;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final v = vehicle;
    final now = DateTime.now();
    final visits =
        ref.watch(serviceVisitsProvider(v.id)).value ?? const <ServiceVisit>[];
    final items = dueItems(
      visits: visits,
      odometerKm: v.odometerKm,
      insurances: ref.watch(insurancesProvider(v.id)).value ?? const [],
      roadTaxes: ref.watch(roadTaxesProvider(v.id)).value ?? const [],
      now: now,
    );
    final tyres = ref.watch(tyresProvider(v.id)).value ?? const <Tyre>[];
    final fuel = ref.watch(fuelLogsProvider(v.id)).value ?? const <FuelLog>[];
    final warranties =
        ref.watch(warrantiesProvider(v.id)).value ?? const <Warranty>[];

    final warrantyNews = warrantyAlerts(warranties, now);

    return TabPage(
      plate: v.plate,
      title: v.nickname ?? v.model,
      subtitle: unitsOf(context).distance(v.odometerKm),
      onTitleTap: () => _showCarSheet(context, ref, v),
      trailing: TourSpot(TourStop.more, child: const _MoreButton()),
      children: [
        // What gets used most comes first: fuel, then what is due next.
        _FuelCard(logs: fuel, vehicleId: v.id, now: now),
        const SizedBox(height: 12),
        TourSpot(
          TourStop.due,
          child: _DueCard(items: items, vehicle: v, now: now, visits: visits),
        ),
        for (final w in warrantyNews) ...[
          const SizedBox(height: 12),
          _AlertStrip(
            title: isPast(w.expiryDate, now)
                ? '${w.description ?? warrantyTypeLabel(w.warrantyType)} warranty ended'
                : '${w.description ?? warrantyTypeLabel(w.warrantyType)} warranty ends soon',
            detail: [?w.provider, fmtDate.format(w.expiryDate)].join(' · '),
            caution: !isPast(w.expiryDate, now),
            onTap: () => context.push('/warranty/${w.id}/edit?vehicle=${v.id}'),
          ),
        ],
        const SizedBox(height: 12),
        BentoRow(
          left: _TyreCard(
            kind: VehicleKind.of(v.vehicleType),
            tyres: tyres,
            vehicleId: v.id,
            now: now,
          ),
          right: _SpendingCard(vehicle: v),
        ),
      ],
    );
  }
}

/// Switch car, edit it, change its colour, or add another.
void _showCarSheet(BuildContext context, WidgetRef ref, Vehicle active) {
  showGlassSheet<void>(
    context,
    builder: (sheet) {
      final vehicles = ref.read(vehiclesProvider).value ?? const <Vehicle>[];
      final scheme = Theme.of(sheet).colorScheme;
      void go(String path) {
        Navigator.of(sheet).pop();
        context.push(path);
      }

      return GlassSheet(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            GroupedList(
              children: [
                for (final v in vehicles)
                  GroupedTile(
                    leading: Container(
                      width: 22,
                      height: 22,
                      decoration: BoxDecoration(
                        color: v.paintArgb != null
                            ? Color(v.paintArgb!)
                            : seedFor(v),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: scheme.outlineVariant,
                          width: 0.5,
                        ),
                      ),
                    ),
                    title: v.nickname ?? '${v.make} ${v.model}',
                    subtitle: [
                      v.plate,
                      if (v.year != null) '${v.year}',
                      ?v.paintName,
                    ].join(' · '),
                    trailing: v.id == active.id
                        ? Icon(Icons.check_rounded, color: scheme.primary)
                        : const SizedBox(width: 24),
                    onTap: () {
                      ref.read(selectedVehicleIdProvider.notifier).select(v.id);
                      Navigator.of(sheet).pop();
                    },
                  ),
                GroupedTile(
                  icon: Icons.add_rounded,
                  title: 'Add vehicle',
                  onTap: () => go('/vehicles/new'),
                ),
              ],
            ),
            const Divider(height: 17),
            GroupedList(
              children: [
                GroupedTile(
                  icon: Icons.edit_outlined,
                  title: 'Edit details',
                  onTap: () => go('/vehicles/${active.id}/edit'),
                ),
                GroupedTile(
                  icon: Icons.palette_outlined,
                  title: 'Theme colour',
                  onTap: () {
                    Navigator.of(sheet).pop();
                    showThemeSheet(context, active);
                  },
                ),
              ],
            ),
          ],
        ),
      );
    },
  );
}

/// Page, add route and action label for each kind of due item.
(String, String, String) _dueMeta(DueKind k) => switch (k) {
  DueKind.service => ('/history/log', '/service/new', 'Log service'),
  DueKind.insurance => ('/insurance', '/insurance/new', 'Renew'),
  DueKind.roadTax => ('/road-tax', '/road-tax/new', 'Renew'),
};

/// Services listed under the lead; the rest are in the history.
const _kServiceRows = 2;

/// Everything with a due date in one card: the most urgent item leads, the
/// others are rows under it.
class _DueCard extends StatelessWidget {
  const _DueCard({
    required this.items,
    required this.vehicle,
    required this.now,
    required this.visits,
  });
  final List<DueItem> items;
  final Vehicle vehicle;
  final DateTime now;

  /// To pick from when a service has no due point.
  final List<ServiceVisit> visits;

  @override
  Widget build(BuildContext context) {
    final lead = items.firstOrNull;
    final services = [
      for (final it in items)
        if (it.kind == DueKind.service && it != lead) it,
    ];
    final more = services.length - _kServiceRows;
    final rest = <(DueKind, DueItem?)>[
      for (final k in const [DueKind.insurance, DueKind.roadTax])
        if (k != lead?.kind &&
            // Already named with the insurance.
            !(k == DueKind.roadTax && items.any((it) => it.withRoadTax)))
          (k, items.where((it) => it.kind == k).firstOrNull),
      for (final it in services.take(_kServiceRows)) (DueKind.service, it),
      if (services.isEmpty && lead?.kind != DueKind.service)
        (DueKind.service, null),
    ];
    final logged = latestOfEach(visits);
    // With no service counting down, the Service row already offers this.
    final unset = items.any((it) => it.kind == DueKind.service)
        ? logged.where((v) => !hasDue(v)).toList()
        : const <ServiceVisit>[];
    return BentoCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (lead == null)
            const _NothingDue()
          else
            _LeadItem(item: lead, vehicle: vehicle, now: now),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 4),
            child: Column(
              children: [
                for (final (i, (k, it)) in rest.indexed)
                  _DueRow(
                    kind: k,
                    item: it,
                    vehicleId: vehicle.id,
                    now: now,
                    services: logged,
                    // A red lead already ends in a hard edge.
                    divider: i > 0 || lead?.urgency != DueUrgency.overdue,
                  ),
                if (more > 0)
                  BentoListRow(
                    title: more == 1 ? '1 more service' : '$more more services',
                    muted: true,
                    divider: true,
                    onTap: () =>
                        context.push('/history/log?vehicle=${vehicle.id}'),
                  ),
                if (unset.isNotEmpty)
                  BentoListRow(
                    title: 'Set another due date',
                    muted: true,
                    divider: true,
                    onTap: () => showSetDueSheet(
                      context,
                      vehicleId: vehicle.id,
                      services: unset,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The most urgent item, with a ring showing how far through its period it
/// is. Quiet until it is overdue, then red; its action only shows once it
/// is nearly due.
class _LeadItem extends StatelessWidget {
  const _LeadItem({
    required this.item,
    required this.vehicle,
    required this.now,
  });
  final DueItem item;
  final Vehicle vehicle;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final colors = MilewardColors.of(context);
    final (page, add, action) = _dueMeta(item.kind);
    final overdue = item.urgency == DueUrgency.overdue;
    final fg = overdue ? Colors.white : scheme.onSurface;
    final soft = overdue
        ? Colors.white.withValues(alpha: 0.85)
        : colors.secondaryLabel;
    final accent = overdue ? Colors.white : scheme.primary;

    final units = unitsOf(context);
    // Days when dated; distance for a km-only service or one already over.
    final kmOver = (item.kmLeft ?? 0) < 0;
    final days = kmOver ? null : item.daysFrom(now);
    final String figure;
    final String unit;
    if (days != null) {
      figure = '${days.abs()}';
      unit = switch (days) {
        0 => 'today',
        1 => 'day',
        -1 => 'day late',
        < 0 => 'days late',
        _ => 'days',
      };
    } else {
      final km = item.kmLeft ?? 0;
      figure = units.figure(km.abs());
      unit = km < 0 ? '${units.distanceUnit} over' : units.distanceUnit;
    }

    final String label = switch (item.kind) {
      DueKind.service =>
        overdue ? '${item.name} overdue' : '${item.name} due in',
      DueKind.insurance =>
        overdue
            ? '${item.name} expired'
            : '${item.name} ${item.withRoadTax ? 'end' : 'ends'} in',
      DueKind.roadTax => overdue ? 'Road tax expired' : 'Road tax ends in',
    };

    final String meta;
    if (item.kind == DueKind.service) {
      final km = item.kmLeft;
      meta = [
        if (item.date != null) _dayMonth.format(item.date!),
        if (km != null && days != null)
          km < 0 ? '${units.distance(-km)} over' : 'or ${units.distance(km)}',
      ].join(' · ');
    } else {
      meta = [?item.note, _dayMonth.format(item.date!)].join(' · ');
    }
    final progress = overdue ? 1.0 : dueProgress(item, now);

    return BentoCard.section(
      color: overdue ? colors.danger : Colors.transparent,
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
      onTap: () => context.push('$page?vehicle=${vehicle.id}'),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CardLabel(label, color: soft),
                const SizedBox(height: 10),
                BigFigure(
                  figure,
                  unit: unit,
                  size: 44,
                  color: fg,
                  unitColor: soft,
                ),
                if (meta.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    meta,
                    style: Theme.of(context).textTheme.bodySmall
                        ?.copyWith(color: soft, fontSize: 13.5),
                  ),
                ],
                if (item.urgency != DueUrgency.later) ...[
                  const SizedBox(height: 10),
                  CardButton(
                    label: action,
                    path:
                        '$add?vehicle=${vehicle.id}'
                        '${item.kind == DueKind.service ? '&type=${Uri.encodeQueryComponent(item.visit?.type ?? '')}' : '&renew=1'}',
                    style: FilledButton.styleFrom(
                      backgroundColor: accent.withValues(
                        alpha: overdue ? 0.18 : 0.12,
                      ),
                      foregroundColor: accent,
                      elevation: 0,
                      minimumSize: const Size(0, 40),
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (progress != null) ...[
            const SizedBox(width: 12),
            Semantics(
              label: '${(progress * 100).round()}% of the way to due',
              excludeSemantics: true,
              child: ProgressRing(
                fraction: progress,
                color: accent,
                track: accent.withValues(alpha: overdue ? 0.25 : 0.14),
                child: Text(
                  '${(progress * 100).round()}%',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: fg,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _AlertStrip extends StatelessWidget {
  const _AlertStrip({
    required this.title,
    required this.detail,
    required this.onTap,
    this.caution = false,
  });
  final String title;
  final String detail;
  final VoidCallback onTap;
  final bool caution;

  @override
  Widget build(BuildContext context) {
    final colors = MilewardColors.of(context);
    final theme = Theme.of(context);
    final dot = caution ? colors.caution : colors.danger;
    return BentoCard(
      color: Color.alphaBlend(dot.withValues(alpha: 0.12), colors.glass),
      padding: const EdgeInsets.fromLTRB(18, 13, 12, 13),
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: dot, shape: BoxShape.circle),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (detail.isNotEmpty)
                  Text(detail, style: theme.textTheme.bodySmall),
              ],
            ),
          ),
          Icon(
            Icons.chevron_right,
            size: 20,
            color: colors.secondaryLabel.withValues(alpha: 0.5),
          ),
        ],
      ),
    );
  }
}

class _NothingDue extends StatelessWidget {
  const _NothingDue();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Nothing due yet', style: theme.textTheme.titleMedium),
          const SizedBox(height: 4),
          Text(
            'Service, insurance and road tax dates appear here once you '
            'log them.',
            style: theme.textTheme.bodySmall?.copyWith(fontSize: 14),
          ),
        ],
      ),
    );
  }
}

/// Tall card: the vehicle from above with tyres coloured by age.
class _TyreCard extends StatelessWidget {
  const _TyreCard({
    required this.kind,
    required this.tyres,
    required this.vehicleId,
    required this.now,
  });
  final VehicleKind kind;
  final List<Tyre> tyres;
  final int vehicleId;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final byWheel = tyresByWheel(tyres);
    final fitted = byWheel.values.toList();
    final attention = fitted.where((t) => tyreWear(t, now) != Wear.ok).length;

    return BentoCard(
      onTap: () => context.push('/tyres?vehicle=$vehicleId'),
      semanticLabel: fitted.isEmpty
          ? 'Tyres: none tracked yet'
          : attention == 0
          ? 'Tyres: none need attention'
          : 'Tyres: $attention need${attention == 1 ? 's' : ''} attention',
      child: TyreGlance(kind: kind, tyres: tyres, now: now),
    );
  }
}

/// One line of the due card: time left on insurance, road tax or the next
/// service, or a way to start tracking it.
class _DueRow extends StatelessWidget {
  const _DueRow({
    required this.kind,
    required this.item,
    required this.vehicleId,
    required this.now,
    required this.services,
    required this.divider,
  });
  final DueKind kind;
  final DueItem? item;
  final int vehicleId;
  final DateTime now;

  /// The latest visit of each, to pick from when none has a due point.
  final List<ServiceVisit> services;
  final bool divider;

  @override
  Widget build(BuildContext context) {
    final colors = MilewardColors.of(context);
    final (page, add, _) = _dueMeta(kind);
    final it = item;
    final label =
        it?.name ??
        switch (kind) {
          DueKind.service => 'Service',
          DueKind.insurance => 'Insurance',
          DueKind.roadTax => 'Road tax',
        };
    if (it == null && kind == DueKind.service && services.isNotEmpty) {
      // Never guessed: the owner says which service, and when.
      return BentoListRow(
        title: label,
        subtitle: 'No due date',
        value: 'Set',
        muted: true,
        divider: divider,
        onTap: () =>
            showSetDueSheet(context, vehicleId: vehicleId, services: services),
      );
    }
    if (it == null) {
      return BentoListRow(
        title: label,
        subtitle: 'Not tracked yet',
        value: 'Add',
        muted: true,
        divider: divider,
        onTap: () => context.push('$add?vehicle=$vehicleId'),
      );
    }
    // A service can be due by distance alone.
    final days = it.daysFrom(now);
    final late = it.urgency == DueUrgency.overdue;
    return BentoListRow(
      title: label,
      subtitle: kind == DueKind.service
          ? _serviceNote(it, unitsOf(context), late: late)
          : [?it.note, fmtDayMonth.format(it.date!)].join(' · '),
      value: late
          ? (kind == DueKind.service ? 'Overdue' : 'Expired')
          : days == null
          ? unitsOf(context).distance(it.kmLeft ?? 0)
          : '$days ${days == 1 ? 'day' : 'days'}',
      dot: switch (it.urgency) {
        DueUrgency.overdue => colors.danger,
        DueUrgency.soon => colors.caution,
        DueUrgency.later => colors.ok,
      },
      danger: late,
      divider: divider,
      onTap: () => context.push('$page?vehicle=$vehicleId'),
    );
  }
}

/// The service row's small line: the distance left as well as the days, or
/// how far over it is.
String _serviceNote(DueItem it, Units units, {required bool late}) {
  final km = it.kmLeft;
  if (km != null && km < 0) return '${units.distance(-km)} over';
  if (!late && km != null && it.date != null) return 'or ${units.distance(km)}';
  return it.date == null ? 'until due' : fmtDayMonth.format(it.date!);
}

/// First on Home: log a fill-up in one tap, with cost per km and its trend.
/// The card itself opens the fill-up log, once there is one.
class _FuelCard extends StatelessWidget {
  const _FuelCard({
    required this.logs,
    required this.vehicleId,
    required this.now,
  });
  final List<FuelLog> logs;
  final int vehicleId;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final series = costPerKmSeries(logs);
    final perKm = fuelCostPerKm(logs);
    final per100 = litresPer100Km(logs);
    final units = unitsOf(context);

    final button = CardButton(
      label: 'Log fill-up',
      path: '/fuel/new?vehicle=$vehicleId',
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(50),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
    );

    // The lead card: tinted with the car's colour, and the trend runs off
    // both edges behind the button.
    return BentoCard(
      hasButton: true,
      // With nothing logged there is no log to open: only the button works.
      onTap: logs.isEmpty ? null : () => context.push('/fuel/log'),
      padding: EdgeInsets.zero,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              scheme.primary.withValues(alpha: 0.20),
              scheme.primary.withValues(alpha: 0.05),
            ],
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const CardLabel('Fuel'),
                  if (perKm == null) ...[
                    const SizedBox(height: 8),
                    Text(
                      logs.isEmpty
                          ? 'Log fill-ups to see cost per ${units.perDistance}'
                          : 'One more fill-up to see cost per '
                                '${units.perDistance}',
                      style: text.bodyMedium,
                    ),
                  ] else ...[
                    const SizedBox(height: 12),
                    BigFigure(
                      moneyOf(context).perKm(units.costPer(perKm.perKm)),
                      unit: '${moneyOf(context).symbol}/${units.distanceUnit}',
                      size: 60,
                    ),
                  ],
                  if (logs.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      [
                        'Filled up ${_ago(logs, now)}',
                        if (per100 != null)
                          '${units.economy(per100)} ${units.economyUnit}',
                      ].join(' · '),
                      style: text.bodySmall?.copyWith(fontSize: 13.5),
                    ),
                  ],
                ],
              ),
            ),
            if (series.length >= 2)
              Stack(
                children: [
                  Semantics(
                    label: 'Cost per ${units.perDistance} trend',
                    excludeSemantics: true,
                    child: Sparkline(
                      values: series,
                      color: scheme.primary,
                      height: 60,
                      strokeWidth: 2,
                      bleed: 78,
                    ),
                  ),
                  Positioned(left: 20, right: 20, bottom: 18, child: button),
                ],
              )
            else
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 18),
                child: button,
              ),
          ],
        ),
      ),
    );
  }

  static String _ago(List<FuelLog> logs, DateTime now) {
    final last = logs.map((l) => l.date).reduce((a, b) => a.isAfter(b) ? a : b);
    return switch (-daysUntil(last, now)) {
      <= 0 => 'today',
      1 => 'yesterday',
      final d => '$d days ago',
    };
  }
}

/// This year's total with a bar per month; links to Insights.
class _SpendingCard extends ConsumerWidget {
  const _SpendingCard({required this.vehicle});
  final Vehicle vehicle;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final fuel = ref.watch(fuelLogsProvider(vehicle.id)).value;
    final service = ref.watch(serviceVisitsProvider(vehicle.id)).value;
    final insurance = ref.watch(insurancesProvider(vehicle.id)).value;
    final roadTax = ref.watch(roadTaxesProvider(vehicle.id)).value;
    if (fuel == null ||
        service == null ||
        insurance == null ||
        roadTax == null) {
      return const BentoCard(child: CardLabel('Spent this year'));
    }
    final now = DateTime.now();
    final year = summarize(
      collectCosts(
        fuelLogs: fuel,
        serviceVisits: service,
        insurances: insurance,
        roadTaxes: roadTax,
      ),
      year: now.year,
    );

    final scheme = Theme.of(context).colorScheme;
    final peak = year.byMonth.fold<double>(0, math.max);
    return BentoCard(
      onTap: () => context.push('/insights'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const CardLabel('Spent this year'),
          const SizedBox(height: 12),
          BigFigure(
            // Half a card has no room for cents.
            moneyOf(context).rounded(year.total),
            prefix: moneyOf(context).symbol,
            size: 30,
          ),
          const SizedBox(height: 14),
          // The bars take whatever height the card beside this one gives.
          Expanded(
            child: Semantics(
              label: 'Spending by month, this month highlighted',
              excludeSemantics: true,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 64),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    for (var m = 0; m < 12; m++) ...[
                      if (m > 0) const SizedBox(width: 4),
                      Expanded(
                        child: FractionallySizedBox(
                          heightFactor: peak <= 0
                              ? 0.08
                              : math.max(0.08, year.byMonth[m] / peak),
                          alignment: Alignment.bottomCenter,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: m == now.month - 1
                                  ? scheme.primary
                                  : scheme.primary.withValues(alpha: 0.28),
                              borderRadius: BorderRadius.circular(3),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Home when setup was skipped. Until then the welcome is over it.
class _NoCar extends StatelessWidget {
  const _NoCar();

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
        children: [
          const Align(alignment: Alignment.centerRight, child: _MoreButton()),
          const SizedBox(height: 10),
          BentoCard(
            padding: const EdgeInsets.fromLTRB(22, 22, 22, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('No vehicle yet', style: text.titleLarge),
                const SizedBox(height: 6),
                Text(
                  'Add one to log fuel and services, and to see what is due.',
                  style: text.bodyMedium?.copyWith(
                    color: MilewardColors.of(context).secondaryLabel,
                  ),
                ),
                const SizedBox(height: 16),
                LaunchSource(
                  radius: 24,
                  builder: (context, origin) => FilledButton(
                    onPressed: () {
                      CardLaunch.mark(origin);
                      context.push('/setup');
                    },
                    child: const Text('Add your vehicle'),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Center(
            child: LaunchSource(
              radius: 24,
              fill: groundBehindCards(context),
              bare: true,
              builder: (context, origin) => TextButton(
                onPressed: () {
                  CardLaunch.mark(origin);
                  context.push('/backup-restore');
                },
                style: TextButton.styleFrom(minimumSize: const Size(64, 48)),
                child: const Text('Restore a backup'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MoreButton extends StatelessWidget {
  const _MoreButton();

  @override
  Widget build(BuildContext context) => LaunchSource(
    radius: 24,
    fill: groundBehindCards(context),
    bare: true,
    builder: (context, origin) => IconButton(
      tooltip: 'More',
      icon: const Icon(Icons.more_horiz_rounded),
      onPressed: () {
        CardLaunch.mark(origin);
        context.push('/more');
      },
    ),
  );
}

class _LoadError extends StatelessWidget {
  const _LoadError({required this.message});
  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              "Couldn't open your logbook",
              style: theme.textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              message,
              style: theme.textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
