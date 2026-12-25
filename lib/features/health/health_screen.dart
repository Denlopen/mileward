import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/database.dart';
import '../../data/providers.dart';
import '../../data/vehicle_kind.dart';
import '../../theme.dart';
import '../../widgets/bento.dart';
import '../../widgets/card_expand.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/money.dart';
import '../dashboard/glance_logic.dart';
import 'cover_logic.dart';
import 'insurance_form_screen.dart';
import 'road_tax_form_screen.dart';
import '../../widgets/grouped.dart';
import '../../design/dates.dart';
import 'tyre_form_logic.dart';
import 'tyres_screen.dart' show pairNote, tyreAgeText;
import 'warranty_form_screen.dart';

/// Health tab: the vehicle from above with its tyres and battery, then cover
/// (insurance, road tax, warranties) as cards, then past items.
class HealthScreen extends ConsumerWidget {
  const HealthScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vehicle = ref.watch(activeVehicleProvider);
    if (vehicle == null) {
      return const GlassScaffold(
        body: SafeArea(
          child: EmptyState(
            title: 'Add a vehicle first',
            message: 'Tyres, battery and cover are tracked per vehicle.',
          ),
        ),
      );
    }

    final sources = [
      ref.watch(tyresProvider(vehicle.id)),
      ref.watch(batteriesProvider(vehicle.id)),
      ref.watch(insurancesProvider(vehicle.id)),
      ref.watch(roadTaxesProvider(vehicle.id)),
      ref.watch(warrantiesProvider(vehicle.id)),
    ];
    final error = sources.where((s) => s.hasError).firstOrNull;

    final Widget body;
    if (error != null) {
      body = SafeArea(
        child: EmptyState.error(
          title: "Couldn't load health data",
          message: '${error.error}',
        ),
      );
    } else if (sources.any((s) => s.value == null)) {
      body = const Center(child: CircularProgressIndicator());
    } else {
      body = TabPage(
        plate: vehicle.plate,
        title: 'Health',
        children: _content(
          context,
          vehicle,
          tyres: sources[0].value! as List<Tyre>,
          batteries: sources[1].value! as List<Battery>,
          insurances: sources[2].value! as List<Insurance>,
          roadTaxes: sources[3].value! as List<RoadTax>,
          warranties: sources[4].value! as List<Warranty>,
        ),
      );
    }
    return GlassScaffold(body: body);
  }

  List<Widget> _content(
    BuildContext context,
    Vehicle vehicle, {
    required List<Tyre> tyres,
    required List<Battery> batteries,
    required List<Insurance> insurances,
    required List<RoadTax> roadTaxes,
    required List<Warranty> warranties,
  }) {
    final now = DateTime.now();
    final id = vehicle.id;

    final fitted = [
      for (final b in batteries)
        if (b.removalDate == null) b,
    ];
    final battery = fitted.isEmpty
        ? null
        : fitted.reduce(
            (a, b) => a.installedDate.isAfter(b.installedDate) ? a : b,
          );

    final onCar = {for (final t in tyresByWheel(tyres).values) t.id};

    final insurance = currentInsurance(insurances);
    final roadTax = currentRoadTax(roadTaxes);

    final past = <_PastItem>[
      for (final i in insurances)
        if (i.id != insurance?.id)
          _PastItem(
            'Insurance',
            [insuranceTypeLabel(i.insuranceType), ?i.provider].join(' · '),
            fmtDate.format(i.expiryDate),
            '/insurance/${i.id}/edit?vehicle=$id',
          ),
      for (final r in roadTaxes)
        if (r.id != roadTax?.id)
          _PastItem(
            'Road tax',
            roadTaxTypeLabel(r.roadTaxType),
            fmtDate.format(r.expiryDate),
            '/road-tax/${r.id}/edit?vehicle=$id',
          ),
      for (final t in tyres)
        if (!onCar.contains(t.id))
          _PastItem(
            wheelLabel(t.wheelPosition),
            [t.brand, ?t.model].join(' '),
            t.replacementDate == null
                ? 'fitted ${fmtMonthYear.format(t.fittingDate)}'
                : 'replaced ${fmtMonthYear.format(t.replacementDate!)}',
            '/tyre/${t.id}/edit?vehicle=$id',
          ),
      for (final b in batteries)
        if (b.id != battery?.id)
          _PastItem(
            'Battery',
            [b.brand, ?b.model].join(' '),
            b.removalDate == null
                ? 'fitted ${fmtMonthYear.format(b.installedDate)}'
                : 'removed ${fmtMonthYear.format(b.removalDate!)}',
            '/battery/${b.id}/edit?vehicle=$id',
          ),
    ];

    return [
      _PlanCard(
        kind: VehicleKind.of(vehicle.vehicleType),
        tyres: tyres,
        battery: battery,
        vehicleId: id,
        now: now,
      ),
      const SizedBox(height: 12),
      _Header('Cover'),
      BentoRow(
        left: _InsuranceCard(insurance: insurance, vehicleId: id, now: now),
        right: _RoadTaxCard(roadTax: roadTax, vehicleId: id, now: now),
      ),
      const SizedBox(height: 12),
      _WarrantyCard(warranties: warranties, vehicleId: id, now: now),
      if (past.isNotEmpty) ...[
        _Header('Past'),
        BentoCard(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          child: Column(
            children: [
              for (var i = 0; i < past.length; i++)
                BentoListRow(
                  title: past[i].title,
                  subtitle: past[i].subtitle,
                  value: past[i].value,
                  muted: true,
                  divider: i > 0,
                  onTap: () => context.push(past[i].route),
                ),
            ],
          ),
        ),
      ],
    ];
  }
}

