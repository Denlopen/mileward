import 'package:material_ui/material_ui.dart';

import '../../data/vehicle_kind.dart';
import '../../widgets/text_fit.dart';

/// What is being added: one tile for each kind of vehicle, in a single row,
/// or two when the text is large.
class KindPicker extends StatelessWidget {
  const KindPicker({super.key, required this.kind, required this.onChanged});
  final VehicleKind kind;
  final ValueChanged<VehicleKind> onChanged;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Column(
      spacing: 8,
      children: [
        for (final row
            in largeText(context)
                ? [VehicleKind.values.take(2), VehicleKind.values.skip(2)]
                : [VehicleKind.values])
          // As tall as the tallest, however far a long name has shrunk.
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 8,
              children: [
                for (final k in row)
                  Expanded(
                    child: _KindTile(
                      kind: k,
                      selected: kind == k,
                      onTap: () => onChanged(k),
                    ),
                  ),
              ],
            ),
          ),
      ],
    ),
  );
}

class _KindTile extends StatelessWidget {
  const _KindTile({
    required this.kind,
    required this.selected,
    required this.onTap,
  });
  final VehicleKind kind;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final chip = theme.chipTheme;
    final color = theme.colorScheme.onSurface;
    Widget icon(IconData data) => Icon(data, size: 24, color: color);
    final radius = BorderRadius.circular(16);
    return Semantics(
      button: true,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOut,
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
            decoration: BoxDecoration(
              color: selected ? chip.selectedColor : chip.backgroundColor,
              borderRadius: radius,
              border: Border.fromBorderSide(chip.side ?? BorderSide.none),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: 4,
              children: [
                switch (kind) {
                  VehicleKind.car => icon(Icons.directions_car_outlined),
                  VehicleKind.motorcycle => icon(Icons.two_wheeler_outlined),
                  VehicleKind.van => icon(Icons.airport_shuttle_outlined),
                  VehicleKind.pickup => CustomPaint(
                    size: const Size.square(24),
                    painter: _PickupIcon(color),
                  ),
                },
                // Shrinks rather than breaks when the text size is large.
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    kind.label,
                    maxLines: 1,
                    style: theme.textTheme.labelMedium?.copyWith(color: color),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A pickup from the side. Material's nearest icon is a lorry.
class _PickupIcon extends CustomPainter {
  const _PickupIcon(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    // On Material's 24x24 grid, with its 2 wide outline.
    canvas.scale(size.width / 24);
    final line = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(
      Path()
        // The bed, the cab, the bonnet, then the sills between the wheels.
        ..moveTo(4, 17)
        ..lineTo(2, 17)
        ..lineTo(2, 11)
        ..lineTo(11, 11)
        ..lineTo(11, 6)
        ..lineTo(15.5, 6)
        ..lineTo(18.5, 11)
        ..lineTo(22, 12.5)
        ..lineTo(22, 17)
        ..lineTo(20, 17)
        ..moveTo(9, 17)
        ..lineTo(15, 17)
        ..moveTo(11, 11)
        ..lineTo(18.5, 11),
      line,
    );
    canvas.drawCircle(const Offset(6.5, 17.5), 2, line);
    canvas.drawCircle(const Offset(17.5, 17.5), 2, line);
  }

  @override
  bool shouldRepaint(_PickupIcon old) => old.color != color;
}
