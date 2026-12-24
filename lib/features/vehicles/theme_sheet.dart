import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/database.dart';
import '../../data/providers.dart';
import '../../design/tint.dart';
import '../../theme.dart';
import '../../widgets/glass_sheet.dart';
import '../../widgets/grouped.dart';
import '../../widgets/swatch_button.dart';

/// Opens the Theme colour sheet for [vehicle].
Future<void> showThemeSheet(BuildContext context, Vehicle vehicle) {
  return showGlassSheet<void>(
    context,
    builder: (_) => ThemeSheet(vehicle: vehicle),
  );
}

/// Picks the colour a vehicle's screens are tinted with: a base, then one
/// variation after another, each the start of the next row.
/// The sheet wears the choice; Apply saves it.
class ThemeSheet extends ConsumerStatefulWidget {
  const ThemeSheet({super.key, required this.vehicle});
  final Vehicle vehicle;

  @override
  ConsumerState<ThemeSheet> createState() => _ThemeSheetState();
}

class _ThemeSheetState extends ConsumerState<ThemeSheet> {
  late Color _color = seedFor(widget.vehicle);
  bool _saving = false;

  void _pick(Color color) {
    HapticFeedback.selectionClick();
    setState(() => _color = color);
  }

  Future<void> _apply() async {
    setState(() => _saving = true);
    final argb = _color.toARGB32();
    // The car's own colour keeps following the car's details.
    final own = argb == widget.vehicle.paintArgb;
    if (_color != seedFor(widget.vehicle)) {
      await ref
          .read(databaseProvider)
          .updateAppearance(
            widget.vehicle.id,
            tintSource: own ? TintSource.paint : TintSource.custom,
            customTintArgb: own ? null : argb,
          );
    }
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) => Theme(
    data: buildTheme(_color, Theme.of(context).brightness),
    child: Builder(
      builder: (context) {
        final theme = Theme.of(context);
        return GlassSheet(
          heading: Text('Theme colour', style: theme.textTheme.titleMedium),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Pick a base, then tap a variation to take it further.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 20),
                const SectionLabel('Base'),
                const SizedBox(height: 12),
                GridView.count(
                  crossAxisCount: 5,
                  shrinkWrap: true,
                  padding: EdgeInsets.zero,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 8,
                  crossAxisSpacing: 8,
                  children: [
                    for (final base in themeBases)
                      Center(
                        child: SwatchButton(
                          color: base.color,
                          label: base.name,
                          selected: base.color == _color,
                          onTap: () => _pick(base.color),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 20),
                const SectionLabel('Variations'),
                const SizedBox(height: 12),
                _Variations(color: _color, onPicked: _pick),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: _saving ? null : _apply,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                  ),
                  child: Text(_saving ? 'Saving…' : 'Apply'),
                ),
              ],
            ),
          ),
        );
      },
    ),
  );
}

/// A strip of colours one step away from [color], which is ticked among them.
class _Variations extends StatelessWidget {
  const _Variations({required this.color, required this.onPicked});
  final Color color;
  final ValueChanged<Color> onPicked;

  @override
  Widget build(BuildContext context) {
    final strip = variationsOf(color);
    return ClipRSuperellipse(
      borderRadius: const BorderRadius.all(Radius.circular(16)),
      child: Row(
        spacing: 2,
        children: [
          for (final v in strip)
            Expanded(
              child: v.name.isEmpty
                  ? Semantics(
                      label: 'Chosen colour',
                      child: _swatch(
                        v.color,
                        Icon(
                          Icons.check_rounded,
                          size: 22,
                          color:
                              ThemeData.estimateBrightnessForColor(v.color) ==
                                  Brightness.dark
                              ? Colors.white
                              : Colors.black87,
                        ),
                      ),
                    )
                  : Tooltip(
                      message: v.name,
                      child: Semantics(
                        button: true,
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => onPicked(v.color),
                          child: _swatch(v.color),
                        ),
                      ),
                    ),
            ),
        ],
      ),
    );
  }

  /// Fades to its new colour as the strip moves on.
  Widget _swatch(Color color, [Widget? child]) => AnimatedContainer(
    duration: const Duration(milliseconds: 260),
    curve: Curves.easeOutCubic,
    height: 56,
    alignment: Alignment.center,
    color: color,
    child: child,
  );
}
