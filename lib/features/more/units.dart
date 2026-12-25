import 'dart:io' show Directory;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';

import '../../design/units.dart';
import '../../widgets/glass_sheet.dart';
import '../../widgets/grouped.dart';
import 'currency.dart' show zoneRegionProvider;
import 'kept_choice.dart';

final unitsChoiceProvider = AsyncNotifierProvider<UnitsChoice, Units?>(
  UnitsChoice.new,
);

/// The units in use: km and litres until others are chosen.
final unitsProvider = Provider<Units>(
  (ref) => ref.watch(unitsChoiceProvider).value ?? Units.metric,
);

class UnitsChoice extends KeptChoice<Units> {
  UnitsChoice([Future<Directory> Function()? folder])
    : super('units', folder ?? getApplicationSupportDirectory);

  @override
  String write(Units choice) => choice.name;

  @override
  Units? read(String text) => Units.values.asNameMap()[text];
}

/// The units the phone seems to be used with.
Units guessUnits(WidgetRef ref) => Units.guess(
  zone: ref.read(zoneRegionProvider).value,
  language: WidgetsBinding.instance.platformDispatcher.locale.countryCode,
);

/// Picks the units for the whole app. Nothing logged changes, so unlike with
/// the currency there is nothing to ask.
Future<void> changeUnits(BuildContext context, WidgetRef ref) async {
  final now = ref.read(unitsProvider);
  final next = await showGlassSheet<Units>(
    context,
    builder: (sheet) {
      final theme = Theme.of(sheet);
      return GlassSheet(
        heading: Text('Units', style: theme.textTheme.titleMedium),
        child: GroupedList(
          children: [
            for (final u in Units.values)
              Semantics(
                selected: u == now,
                child: GroupedTile(
                  title: u.label,
                  subtitle: u.about,
                  trailing: u == now
                      ? Icon(
                          Icons.check_rounded,
                          size: 22,
                          color: theme.colorScheme.primary,
                        )
                      : const SizedBox(width: 22),
                  onTap: () => Navigator.of(sheet).pop(u),
                ),
              ),
          ],
        ),
      );
    },
  );
  if (next == null) return;
  await ref.read(unitsChoiceProvider.notifier).choose(next);
}
