import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/database.dart';
import '../../data/providers.dart';
import '../../data/vehicle_kind.dart';
import '../../theme.dart';
import '../../widgets/bento.dart';
import '../../widgets/card_expand.dart';
import '../../widgets/grouped.dart';
import '../../widgets/spring_card.dart';
import '../../design/dates.dart';
import 'tyre_form_logic.dart';
import '../dashboard/glance_logic.dart';

/// "New", "7 mo" or "3.2 yr" since [from].
String tyreAgeText(DateTime from, DateTime now) {
  final years = yearsSince(from, now);
  final months = (years * 12).floor();
  if (months < 1) return 'New';
  return years < 1 ? '$months mo' : '${years.toStringAsFixed(1)} yr';
}

/// The top figure: "New", or months / years for the oldest tyre.
({String value, String? unit}) tyreAgeFigure(DateTime from, DateTime now) {
  final years = yearsSince(from, now);
  final months = (years * 12).floor();
  if (months < 1) return (value: 'New', unit: null);
  if (years < 1) return (value: '$months', unit: 'mo, oldest');
  return (value: years.toStringAsFixed(1), unit: 'yr, oldest');
}

/// One line about the fitted tyres as a whole.
String tyreVerdict(List<Tyre> fitted, DateTime now) {
  if (fitted.isEmpty) return 'No tyres tracked yet';
  final replace = fitted.where((t) => tyreWear(t, now) == Wear.danger).length;
  final check = fitted.where((t) => tyreWear(t, now) == Wear.caution).length;
  if (replace > 0) return replace == 1 ? '1 to replace' : '$replace to replace';
  if (check > 0) return check == 1 ? '1 to check soon' : '$check to check soon';
  return 'All fine';
}

/// One line about two tyres side by side: which of them needs something, or
/// what they are.
String pairNote(Tyre left, Tyre right, DateTime now) {
  final sameBrand = left.brand == right.brand;
  final brands = sameBrand ? left.brand : '${left.brand}, ${right.brand}';
  final (l, r) = (tyreWear(left, now), tyreWear(right, now));
  if (l == r) {
    return switch (l) {
      Wear.ok when sameBrand && left.model != right.model =>
        '$brands, mixed models',
      Wear.ok when sameBrand => [left.brand, ?left.model].join(' '),
      Wear.ok => brands,
      Wear.caution => 'Check soon · $brands',
      Wear.danger => 'Replace · $brands',
    };
  }
  if (l != Wear.ok && r != Wear.ok) {
    return l == Wear.danger
        ? 'Replace left, check right'
        : 'Replace right, check left';
  }
  final (side, bad, wear) = l != Wear.ok
      ? ('left', left, l)
      : ('right', right, r);
  return wear == Wear.danger
      ? 'Replace $side · ${bad.brand}'
      : 'Check $side soon · ${bad.brand}';
}

