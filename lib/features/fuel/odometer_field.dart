import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../widgets/form_group.dart';
import '../../widgets/units_scope.dart';
import 'odometer_scan_screen.dart';

/// The odometer row of a form, with a camera that reads it from a photo of
/// the dashboard. The number goes in [controller] once the user accepts it.
class OdometerField extends ConsumerStatefulWidget {
  const OdometerField({
    super.key,
    required this.controller,
    required this.vehicleId,
    required this.date,
    required this.validator,
    this.label = 'Odometer',
    this.helper,
    this.textInputAction,
    this.enabled = true,
    this.was,
    this.fuelId,
    this.visitId,
    this.tyreId,
    this.box,
    this.onBox,
  });

  final TextEditingController controller;

  /// Null for a vehicle not saved yet: the form then keeps the [box].
  final int? vehicleId;

  /// The day of the reading.
  final DateTime date;
  final FormFieldValidator<String> validator;
  final String label;
  final String? helper;
  final TextInputAction? textInputAction;

  /// Whether the camera can be used.
  final bool enabled;

  /// The reading the record being edited had, and which record it is.
  final int? was;
  final int? fuelId;
  final int? visitId;
  final int? tyreId;

  /// Where the odometer was in the last photo, without a [vehicleId].
  final Rect? box;
  final ValueChanged<Rect>? onBox;

  @override
  ConsumerState<OdometerField> createState() => _OdometerFieldState();
}

class _OdometerFieldState extends ConsumerState<OdometerField> {
  final _focus = FocusNode();

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  Future<void> _scan() async {
    final figure = await scanOdometer(
      context,
      ref,
      vehicleId: widget.vehicleId,
      date: widget.date,
      was: widget.was,
      fuelId: widget.fuelId,
      visitId: widget.visitId,
      tyreId: widget.tyreId,
      box: widget.box,
      onBox: widget.onBox,
    );
    if (figure != null && mounted) widget.controller.text = '$figure';
  }

  @override
  Widget build(BuildContext context) {
    final accent = Theme.of(context).colorScheme.primary;
    return TextFormField(
      controller: widget.controller,
      focusNode: _focus,
      decoration:
          fieldDeco(
            widget.label,
            suffix: unitsOf(context).distanceUnit,
            helper: widget.helper,
          ).copyWith(
            // Icons are centred on the whole field. Once the label moves up,
            // half its height down is level with the unit.
            suffixIcon: ListenableBuilder(
              listenable: Listenable.merge([widget.controller, _focus]),
              builder: (context, child) => TweenAnimationBuilder(
                // As long as the label takes.
                duration: const Duration(milliseconds: 167),
                curve: Curves.fastOutSlowIn,
                tween: Tween<double>(
                  end: widget.controller.text.isEmpty && !_focus.hasFocus
                      ? 0
                      : MediaQuery.textScalerOf(context).scale(15) / 2,
                ),
                builder: (_, down, child) =>
                    Transform.translate(offset: Offset(0, down), child: child),
                child: child,
              ),
              // Taps just off the circle count too.
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                excludeFromSemantics: true,
                onTap: widget.enabled ? _scan : null,
                child: SizedBox.square(
                  dimension: kMinInteractiveDimension,
                  child: Align(
                    // Ends where the other rows do.
                    alignment: Alignment.centerRight,
                    child: IconButton(
                      key: const Key('scan-odometer'),
                      tooltip: 'Scan the odometer',
                      // Tinted like the cards' buttons: the plain icons in
                      // other rows are not buttons of their own.
                      style: IconButton.styleFrom(
                        backgroundColor: accent.withValues(alpha: 0.12),
                        foregroundColor: accent,
                        fixedSize: const Size.square(36),
                        minimumSize: const Size.square(36),
                        padding: EdgeInsets.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      onPressed: widget.enabled ? _scan : null,
                      icon: const Icon(Icons.photo_camera_outlined, size: 20),
                    ),
                  ),
                ),
              ),
            ),
          ),
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      textInputAction: widget.textInputAction,
      validator: widget.validator,
    );
  }
}