class _PastItem {
  const _PastItem(this.title, this.subtitle, this.value, this.route);
  final String title;
  final String subtitle;
  final String value;
  final String route;
}

/// Grey caps heading between card groups.
class _Header extends StatelessWidget {
  const _Header(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(4, 14, 4, 8),
    child: SectionLabel(text),
  );
}

/// The vehicle from above with tyres coloured by age; front, rear and battery
/// listed beside it.
class _PlanCard extends StatelessWidget {
  const _PlanCard({
    required this.kind,
    required this.tyres,
    required this.battery,
    required this.vehicleId,
    required this.now,
  });
  final VehicleKind kind;
  final List<Tyre> tyres;
  final Battery? battery;
  final int vehicleId;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final colors = MilewardColors.of(context);
    final byWheel = tyresByWheel(tyres);
    Color wearColor(Wear w) => switch (w) {
      Wear.ok => colors.ok,
      Wear.caution => colors.caution,
      Wear.danger => colors.danger,
    };
    Color? colour(String pos) {
      final t = byWheel[pos];
      return t == null ? null : wearColor(tyreWear(t, now));
    }

    final b = battery;
    final w = b?.warrantyExpiry;
    final batteryColour = b == null
        ? null
        : (w != null && isPast(w, now) ? colors.caution : colors.ok);

