import 'package:material_ui/material_ui.dart';

import '../../data/database.dart';
import '../../data/vehicle_kind.dart';
import '../../theme.dart';
import '../../widgets/bento.dart';
import '../../widgets/card_expand.dart';
import '../dashboard/glance_logic.dart';
import 'tyres_screen.dart' show tyreAgeFigure, tyreAgeText;

/// The Home tyre card's content: a compact summary of the fitted tyres.
class TyreGlance extends StatelessWidget {
  const TyreGlance({
    super.key,
    required this.kind,
    required this.tyres,
    required this.now,
  });
  final VehicleKind kind;
  final List<Tyre> tyres;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final colors = MilewardColors.of(context);
    final byWheel = tyresByWheel(tyres);
    final fitted = byWheel.values.toList();
    Color? colour(String pos) {
      final t = byWheel[pos];
      if (t == null) return null;
      return switch (tyreWear(t, now)) {
        Wear.ok => colors.ok,
        Wear.caution => colors.caution,
        Wear.danger => colors.danger,
      };
    }

    final oldest = fitted.isEmpty
        ? null
        : fitted.reduce(
            (a, b) => a.fittingDate.isBefore(b.fittingDate) ? a : b,
          );
    final worst = fitted.isEmpty
        ? null
        : fitted
              .map((t) => tyreWear(t, now))
              .reduce((a, b) => a.index >= b.index ? a : b);
    final mixedAges =
        fitted.map((t) => tyreAgeText(t.fittingDate, now)).toSet().length > 1;
    final attention = fitted.where((t) => tyreWear(t, now) != Wear.ok).length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CardLabel(
          'Tyres',
          dot: switch (worst) {
            null => null,
            Wear.ok => colors.ok,
            Wear.caution => colors.caution,
            Wear.danger => colors.danger,
          },
        ),
        const SizedBox(height: 10),
        Center(
          child: SharedPart(
            child: VehiclePlan(kind: kind, tyre: colour, width: 96),
          ),
        ),
        const SizedBox(height: 10),
        if (oldest == null)
          Text('Not tracked', style: Theme.of(context).textTheme.titleSmall)
        else ...[
          if (mixedAges)
            BigFigure(
              tyreAgeFigure(oldest.fittingDate, now).value,
              unit: tyreAgeFigure(oldest.fittingDate, now).unit,
              size: 26,
            )
          else
            _TyreAge(years: yearsSince(oldest.fittingDate, now)),
          // The drawing says "all fine" on its own; trouble gets words too,
          // so it never rests on colour alone.
          if (attention > 0) ...[
            const SizedBox(height: 4),
            Text(
              '$attention ${attention == 1 ? 'needs' : 'need'} a look',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ],
      ],
    );
  }
}

/// A single age figure rendered as a styled widget. Mirrors [BigFigure] so
/// TyreGlance can be used anywhere BentoCard's children can sit.
class _TyreAge extends StatelessWidget {
  const _TyreAge({required this.years});
  final double years;

  @override
  Widget build(BuildContext context) {
    final months = (years * 12).floor();
    if (months < 1) return const BigFigure('New', size: 26);
    if (years < 1) {
      return BigFigure(
        '$months',
        unit: months == 1 ? 'month old' : 'months old',
        size: 26,
      );
    }
    return BigFigure(years.toStringAsFixed(1), unit: 'yr old', size: 26);
  }
}
