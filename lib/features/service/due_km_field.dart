import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../design/units.dart';
import '../../widgets/form_group.dart';

/// Below this a number is still being typed, not a distance between services.
const _kLeastGap = 500;

/// The odometer reading the next service is due at. Says how far off that is,
/// and offers the sum when a distance was typed instead.
class DueKmField extends StatelessWidget {
  const DueKmField({
    super.key,
    required this.controller,
    required this.label,
    required this.units,
    required this.readings,
    required this.at,
    required this.now,
    required this.validator,
    this.textInputAction,
  });

  final TextEditingController controller;
  final String label;
  final Units units;

  /// Changes when [at] or [now] may have.
  final Listenable readings;

  /// The reading at the service, in km, if known.
  final int? Function() at;

  /// The vehicle's reading now, in km, if known.
  final int? Function() now;
  final FormFieldValidator<String> validator;
  final TextInputAction? textInputAction;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([controller, readings]),
    builder: (context, _) {
      final due = units.checkOdometer(controller.text) == null
          ? units.readKm(controller.text)
          : null;
      final at = this.at();
      final car = math.max(at ?? 0, now() ?? 0);
      final from = at ?? car;
      final gap = due != null && due >= _kLeastGap && from > 0 && due <= from;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextFormField(
            controller: controller,
            decoration: fieldDeco(
              label,
              suffix: units.distanceUnit,
              helper: _outcome(due, at, car),
            ).copyWith(helperMaxLines: 2),
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            textInputAction: textInputAction,
            validator: validator,
          ),
          AnimatedSize(
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : const Duration(milliseconds: 200),
            curve: Curves.easeOutCubic,
            alignment: Alignment.topLeft,
            child: gap
                ? ActionChip(
                    label: Text(
                      '${units.distance(due)} '
                      '${at == null ? 'from now' : 'after the service'}: '
                      '${units.distance(from + due)}',
                    ),
                    onPressed: () =>
                        controller.text = '${units.fromKm(from + due)}',
                  )
                : const SizedBox(width: double.infinity),
          ),
        ],
      );
    },
  );

  /// How far off [due] is, or null when there is nothing to count from. Once
  /// the vehicle has moved on from the service, gives the full distance too.
  String? _outcome(int? due, int? at, int car) {
    if (due == null || car == 0 || (at != null && due <= at)) return null;
    final left = due - car;
    final off = left == 0
        ? 'due now'
        : left > 0
        ? '${units.distance(left)} left'
        : '${units.distance(-left)} overdue';
    if (at == null) {
      return left == 0 ? 'Due now' : '$off, now at ${units.distance(car)}';
    }
    if (at == car) return off;
    return '${units.distance(due - at)} after this visit, $off';
  }
}