    return BentoCard(
      padding: const EdgeInsets.fromLTRB(10, 18, 18, 18),
      child: Row(
        children: [
          Semantics(
            label: '${kind.label} seen from above with tyre status',
            excludeSemantics: true,
            child: VehiclePlan(
              kind: kind,
              tyre: colour,
              battery: batteryColour,
              width: 128,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _pair(
                  context,
                  'Front',
                  [
                    for (final w in kind.wheels)
                      if (w.startsWith('front')) w,
                  ],
                  byWheel,
                  wearColor,
                ),
                const SizedBox(height: 18),
                _pair(
                  context,
                  'Rear',
                  [
                    for (final w in kind.wheels)
                      if (w.startsWith('rear')) w,
                  ],
                  byWheel,
                  wearColor,
                ),
                const SizedBox(height: 18),
                _BatteryEntry(
                  battery: b,
                  dot: batteryColour,
                  vehicleId: vehicleId,
                  now: now,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _pair(
    BuildContext context,
    String label,
    List<String> wheels,
    Map<String, Tyre> byWheel,
    Color Function(Wear) wearColor,
  ) {
    final fitted = [for (final w in wheels) ?byWheel[w]];
    if (fitted.isEmpty) {
      return _AddEntry(
        label: wheels.length == 1 ? '$label tyre' : '$label tyres',
        path: '/tyre/new?vehicle=$vehicleId&wheels=${wheels.join(',')}',
      );
    }
    final oldest = fitted.reduce(
      (a, b) => a.fittingDate.isBefore(b.fittingDate) ? a : b,
    );
    final wear = tyreWear(oldest, now);
    final age = tyreAgeText(oldest.fittingDate, now);
    if (fitted case [final left, final right]) {
      final leftAge = tyreAgeText(left.fittingDate, now);
      final rightAge = tyreAgeText(right.fittingDate, now);
      return _Entry(
        label: '$label pair',
        dot: wearColor(wear),
        figure: leftAge,
        // One tyre changed on its own: each side gets its age.
        rightFigure: leftAge == rightAge ? null : rightAge,
        note: pairNote(left, right, now),
        onTap: () => context.push('/tyres?vehicle=$vehicleId'),
      );
    }
    return _Entry(
      label: wheelLabel(oldest.wheelPosition),
      dot: wearColor(wear),
      figure: age,
      note: switch (wear) {
        Wear.ok => [oldest.brand, ?oldest.model].join(' '),
        Wear.caution => 'Check soon · ${oldest.brand}',
        Wear.danger => 'Replace · ${oldest.brand}',
      },
      onTap: () => context.push('/tyres?vehicle=$vehicleId'),
    );
  }
}

class _BatteryEntry extends StatelessWidget {
  const _BatteryEntry({
    required this.battery,
    required this.dot,
    required this.vehicleId,
    required this.now,
  });
  final Battery? battery;
  final Color? dot;
  final int vehicleId;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final b = battery;
    if (b == null) {
      return _AddEntry(
        label: 'Battery',
        path: '/battery/new?vehicle=$vehicleId',
      );
    }
    final w = b.warrantyExpiry;
    return _Entry(
      label: 'Battery',
      dot: dot,
      figure: w == null
          ? fmtMonthYear.format(b.installedDate)
          : fmtMonthYear.format(w),
      note: [
        w == null ? 'Fitted' : (isPast(w, now) ? 'Warranty ended' : 'Warranty'),
        [b.brand, ?b.model].join(' '),
      ].join(' · '),
      onTap: () => context.push('/battery/${b.id}/edit?vehicle=$vehicleId'),
    );
  }
}

/// Stands in for an [_Entry] with nothing logged: its label over a button as
/// wide as the column.
class _AddEntry extends StatelessWidget {
  const _AddEntry({required this.label, required this.path});
  final String label;
  final String path;

  @override
  Widget build(BuildContext context) {
    final accent = Theme.of(context).colorScheme.primary;
    return LaunchSource(
      fill: solidGlass(context),
      builder: (context, origin) {
        void open() {
          CardLaunch.mark(origin);
          context.push(path);
        }

        // The label opens the form too, so a tap just above still counts.
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          excludeFromSemantics: true,
          onTap: open,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CardLabel(label),
              const SizedBox(height: 8),
              FilledButton.icon(
                onPressed: open,
                icon: const Icon(Icons.add_rounded, size: 20),
                label: Text(
                  'Add',
                  semanticsLabel: 'Add ${label.toLowerCase()}',
                ),
                style: FilledButton.styleFrom(
                  backgroundColor: accent.withValues(alpha: 0.12),
                  foregroundColor: accent,
                  elevation: 0,
                  minimumSize: const Size.fromHeight(48),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Label, a light figure (or a left and a right one) and a note; tappable.
class _Entry extends StatelessWidget {
  const _Entry({
    required this.label,
    required this.figure,
    required this.note,
    required this.onTap,
    this.dot,
    this.rightFigure,
  });
  final String label;
  final String figure;

  /// Set when the two sides differ; [figure] is then the left one.
  final String? rightFigure;
  final String note;
  final VoidCallback onTap;
  final Color? dot;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return LaunchSource(
      fill: solidGlass(context),
      builder: (context, origin) => InkWell(
        onTap: () {
          CardLaunch.mark(origin);
          onTap();
        },
        borderRadius: BorderRadius.circular(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CardLabel(label, dot: dot),
            const SizedBox(height: 4),
            if (rightFigure case final right?)
              Semantics(
                label: 'Left $figure, right $right',
                excludeSemantics: true,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    children: [
                      BigFigure(figure, unit: 'L', size: 22),
                      const SizedBox(width: 14),
                      BigFigure(right, unit: 'R', size: 22),
                    ],
                  ),
                ),
              )
            else
              BigFigure(figure, size: 22),
            Text(
              note,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: text.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

class _InsuranceCard extends StatelessWidget {
  const _InsuranceCard({
    required this.insurance,
    required this.vehicleId,
    required this.now,
  });
  final Insurance? insurance;
  final int vehicleId;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final i = insurance;
    if (i == null) {
      return _EmptyCover(
        label: 'Insurance',
        message: 'No insurance tracked yet',
        route: '/insurance/new?vehicle=$vehicleId',
      );
    }
    final expired =
        i.status == InsuranceStatus.expired || isPast(i.expiryDate, now);
    return _CoverCard(
      label: 'Insurance',
      expiry: i.expiryDate,
      expired: expired,
      now: now,
      lines: [
        [insuranceTypeLabel(i.insuranceType), ?i.provider].join(' · '),
        if (i.premium != null) moneyOf(context).text(i.premium!),
      ],
      route: '/insurance?vehicle=$vehicleId',
    );
  }
}

class _RoadTaxCard extends StatelessWidget {
  const _RoadTaxCard({
    required this.roadTax,
    required this.vehicleId,
    required this.now,
  });
  final RoadTax? roadTax;
  final int vehicleId;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final r = roadTax;
    if (r == null) {
      return _EmptyCover(
        label: 'Road tax',
        message: 'No road tax tracked yet',
        route: '/road-tax/new?vehicle=$vehicleId',
      );
    }
    return _CoverCard(
      label: 'Road tax',
      expiry: r.expiryDate,
      expired: isPast(r.expiryDate, now),
      now: now,
      lines: [
        roadTaxTypeLabel(r.roadTaxType),
        if (r.amount != null) moneyOf(context).text(r.amount!),
      ],
      route: '/road-tax?vehicle=$vehicleId',
    );
  }
}

/// Days left (or Expired) with a couple of short detail lines.
class _CoverCard extends StatelessWidget {
  const _CoverCard({
    required this.label,
    required this.expiry,
    required this.expired,
    required this.now,
    required this.lines,
    required this.route,
  });
  final String label;
  final DateTime expiry;
  final bool expired;
  final DateTime now;
  final List<String> lines;
  final String route;

  @override
  Widget build(BuildContext context) {
    final colors = MilewardColors.of(context);
    final text = Theme.of(context).textTheme;
    final days = daysUntil(expiry, now);
    final soon = !expired && days <= kExpiringSoonDays;
    return BentoCard(
      color: expired
          ? Color.alphaBlend(
              colors.danger.withValues(alpha: 0.12),
              colors.glass,
            )
          : null,
      onTap: () => context.push(route),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CardLabel(
            label,
            dot: expired ? colors.danger : (soon ? colors.caution : colors.ok),
          ),
          const SizedBox(height: 14),
          if (expired)
            Text(
              'Expired',
              style: text.titleLarge?.copyWith(
                color: colors.danger,
                fontWeight: FontWeight.w500,
              ),
            )
          else
            BigFigure('$days', unit: days == 1 ? 'day' : 'days', size: 32),
          const SizedBox(height: 4),
          Text(
            '${expired ? 'Ended' : 'Until'} ${fmtDate.format(expiry)}',
            style: text.bodySmall,
          ),
          for (final l in lines)
            Text(
              l,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: text.bodySmall,
            ),
        ],
      ),
    );
  }
}

class _EmptyCover extends StatelessWidget {
  const _EmptyCover({
    required this.label,
    required this.message,
    required this.route,
  });
  final String label;
  final String message;
  final String route;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return BentoCard(
      onTap: () => context.push(route),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CardLabel(label),
          const SizedBox(height: 14),
          Text(
            'Add',
            style: text.titleLarge?.copyWith(fontWeight: FontWeight.w400),
          ),
          const SizedBox(height: 4),
          Text(message, style: text.bodySmall),
        ],
      ),
    );
  }
}

class _WarrantyCard extends StatelessWidget {
  const _WarrantyCard({
    required this.warranties,
    required this.vehicleId,
    required this.now,
  });
  final List<Warranty> warranties;
  final int vehicleId;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    if (warranties.isEmpty) {
      final text = Theme.of(context).textTheme;
      return BentoCard(
        onTap: () => context.push('/warranty/new?vehicle=$vehicleId'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const CardLabel('Warranties'),
            const SizedBox(height: 14),
            Text(
              'Add',
              style: text.titleLarge?.copyWith(fontWeight: FontWeight.w400),
            ),
            const SizedBox(height: 4),
            Text('No warranties tracked yet', style: text.bodySmall),
          ],
        ),
      );
    }
    return BentoCard(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: Column(
        children: [
          for (var i = 0; i < warranties.length; i++)
            _warrantyRow(context, warranties[i], i > 0),
        ],
      ),
    );
  }

  Widget _warrantyRow(BuildContext context, Warranty w, bool divider) {
    final expired = isPast(w.expiryDate, now);
    final type = warrantyTypeLabel(w.warrantyType);
    return BentoListRow(
      title: w.description ?? '$type warranty',
      subtitle: [
        if (w.description != null) type,
        ?w.provider,
        if (w.status != WarrantyStatus.active) warrantyStatusLabel(w.status),
      ].join(' · '),
      value: expired ? 'Expired' : fmtDate.format(w.expiryDate),
      danger: expired,
      divider: divider,
      onTap: () => context.push('/warranty/${w.id}/edit?vehicle=$vehicleId'),
    );
  }
}
