import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:mileward/widgets/quiet_tab_bar.dart';
import 'package:mileward/data/database.dart';
import 'package:mileward/features/fuel/fuel_form_screen.dart';
import 'package:mileward/design/tint.dart';

import 'helpers.dart';

void main() {
  testWidgets('shows bottom navigation with five tabs', (tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    await addHatch(tester, db);
    await pumpApp(tester, db);

    // Four icon tabs (labels as tooltips) and the log button.
    for (final label in ['Home', 'History', 'Fuel', 'Health', 'Log']) {
      expect(
        find.descendant(
          of: find.byType(QuietTabBar),
          matching: find.byTooltip(label),
        ),
        findsOneWidget,
        reason: label,
      );
    }

    await unmount(tester, db);
  });

  testWidgets('without a car the welcome has the whole screen', (tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    await pumpApp(tester, db);
    expect(find.text('Mileward'), findsOneWidget);
    expect(find.text('Get started'), findsOneWidget);
    expect(find.text('Restore a backup'), findsOneWidget);
    expect(find.byType(QuietTabBar), findsNothing);
    expect(find.byTooltip('More'), findsNothing);

    // It gives way as soon as there is one.
    await addHatch(tester, db);
    await settle(tester);
    expect(find.text('Get started'), findsNothing);
    expect(find.byType(QuietTabBar), findsOneWidget);
    expect(find.text('Hatch'), findsOneWidget);

    await unmount(tester, db);
  });

  testWidgets('switches tabs', (tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    await addHatch(tester, db);
    await pumpApp(tester, db);
    int shown() =>
        tester.widget<QuietTabBar>(find.byType(QuietTabBar)).selectedIndex;
    expect(shown(), 0);

    await tester.tap(find.byTooltip('Fuel'));
    await settle(tester);
    expect(shown(), 2);

    await tester.tap(find.byTooltip('History'));
    await settle(tester);
    expect(shown(), 1);

    await unmount(tester, db);
  });

  testWidgets('home shows the car as a card', (tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    await addHatch(tester, db);
    await pumpApp(tester, db);

    expect(find.text('Hatch'), findsOneWidget);
    expect(find.text('ABC 1234'), findsOneWidget);
    expect(find.text('48,210 km'), findsOneWidget);
    expect(find.text('Nothing due yet'), findsOneWidget);

    await unmount(tester, db);
  });

  testWidgets('app is tinted from the active vehicle paint', (tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    await addHatch(tester, db);
    await pumpApp(tester, db);

    final ctx = tester.element(find.text('Hatch'));
    final expected = schemeFor(
      const Color(0xFF2F5F8F),
      Brightness.light,
    ).primaryContainer;
    expect(Theme.of(ctx).colorScheme.primaryContainer, expected);

    await unmount(tester, db);
  });

  testWidgets('a theme colour is refined step by step, and back to the paint', (
    tester,
  ) async {
    final db = AppDatabase(NativeDatabase.memory());
    final id = await addHatch(tester, db);
    await pumpApp(tester, db);
    Future<Vehicle> car() async =>
        (await tester.runAsync(() => db.vehicleById(id)))!;
    Future<void> open() async {
      await openCarMenu(tester, 'Hatch');
      await tester.tap(find.text('Theme colour'));
      await settle(tester);
    }

    final paint = (await car()).paintArgb;
    Color step(Color from, String name) =>
        variationsOf(from).firstWhere((v) => v.name == name).color;

    await open();
    expect(find.text('Match my car'), findsNothing);
    await tapVisible(tester, find.byTooltip('Green'));
    final green = themeBases.firstWhere((b) => b.name == 'Green').color;
    await tapVisible(tester, find.byTooltip('Darker'));
    // The row now starts from the darker green.
    await tapVisible(tester, find.byTooltip('Softer'));
    await tapVisible(tester, find.text('Apply'));

    final expected = step(step(green, 'Darker'), 'Softer');
    var v = await car();
    expect(v.tintSource, TintSource.custom);
    expect(v.customTintArgb, expected.toARGB32());
    expect(v.paintArgb, paint, reason: 'the car is still blue');
    final ctx = tester.element(find.text('Hatch'));
    expect(
      Theme.of(ctx).colorScheme.primary,
      accentFor(expected, Brightness.light),
    );

    await open();
    await tapVisible(tester, find.byTooltip('Blue'));
    await tapVisible(tester, find.text('Apply'));
    v = await car();
    expect(v.tintSource, TintSource.paint);
    expect(v.customTintArgb, isNull);
    expect(tester.takeException(), isNull);
    await unmount(tester, db);
  });

  testWidgets('fuel comes first on Home and logs a fill-up in one tap', (
    tester,
  ) async {
    final db = AppDatabase(NativeDatabase.memory());
    await addHatch(tester, db);
    await pumpApp(tester, db);

    final log = find.text('Log fill-up');
    expect(
      tester.getTopLeft(log).dy,
      lessThan(tester.getTopLeft(find.text('Nothing due yet')).dy),
    );
    await tester.tap(log);
    await settle(tester);
    expect(find.byType(FuelFormScreen), findsOneWidget);
    await tester.pageBack();
    await settle(tester);
    expect(find.byType(FuelFormScreen), findsNothing);

    await unmount(tester, db);
  });
}
