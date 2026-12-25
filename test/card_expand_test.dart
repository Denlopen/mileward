import 'dart:io' show sleep;

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:mileward/data/database.dart';
import 'package:mileward/features/dashboard/dashboard_screen.dart';
import 'package:mileward/features/fuel/fuel_form_screen.dart';
import 'package:mileward/features/fuel/fuel_screen.dart';
import 'package:mileward/features/health/insurance_form_screen.dart';
import 'package:mileward/features/more/more_screen.dart';
import 'package:mileward/widgets/bento.dart';
import 'package:mileward/widgets/quiet_tab_bar.dart';
import 'package:mileward/widgets/spring_card.dart';

import 'helpers.dart';

void main() {
  testWidgets('a page opened from a card springs open and back', (
    tester,
  ) async {
    final db = AppDatabase(NativeDatabase.memory());
    await addHatch(tester, db);
    await pumpApp(tester, db);
    await tester.tap(find.byTooltip('Health'));
    await settle(tester);

    final card = find.text('No insurance tracked yet');
    await tester.runAsync(
      () => Scrollable.ensureVisible(tester.element(card), alignment: 0.3),
    );
    await settle(tester);
    await tester.tap(card);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 120));
    // Mid-way the page is springing open from the card.
    expect(
      ModalRoute.of(tester.element(find.byType(InsuranceFormScreen))),
      isA<SpringCardRoute>(),
    );
    await settle(tester);
    expect(find.widgetWithText(AppBar, 'Add insurance'), findsOneWidget);

    await tester.pageBack();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 120));
    // Back springs it into the card again.
    expect(
      ModalRoute.of(tester.element(find.byType(InsuranceFormScreen))),
      isA<SpringCardRoute>(),
    );
    await settle(tester);
    expect(find.widgetWithText(AppBar, 'Add insurance'), findsNothing);
    expect(find.text('No insurance tracked yet'), findsOneWidget);

    await unmount(tester, db);
  });

  testWidgets('a page opened without a tap keeps the normal transition', (
    tester,
  ) async {
    final db = AppDatabase(NativeDatabase.memory());
    await addHatch(tester, db);
    await pumpApp(tester, db);

    GoRouter.of(tester.element(find.byType(DashboardScreen))).push('/more');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 120));
    expect(
      ModalRoute.of(tester.element(find.byType(MoreScreen))),
      isNot(isA<SpringCardRoute>()),
    );
    await settle(tester);

    await unmount(tester, db);
  });

  testWidgets('a picture of the tapped card fades into its page', (
    tester,
  ) async {
    final db = AppDatabase(NativeDatabase.memory());
    await addHatch(tester, db);
    await pumpApp(tester, db);
    await tester.tap(find.byTooltip('Health'));
    await settle(tester);
    final card = find.text('No insurance tracked yet');
    await tester.runAsync(
      () => Scrollable.ensureVisible(tester.element(card), alignment: 0.3),
    );
    await settle(tester);
    final before = tester.getRect(
      find.ancestor(of: card, matching: find.byType(BentoCard)).first,
    );

    // First frame: the page's window shows the card, exactly where it was.
    await tester.tap(card);
    await tester.pump();
    await tester.pump();
    final face = find.byType(RawImage);
    expect(face, findsWidgets);
    // The card is still pressed in a little (0.96 at most).
    expect(tester.getCenter(face.first).dx, closeTo(before.center.dx, 2));
    expect(tester.getCenter(face.first).dy, closeTo(before.center.dy, 2));

    // Open: only the page is left.
    await settle(tester);
    expect(face, findsNothing);

    await unmount(tester, db);
  });

  testWidgets('a form from the + sheet grows from its row, closes into +', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(420, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final db = AppDatabase(NativeDatabase.memory());
    await addHatch(tester, db);
    await pumpApp(tester, db);
    final plus = tester.getRect(find.byTooltip('Log'));

    await openHealthAdd(tester, 'Fill-up');
    final route = ModalRoute.of(tester.element(find.byType(FuelFormScreen)));
    expect(route, isA<SpringCardRoute>());

    await tester.pageBack();
    await tester.pump();
    final card = (route! as SpringCardRoute).card;
    expect(card.gone, isFalse);
    expect(card.rect.center.dx, closeTo(plus.center.dx, 1));
    expect(card.rect.center.dy, closeTo(plus.center.dy, 1));
    await settle(tester);
    expect(find.byType(FuelFormScreen), findsNothing);

    await unmount(tester, db);
  });

  testWidgets('More melts away as it closes into the bare ••• button', (
    tester,
  ) async {
    final db = AppDatabase(NativeDatabase.memory());
    await addHatch(tester, db);
    await pumpApp(tester, db);
    await tester.tap(find.byTooltip('More'));
    await settle(tester);

    double shown() => tester
        .widget<Opacity>(
          find
              .ancestor(
                of: find.byType(MoreScreen),
                matching: find.byType(Opacity),
              )
              // The nearest one thins the page over a card, not a button.
              .at(1),
        )
        .opacity;
    expect(shown(), 1);

    await tester.tap(find.byType(BackButton).last);
    await tester.pump();
    final seen = <double>[];
    while (find.byType(MoreScreen).evaluate().isNotEmpty && seen.length < 60) {
      seen.add(shown());
      // The real dots are showing through; a second set would drift past.
      expect(find.byType(RawImage), findsNothing);
      await tester.pump(const Duration(milliseconds: 16));
    }
    // Nothing solid is left to vanish when the page goes, and it never
    // drops out in one step on the way.
    expect(seen.last, lessThan(0.05));
    for (var i = 1; i < seen.length; i++) {
      expect(seen[i - 1] - seen[i], lessThan(0.15), reason: '$seen');
    }
    // The fade lasts through the landing instead of ending early.
    expect(seen.where((o) => o > 0.02 && o < 0.98).length, greaterThan(8));
    await settle(tester);

    await unmount(tester, db);
  });

  testWidgets('a page still grows out of the button on a slow computer', (
    tester,
  ) async {
    final db = AppDatabase(NativeDatabase.memory());
    await addHatch(tester, db);
    await pumpApp(tester, db);
    await tester.tap(find.byTooltip('More'));
    // Real time passes but no app time does: the tap is still fresh.
    sleep(const Duration(milliseconds: 700));
    await settle(tester);

    expect(
      find.ancestor(
        of: find.byType(MoreScreen),
        matching: find.byType(Opacity),
      ),
      findsWidgets,
    );
    await unmount(tester, db);
  });

  testWidgets('with reduce motion the card page just fades', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    final db = AppDatabase(NativeDatabase.memory());
    await addHatch(tester, db);
    await pumpApp(tester, db);
    await tester.tap(find.byTooltip('Health'));
    await settle(tester);

    final card = find.text('No insurance tracked yet');
    await tester.runAsync(
      () => Scrollable.ensureVisible(tester.element(card), alignment: 0.3),
    );
    await settle(tester);
    await tester.tap(card);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 120));
    // The page fades in instead of morphing out of the card.
    expect(
      find.ancestor(
        of: find.byType(InsuranceFormScreen),
        matching: find.byType(FadeTransition),
      ),
      findsWidgets,
    );
    expect(
      find.byWidgetPredicate(
        (w) => w is ClipRRect && w.clipper.runtimeType.toString() == '_Window',
      ),
      findsNothing,
    );
    await settle(tester);
    expect(find.widgetWithText(AppBar, 'Add insurance'), findsOneWidget);

    await unmount(tester, db);
  });

  testWidgets('the Fuel card opens over Home and closes back into it', (
    tester,
  ) async {
    final db = AppDatabase(NativeDatabase.memory());
    final v = await addHatch(tester, db);
    await tester.runAsync(() async {
      for (final (km, day) in [(48000, 1), (48400, 15)]) {
        await db.insertFuelLog(
          FuelLogsCompanion.insert(
            vehicleId: v,
            date: DateTime(2026, 11, day),
            odometerKm: km,
            liters: 30,
            pricePerLiter: 2.05,
            totalCost: 61.5,
          ),
        );
      }
    });
    await pumpApp(tester, db);

    final card = find.text('Fuel');
    await tester.runAsync(
      () => Scrollable.ensureVisible(tester.element(card), alignment: 0.3),
    );
    await settle(tester);
    await tester.tap(card);
    await tester.pump();
    // The card's picture may not be ready on the very first frame. The page
    // must not show without it, or its content flashes inside the card.
    if (find.byType(RawImage).evaluate().isEmpty) {
      final page = find.ancestor(
        of: find.byType(FuelScreen),
        matching: find.byType(Opacity),
      );
      // The nearest one thins the page as it lands.
      expect(tester.widget<Opacity>(page.at(1)).opacity, 0);
    }
    await tester.pump(const Duration(milliseconds: 16));
    expect(find.byType(RawImage), findsWidgets);
    await tester.pump(const Duration(milliseconds: 104));
    expect(
      ModalRoute.of(tester.element(find.byType(FuelScreen))),
      isA<SpringCardRoute>(),
    );
    await settle(tester);
    // Home never went away: the tab bar still says so.
    int tab() =>
        tester.widget<QuietTabBar>(find.byType(QuietTabBar)).selectedIndex;
    expect(tab(), 0);
    await tester.pageBack();
    await settle(tester);
    expect(find.byType(FuelScreen), findsNothing);
    expect(tab(), 0);

    await unmount(tester, db);
  });
}
