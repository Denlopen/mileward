import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:mileward/data/database.dart';
import 'package:mileward/features/dashboard/dashboard_screen.dart';
import 'package:mileward/features/fuel/fuel_screen.dart';
import 'package:mileward/features/service/service_screen.dart';
import 'package:mileward/widgets/bento.dart';
import 'package:mileward/widgets/quiet_tab_bar.dart';

import 'helpers.dart';

void main() {
  Future<AppDatabase> pump(WidgetTester tester) async {
    tester.view.physicalSize = const Size(420, 1800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final db = AppDatabase(NativeDatabase.memory());
    await addHatch(tester, db);
    await pumpApp(tester, db);
    return db;
  }

  int selected(WidgetTester tester) =>
      tester.widget<QuietTabBar>(find.byType(QuietTabBar)).selectedIndex;

  /// How filled in each tab's icon is, first to last.
  List<double> fills(WidgetTester tester) => [
    for (final icon in const [
      Icons.home_rounded,
      Icons.watch_later_rounded,
      Icons.local_gas_station_rounded,
      Icons.favorite_rounded,
    ])
      tester
          .widget<FadeTransition>(
            find
                .ancestor(
                  of: find.descendant(
                    of: find.byType(QuietTabBar),
                    matching: find.byIcon(icon),
                  ),
                  matching: find.byType(FadeTransition),
                )
                .first,
          )
          .opacity
          .value,
  ];

  testWidgets('the tab bar keeps step with the finger', (tester) async {
    final db = await pump(tester);
    expect(fills(tester), [1, 0, 0, 0]);

    final g = await tester.startGesture(const Offset(350, 900));
    await g.moveBy(const Offset(-30, 0)); // past the touch slop
    await tester.pump();
    for (var i = 0; i < 6; i++) {
      await g.moveBy(const Offset(-30, 0));
      await tester.pump(const Duration(milliseconds: 16));
      final gone =
          (210 - tester.getCenter(find.byType(DashboardScreen)).dx) / 420;
      expect(fills(tester)[0], closeTo(1 - gone, 0.01));
      expect(fills(tester)[1], closeTo(gone, 0.01));
    }
    // Back over the start: the first tab has nothing on its other side.
    await g.moveBy(const Offset(280, 0));
    await tester.pump();
    expect(fills(tester), [1, 0, 0, 0]);

    await g.moveBy(const Offset(-300, 0));
    await tester.pump(const Duration(milliseconds: 16));
    await g.up();
    await tester.pump();
    // Let go, but not there yet: it goes on from where it was.
    expect(selected(tester), 1);
    expect(fills(tester)[1], inExclusiveRange(0.3, 1));
    await settle(tester);
    expect(fills(tester), [0, 1, 0, 0]);
    await unmount(tester, db);
  });

  testWidgets('a tap across the bar skips the tabs between', (tester) async {
    final db = await pump(tester);
    await tester.tap(find.byTooltip('Health'));
    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 80));
    final [home, history, fuel, health] = fills(tester);
    expect(health, inExclusiveRange(0, 1));
    expect(home, closeTo(1 - health, 0.01));
    expect([history, fuel], [0, 0]);
    await settle(tester);
    expect(fills(tester), [0, 0, 0, 1]);
    await unmount(tester, db);
  });

  testWidgets('a long sideways swipe moves to the next tab', (tester) async {
    final db = await pump(tester);
    expect(selected(tester), 0); // starts on Home

    // Drag well past the commit threshold to the left: History takes over.
    final g = await tester.startGesture(const Offset(350, 900));
    for (var i = 0; i < 10; i++) {
      await g.moveBy(const Offset(-30, 0));
      await tester.pump(const Duration(milliseconds: 16));
    }
    await g.up();
    await settle(tester);

    expect(selected(tester), 1);

    await unmount(tester, db);
  });

  testWidgets('the tabs stay under the finger, next one already there', (
    tester,
  ) async {
    final db = await pump(tester);
    // Centres: the depth scale shrinks a tab about its middle.
    double x(Type screen) => tester.getCenter(find.byType(screen)).dx - 210;

    final g = await tester.startGesture(const Offset(350, 900));
    await g.moveBy(const Offset(-30, 0)); // past the touch slop
    await tester.pump();
    final start = x(DashboardScreen);
    for (var i = 1; i <= 5; i++) {
      await g.moveBy(const Offset(-30, 0));
      await tester.pump(const Duration(milliseconds: 8));
      expect(x(DashboardScreen), closeTo(start - 30 * i, 0.5));
      // Never opened before, yet built and right beside it.
      expect(x(ServiceScreen), closeTo(start - 30 * i + 420, 0.5));
    }
    await g.up();
    await settle(tester);
    expect(selected(tester), 1);

    await unmount(tester, db);
  });

  testWidgets('one wash stays put behind the tabs as they slide', (
    tester,
  ) async {
    final db = await pump(tester);
    final wash = find.byType(TintGlow, skipOffstage: false);
    expect(wash, findsOneWidget);

    final g = await tester.startGesture(const Offset(350, 900));
    for (var i = 0; i < 6; i++) {
      await g.moveBy(const Offset(-30, 0));
      await tester.pump(const Duration(milliseconds: 16));
    }
    // Both tabs are on screen, over the same unmoved ground.
    expect(wash, findsOneWidget);
    expect(tester.getRect(wash), const Rect.fromLTWH(0, 0, 420, 1800));
    await g.up();
    await settle(tester);

    await unmount(tester, db);
  });

  testWidgets('a tab caught while settling does not jump', (tester) async {
    final db = await pump(tester);
    double x() => tester.getCenter(find.byType(ServiceScreen)).dx - 210;

    await tester.flingFrom(const Offset(350, 900), const Offset(-150, 0), 900);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
    expect(selected(tester), 1);
    final before = x();
    expect(before, greaterThan(20)); // still on its way

    final g = await tester.startGesture(const Offset(200, 900));
    await g.moveBy(const Offset(-20, 0));
    await tester.pump();
    expect(x(), closeTo(before, 25));
    await g.up();
    await settle(tester);
    expect(x(), closeTo(0, 0.5));
    expect(selected(tester), 1);

    await unmount(tester, db);
  });

  testWidgets('a tap while a swipe settles does not send it back', (
    tester,
  ) async {
    final db = await pump(tester);
    double x() => tester.getCenter(find.byType(ServiceScreen)).dx - 210;

    await tester.flingFrom(const Offset(350, 900), const Offset(-150, 0), 900);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
    expect(selected(tester), 1);
    var last = x();
    expect(last, greaterThan(20)); // still on its way

    await tester.tapAt(const Offset(210, 1500));
    for (var i = 0; i < 60; i++) {
      await tester.pump(const Duration(milliseconds: 16));
      // Always nearer, give or take the spring's small overshoot.
      expect(x().abs(), lessThan(last.abs() + 5), reason: 'frame $i');
      last = x();
    }
    expect(last, closeTo(0, 0.5));
    expect(selected(tester), 1);
    await settle(tester);

    await unmount(tester, db);
  });

  testWidgets('a tab sliding away takes no taps but can be caught', (
    tester,
  ) async {
    final db = await pump(tester);
    final page = tester.renderObject(find.byType(DashboardScreen));

    await tester.flingFrom(const Offset(350, 900), const Offset(-150, 0), 900);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 30));
    expect(selected(tester), 1);
    final edge = tester.getRect(find.byType(DashboardScreen)).right;
    expect(edge, greaterThan(60)); // Home still shows on the left

    final hit = tester.hitTestOnBinding(Offset(edge / 2, 900));
    expect(hit.path.map((e) => e.target), isNot(contains(page)));

    // A finger put down there still takes hold of the pages.
    final before = tester.getCenter(find.byType(ServiceScreen)).dx;
    final g = await tester.startGesture(Offset(edge / 2, 900));
    await g.moveBy(const Offset(30, 0));
    await tester.pump();
    await g.moveBy(const Offset(40, 0));
    await tester.pump();
    expect(
      tester.getCenter(find.byType(ServiceScreen)).dx,
      greaterThan(before),
    );
    await g.up();
    await settle(tester);
    await unmount(tester, db);
  });

  testWidgets('a second flick counts even before the screen redraws', (
    tester,
  ) async {
    final db = await pump(tester);
    Future<void> flick(double dx) async {
      final g = await tester.startGesture(Offset(210 - dx / 2, 900));
      for (var i = 1; i <= 5; i++) {
        await g.moveBy(
          Offset(dx / 5, 0),
          timeStamp: Duration(milliseconds: 14 * i),
        );
      }
      await g.up(timeStamp: const Duration(milliseconds: 71));
    }

    // No frame in between, as when the phone is busy building the next tab.
    await flick(-270);
    await flick(-270);
    await settle(tester);
    expect(selected(tester), 2);
    expect(tester.getCenter(find.byType(FuelScreen)).dx, closeTo(210, 0.5));

    // And there and back again ends where it started.
    await flick(270);
    await flick(-270);
    await settle(tester);
    expect(selected(tester), 2);
    expect(tester.getCenter(find.byType(FuelScreen)).dx, closeTo(210, 0.5));

    await unmount(tester, db);
  });

  testWidgets('a short swipe springs back to the same tab', (tester) async {
    final db = await pump(tester);
    expect(selected(tester), 0);

    // A small, slow drag is under both the distance and fling thresholds.
    final g = await tester.startGesture(const Offset(350, 900));
    for (var i = 0; i < 4; i++) {
      await g.moveBy(const Offset(-10, 0));
      await tester.pump(const Duration(milliseconds: 60));
    }
    await g.up();
    await settle(tester);

    expect(selected(tester), 0);

    await unmount(tester, db);
  });

  testWidgets('a tab bar tap glides across, and can turn back halfway', (
    tester,
  ) async {
    final db = await pump(tester);
    double x(Type screen) => tester.getTopLeft(find.byType(screen)).dx;

    await tester.tap(find.byTooltip('Fuel'));
    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 80));
    // Both are on screen, side by side, on the way.
    expect(x(DashboardScreen), inExclusiveRange(-420, 0));
    expect(x(FuelScreen), inExclusiveRange(0, 420));

    final before = x(FuelScreen);
    await tester.tap(find.byTooltip('Home'));
    await tester.pump();
    expect(x(FuelScreen), closeTo(before, 25)); // no jump
    await settle(tester);
    expect(x(DashboardScreen), 0);
    expect(find.byType(FuelScreen), findsNothing);
    expect(selected(tester), 0);

    await unmount(tester, db);
  });

  testWidgets('with reduce motion a tab bar tap is instant', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    final db = await pump(tester);
    await tester.tap(find.byTooltip('Fuel'));
    await tester.pump();
    await tester.pump();
    expect(find.byType(DashboardScreen), findsNothing);
    expect(tester.getTopLeft(find.byType(FuelScreen)).dx, 0);

    await settle(tester);
    await unmount(tester, db);
  });
}