/// Tyres in detail: the vehicle from above, each wheel's tyre and age, adding
/// tyres, and the tyres that came off.
class TyresScreen extends ConsumerWidget {
  const TyresScreen({super.key, required this.vehicleId});
  final int vehicleId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tyres = ref.watch(tyresProvider(vehicleId));
    return GlassScaffold(
      title: 'Tyres',
      body: switch (tyres) {
        AsyncData(:final value) => _TyresBody(
          kind: ref.watch(vehicleKindProvider(vehicleId)),
          tyres: value,
          vehicleId: vehicleId,
          now: DateTime.now(),
        ),
        AsyncError(:final error) => Center(
          child: Text("Couldn't load tyres: $error"),
        ),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }
}

class _TyresBody extends StatelessWidget {
  const _TyresBody({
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
    final text = Theme.of(context).textTheme;
    final byWheel = tyresByWheel(tyres);
    final fitted = byWheel.values.toList();
    Color wearColor(Wear w) => switch (w) {
      Wear.ok => MilewardColors.of(context).ok,
      Wear.caution => MilewardColors.of(context).caution,
      Wear.danger => MilewardColors.of(context).danger,
    };

    final past = [
      for (final t in tyres)
        if (t.replacementDate != null) t,
    ]..sort((a, b) => b.replacementDate!.compareTo(a.replacementDate!));

    return PullToClose(
      builder: (context, physics, controller) => ListView(
        controller: controller,
        physics: physics,
        padding: EdgeInsets.fromLTRB(
          20,
          4,
          20,
          32 + MediaQuery.paddingOf(context).bottom,
        ),
        children: [
          BentoCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const CardLabel('Age of each tyre'),
                const SizedBox(height: 12),
                _PlanWithAges(
                  kind: kind,
                  byWheel: byWheel,
                  now: now,
                  wearColor: wearColor,
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        tyreVerdict(fitted, now),
                        style: text.titleSmall,
                      ),
                    ),
                    Text(
                      '${fitted.length} of ${kind.wheels.length} tracked',
                      style: text.bodySmall,
                    ),
                  ],
                ),
              ],
            ),
          ),
          PageAction(label: 'Add tyres', path: '/tyre/new?vehicle=$vehicleId'),
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 14, 4, 8),
            child: SectionLabel('On the ${kind.noun}'),
          ),
          BentoCard(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Column(
              children: [
                for (final (i, pos) in kind.wheels.indexed)
                  _wheelRow(context, i, pos, byWheel[pos], wearColor),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 8, 4, 0),
            child: Text(
              'Tyres want checking from ${kTyreCautionYears.round()} years '
              'and replacing from ${kTyreReplaceYears.round()}, whatever the '
              'tread looks like.',
              style: text.bodySmall,
            ),
          ),
          if (past.isNotEmpty) ...[
            const Padding(
              padding: EdgeInsets.fromLTRB(4, 26, 4, 8),
              child: SectionLabel('Past tyres'),
            ),
            BentoCard(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Column(
                children: [
                  for (final (i, t) in past.indexed)
                    BentoListRow(
                      key: ValueKey(t.id),
                      title: [t.brand, ?t.model].join(' '),
                      subtitle: [
                        if (t.wheelPosition != null)
                          wheelLabel(t.wheelPosition!),
                        '${fmtMonthYear.format(t.fittingDate)} – '
                            '${fmtMonthYear.format(t.replacementDate!)}',
                      ].join(' · '),
                      muted: true,
                      divider: i > 0,
                      onTap: () =>
                          context.push('/tyre/${t.id}/edit?vehicle=$vehicleId'),
                    ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _wheelRow(
    BuildContext context,
    int i,
    String pos,
    Tyre? t,
    Color Function(Wear) wearColor,
  ) {
    if (t == null) {
      return BentoListRow(
        title: wheelLabel(pos),
        subtitle: 'Not tracked',
        value: 'Add',
        muted: true,
        divider: i > 0,
        onTap: () => context.push('/tyre/new?vehicle=$vehicleId&wheels=$pos'),
      );
    }
    final wear = tyreWear(t, now);
    return BentoListRow(
      title: wheelLabel(pos),
      subtitle: [t.brand, ?t.model].join(' '),
      note: t.size,
      // Its age is on the car above.
      value: fmtMonthYear.format(t.fittingDate),
      dot: wearColor(wear),
      danger: wear == Wear.danger,
      divider: i > 0,
      onTap: () => context.push('/tyre/${t.id}/edit?vehicle=$vehicleId'),
    );
  }
}

/// The vehicle from above, each tyre's age beside its own wheel.
class _PlanWithAges extends StatelessWidget {
  const _PlanWithAges({
    required this.kind,
    required this.byWheel,
    required this.now,
    required this.wearColor,
  });
  final VehicleKind kind;
  final Map<String, Tyre> byWheel;
  final DateTime now;
  final Color Function(Wear) wearColor;

  static const _width = 150.0;
  static const _height = _width * 1.53;

  Color? _colour(String pos) {
    final t = byWheel[pos];
    return t == null ? null : wearColor(tyreWear(t, now));
  }

  Widget _age(BuildContext context, String pos) {
    final t = byWheel[pos];
    final danger = t != null && tyreWear(t, now) == Wear.danger;
    final colors = MilewardColors.of(context);
    final age = t == null ? '–' : tyreAgeText(t.fittingDate, now);
    return Semantics(
      label: '${wheelLabel(pos)}, ${t == null ? 'not tracked' : age}',
      excludeSemantics: true,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          age,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            color: t == null
                ? colors.secondaryLabel
                : danger
                ? colors.danger
                : null,
          ),
        ),
      ),
    );
  }

  /// Ages centred on the wheels: 24% and 76% of the way down a car, 15% and
  /// 84% down a motorcycle. Its two wheels are read from the right.
  Widget _side(BuildContext context, {required bool left}) {
    final two = kind.wheels.length == 2;
    Widget at(double y, String pos) => Align(
      alignment: Alignment(left ? 1 : -1, y),
      child: SizedBox(height: 28, child: _age(context, pos)),
    );
    return Expanded(
      child: Padding(
        padding: EdgeInsets.only(left: left ? 0 : 6, right: left ? 6 : 0),
        child: Stack(
          children: [
            if (!two) ...[
              at(-0.6, kind.wheels[left ? 0 : 1]),
              at(0.6, kind.wheels[left ? 2 : 3]),
            ] else if (!left) ...[
              at(-0.8, kind.wheels.first),
              at(0.78, kind.wheels.last),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => SizedBox(
    height: _height,
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _side(context, left: true),
        SharedPart(
          child: VehiclePlan(kind: kind, tyre: _colour, width: _width),
        ),
        _side(context, left: false),
      ],
    ),
  );
}
