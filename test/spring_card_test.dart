import 'dart:math' as math;

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/services.dart' show MethodCall, StandardMethodCodec;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:mileward/data/database.dart';
import 'package:mileward/features/health/cover_detail_screen.dart';
import 'package:mileward/features/health/tyres_screen.dart';
import 'package:mileward/widgets/bento.dart';
import 'package:mileward/widgets/card_expand.dart';
import 'package:mileward/widgets/quiet_tab_bar.dart';
import 'package:mileward/widgets/spring_card.dart';

import 'helpers.dart';

void main() {
  test('the spring overshoots a little and settles at 1', () {
    const c = SpringCurve(response: 0.40, dampingRatio: 0.78, seconds: 0.62);
    final values = [for (var i = 0; i <= 100; i++) c.transform(i / 100)];
    expect(values.first, 0);
    expect(values.last, 1);
    final peak = values.reduce((a, b) => a > b ? a : b);
    expect(peak, greaterThan(1.01));
    expect(peak, lessThan(1.06));
    // No jump at the end: the last step is as small as its neighbours.
    expect((values[100] - values[99]).abs(), lessThan(0.002));
  });

  Future<AppDatabase> withPolicy(WidgetTester tester) async {
    tester.view.physicalSize = const Size(420, 1800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final db = AppDatabase(NativeDatabase.memory());
    final v = await addHatch(tester, db);
    final now = DateTime.now();
    await tester.runAsync(
      () => db.insertInsurance(
        InsuranceCompanion.insert(
          vehicleId: v,
          insuranceType: InsuranceType.comprehensive,
          provider: const Value('Insurer A'),
          startDate: DateTime(now.year, now.month - 6, now.day),
          expiryDate: DateTime(now.year, now.month + 6, now.day),
        ),
      ),
    );
    await pumpApp(tester, db);
    return db;
  }

  Finder homeCard() => find.ancestor(
    of: find.text('Insurance ends in'),
    matching: find.byType(InkWell),
  );

  /// Drives the system predictive back gesture over the platform channel,
  /// exactly the way the framework's own predictive back tests do.
  Future<void> backGesture(
    WidgetTester tester,
    String method, [
    Map<String, dynamic>? arguments,
  ]) async {
    final data = const StandardMethodCodec().encodeMethodCall(
      MethodCall(method, arguments),
    );
    await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
      'flutter/backgesture',
      data,
      (_) {},
    );
  }

  testWidgets('the Home insurance card springs open into its page', (
    tester,
  ) async {
    final db = await withPolicy(tester);
    await tester.tap(homeCard().first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(
      ModalRoute.of(tester.element(find.byType(InsuranceScreen))),
      isA<SpringCardRoute>(),
    );
    await settle(tester);
    expect(find.text('Insurer A'), findsWidgets);

    await tester.pageBack();
    await settle(tester);
    expect(find.byType(InsuranceScreen), findsNothing);

    await unmount(tester, db);
  });

  testWidgets('a landing page never lifts off the edges of the screen', (
    tester,
  ) async {
    final db = await withPolicy(tester);
    await tester.tap(homeCard().first);
    await tester.pump();
    var arrived = false;
    for (var i = 0; i < 90; i++) {
      await tester.pump(const Duration(milliseconds: 8));
      final page = tester.getRect(find.byType(InsuranceScreen));
      arrived = arrived || page.top <= 0;
      if (!arrived) continue;
      expect(page.top, lessThan(0.01), reason: 'frame $i');
      expect(page.left, lessThan(0.01), reason: 'frame $i');
      expect(page.right, greaterThan(419.99), reason: 'frame $i');
      expect(page.bottom, greaterThan(1799.99), reason: 'frame $i');
    }
    expect(arrived, isTrue);
    await unmount(tester, db);
  });

  testWidgets("the card's words are gone before the page's show", (
    tester,
  ) async {
    final db = await withPolicy(tester);
    final picture = find.descendant(
      of: find.byType(Opacity),
      matching: find.byType(RawImage),
    );
    final glass = solidGlass(tester.element(homeCard().first));
    var seen = 0;
    Future<void> watch() async {
      for (var i = 0; i < 90; i++) {
        await tester.pump(const Duration(milliseconds: 8));
        if (picture.evaluate().isEmpty) continue;
        seen++;
        final cover = tester.widget<ColoredBox>(
          find.byKey(const ValueKey('cover')),
        );
        // Glass, not the near-black ground a dark card lets through.
        expect(cover.color, glass, reason: 'frame $i');
      }
    }

    await tester.tap(homeCard().first);
    await watch();
    expect(seen, greaterThan(3));
    seen = 0;
    await tester.pageBack();
    await watch();
    expect(seen, greaterThan(3));
    await unmount(tester, db);
  });

  group('a page closing into a card behind the tab bar', () {
    /// Opens the insurance card on a screen [height] tall and gives back how
    /// solid the page is over the bar, frame by frame, as [close] shuts it.
    Future<List<double>> closing(
      WidgetTester tester,
      double Function(Rect card) height,
      Future<void> Function() close,
    ) async {
      final db = await withPolicy(tester);
      final h = height(tester.getRect(homeCard().first));
      tester.view.physicalSize = Size(420, h);
      await settle(tester);
      final card = tester.getRect(homeCard().first);
      await tester.tapAt(card.topCenter + const Offset(0, 12));
      await settle(tester);
      expect(find.byType(InsuranceScreen), findsOneWidget);
      double solid() =>
          tester.widget<LandingMelt>(find.byType(LandingMelt)).solid;
      expect(solid(), 1, reason: 'open');

      final seen = <double>[];
      await close();
      for (var i = 0; i < 90; i++) {
        if (find.byType(LandingMelt).evaluate().isEmpty) break;
        seen.add(solid());
        await tester.pump(const Duration(milliseconds: 8));
      }
      expect(find.byType(InsuranceScreen), findsNothing);
      await unmount(tester, db);
      return seen;
    }

    // The glass is 76 px high from the bottom of a screen with no handle.
    double across(Rect card) => card.center.dy + 76;

    void melts(List<double> seen) {
      expect(seen.length, greaterThan(10));
      // Gone by the time the page is taken away, with no jump on the way.
      expect(seen.last, lessThan(0.03));
      for (var i = 1; i < seen.length; i++) {
        expect(seen[i - 1] - seen[i], inInclusiveRange(-0.001, 0.15));
      }
    }

    testWidgets('gives way to the bar as it lands', (tester) async {
      melts(await closing(tester, across, tester.pageBack));
    });

    testWidgets('also when swiped back', (tester) async {
      Map<String, dynamic> at(double progress) => {
        'touchOffset': [5.0, 300.0],
        'progress': progress,
        'swipeEdge': 0,
      };
      melts(
        await closing(tester, across, () async {
          await backGesture(tester, 'startBackGesture', at(0));
          await backGesture(tester, 'updateBackGestureProgress', at(0.3));
          await tester.pump();
          await backGesture(tester, 'commitBackGesture');
        }),
      );
    });

    testWidgets('but stays whole for a card clear of it', (tester) async {
      final seen = await closing(tester, (_) => 1800, tester.pageBack);
      expect(seen.toSet(), {1.0});
    });
  });

  testWidgets('the tab bar stays in front of a page as it opens and closes', (
    tester,
  ) async {
    final db = await withPolicy(tester);
    final spots = find.byType(BarSpot, skipOffstage: false);
    List<RenderBarSpot> all() => [
      for (final e in spots.evaluate()) e.renderObject! as RenderBarSpot,
    ];
    double topOf(RenderBarSpot spot) => tester
        .getTopLeft(
          find.descendant(
            of: find.byElementPredicate((e) => e.renderObject == spot).first,
            matching: find.byType(QuietTabBar),
          ),
        )
        .dy;
    final home = topOf(all().single);

    /// Where the double is, frame by frame, until it is gone again.
    Future<List<double>> watch() async {
      final seen = <double>[];
      for (var i = 0; i < 120; i++) {
        await tester.pump(const Duration(milliseconds: 8));
        // Never two bars, and never none.
        expect(all().where((s) => s.shown), hasLength(1), reason: 'frame $i');
        final copy = all().where((s) => s.isDouble).firstOrNull;
        if (copy == null) {
          if (seen.isNotEmpty) break;
          continue;
        }
        expect(copy.shown, isTrue);
        seen.add(topOf(copy));
      }
      return seen;
    }

    await tester.tap(homeCard().first);
    await tester.pump();
    final down = await watch();
    expect(down.first, closeTo(home, 4));
    expect(down.last, closeTo(1800, 0.5), reason: 'off the screen');

    await tester.pageBack();
    final up = await watch();
    expect(up.first, closeTo(1800, 12));
    expect(up.last, closeTo(home, 0.5), reason: 'where the bar is');
    for (var i = 1; i < up.length; i++) {
      expect(up[i], lessThanOrEqualTo(up[i - 1] + 0.01), reason: 'frame $i');
    }
    expect(find.byType(InsuranceScreen), findsNothing);
    expect(all().single.shown, isTrue);
    await unmount(tester, db);
  });

  testWidgets('a landing page thins out over the cards around its own', (
    tester,
  ) async {
    final db = await withPolicy(tester);
    final card = tester.getRect(homeCard().first);
    await tester.tapAt(card.topCenter + const Offset(0, 12));
    await settle(tester);
    LandingMelt melt() => tester.widget(find.byType(LandingMelt));
    expect(melt().spill, 1, reason: 'open');

    await tester.pageBack();
    final seen = <double>[];
    for (var i = 0; i < 90; i++) {
      if (find.byType(LandingMelt).evaluate().isEmpty) break;
      seen.add(melt().spill);
      // Only what lies outside the card itself is thinned.
      expect(melt().card.center, within(distance: 1, from: card.center));
      await tester.pump(const Duration(milliseconds: 8));
    }
    expect(find.byType(InsuranceScreen), findsNothing);
    expect(seen.last, lessThan(0.03));
    expect(seen.where((s) => s > 0.05 && s < 0.95).length, greaterThan(4));
    for (var i = 1; i < seen.length; i++) {
      expect(seen[i - 1] - seen[i], inInclusiveRange(-0.001, 0.25));
    }
    await unmount(tester, db);
  });

  group('the card a page came out of', () {
    RenderCardSpot spot(WidgetTester tester) => tester.renderObject(
      find.ancestor(of: homeCard().first, matching: find.byType(CardSpot)),
    );

    testWidgets('is away until the page is back in it', (tester) async {
      final db = await withPolicy(tester);
      expect(spot(tester).empty, isFalse);
      await tester.tap(homeCard().first);
      await settle(tester);
      expect(spot(tester).empty, isTrue, reason: 'open');

      await tester.pageBack();
      var frames = 0;
      for (var i = 0; i < 90; i++) {
        await tester.pump(const Duration(milliseconds: 8));
        final out = find.byType(LandingMelt).evaluate().isNotEmpty;
        if (out) frames++;
        // Never both, and never neither.
        expect(spot(tester).empty, out, reason: 'frame $i');
      }
      expect(frames, greaterThan(10));
      expect(spot(tester).empty, isFalse);
      await unmount(tester, db);
    });

    testWidgets('comes back after a back swipe too', (tester) async {
      final db = await withPolicy(tester);
      await tester.tap(homeCard().first);
      await settle(tester);
      Map<String, dynamic> at(double progress) => {
        'touchOffset': [5.0, 300.0],
        'progress': progress,
        'swipeEdge': 0,
      };
      await backGesture(tester, 'startBackGesture', at(0));
      await backGesture(tester, 'updateBackGestureProgress', at(0.4));
      await tester.pump();
      expect(spot(tester).empty, isTrue, reason: 'held halfway');
      await backGesture(tester, 'commitBackGesture');
      await settle(tester);
      expect(find.byType(InsuranceScreen), findsNothing);
      expect(spot(tester).empty, isFalse);
      await unmount(tester, db);
    });

    testWidgets('lands on the real ground, not a flat colour', (tester) async {
      final db = await withPolicy(tester);
      await tester.tap(homeCard().first);
      await settle(tester);
      double ground() => tester
          .widget<Opacity>(
            find
                .descendant(
                  of: find.byType(LandingMelt),
                  matching: find.byWidgetPredicate(
                    (w) => w is Positioned && w.key == const ValueKey('page'),
                  ),
                )
                .evaluate()
                .map(
                  (e) => find.descendant(
                    of: find.byElementPredicate((x) => x == e),
                    matching: find.byType(Opacity),
                  ),
                )
                .single
                .first,
          )
          .opacity;
      expect(ground(), 1, reason: 'open');
      await tester.pageBack();
      final seen = <double>[];
      for (var i = 0; i < 90; i++) {
        if (find.byType(LandingMelt).evaluate().isEmpty) break;
        seen.add(ground());
        await tester.pump(const Duration(milliseconds: 8));
      }
      expect(seen.last, lessThan(0.05));
      for (var i = 1; i < seen.length; i++) {
        expect(seen[i - 1] - seen[i], inInclusiveRange(-0.001, 0.35));
      }
      await unmount(tester, db);
    });
  });

  testWidgets('an emptied glass card stays glass in dark mode', (tester) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    final db = await withPolicy(tester);
    // The Fuel card only opens once something is logged.
    final v = (await allVehicles(tester, db)).single.id;
    await tester.runAsync(
      () => db.insertFuelLog(
        FuelLogsCompanion.insert(
          vehicleId: v,
          date: DateTime(2026, 11, 1),
          odometerKm: 48000,
          liters: 30,
          pricePerLiter: 2.05,
          totalCost: 61.5,
        ),
      ),
    );
    await settle(tester);
    final card = find.ancestor(
      of: find.text('Fuel'),
      matching: find.byType(BentoCard),
    );
    final context = tester.element(card.first);
    expect(Theme.of(context).brightness, Brightness.dark);
    final glass = solidGlass(context);
    expect(glass, isNot(groundBehindCards(context)));

    await tester.tap(find.text('Fuel').first);
    await tester.pump();
    var seen = 0;
    for (var i = 0; i < 40; i++) {
      await tester.pump(const Duration(milliseconds: 8));
      final picture = find.descendant(
        of: find.byType(Opacity),
        matching: find.byType(RawImage),
      );
      if (picture.evaluate().isEmpty) continue;
      seen++;
      final cover = tester.widget<ColoredBox>(
        find.byKey(const ValueKey('cover')),
      );
      expect(cover.color, glass, reason: 'frame $i');
    }
    expect(seen, greaterThan(3));
    await settle(tester);
    await unmount(tester, db);
  });

  testWidgets('pulling the page down from the top closes it', (tester) async {
    final db = await withPolicy(tester);
    await tester.tap(homeCard().first);
    await settle(tester);

    // A short pull springs back.
    await tester.drag(find.text('DETAILS'), const Offset(0, 60));
    await settle(tester);
    expect(find.byType(InsuranceScreen), findsOneWidget);

    // A long pull closes the page.
    await tester.drag(find.text('DETAILS'), const Offset(0, 260));
    await settle(tester);
    expect(find.byType(InsuranceScreen), findsNothing);

    await unmount(tester, db);
  });

  testWidgets('a pulled page follows the angle of the finger', (tester) async {
    final db = await withPolicy(tester);
    await tester.tap(homeCard().first);
    await settle(tester);
    double centreX() => tester.getCenter(find.text('DETAILS')).dx;
    final rest = centreX();

    // Pull down and to the right, holding the finger there.
    final g = await tester.startGesture(tester.getCenter(find.text('DETAILS')));
    for (var i = 0; i < 10; i++) {
      await g.moveBy(const Offset(10, 8));
      await tester.pump(const Duration(milliseconds: 16));
    }
    expect(centreX(), greaterThan(rest + 20)); // followed to the right

    // Back up to the top: it is not closed, and comes back to centre.
    for (var i = 0; i < 12; i++) {
      await g.moveBy(const Offset(0, -10));
      await tester.pump(const Duration(milliseconds: 16));
    }
    await g.up();
    await settle(tester);
    expect(find.byType(InsuranceScreen), findsOneWidget);
    expect(centreX(), closeTo(rest, 0.5));

    // A short diagonal pull springs back to centre too.
    await tester.drag(find.text('DETAILS'), const Offset(-80, 60));
    await settle(tester);
    expect(find.byType(InsuranceScreen), findsOneWidget);
    expect(centreX(), closeTo(rest, 0.5));

    // A long diagonal pull closes it.
    await tester.drag(find.text('DETAILS'), const Offset(-120, 260));
    await settle(tester);
    expect(find.byType(InsuranceScreen), findsNothing);

    await unmount(tester, db);
  });

  testWidgets('the card wobbles as the page lands back in it', (tester) async {
    final db = await withPolicy(tester);
    await tester.tap(homeCard().first);
    await settle(tester);

    double cardScale() {
      // The card's own scale: the first Transform inside its tap card.
      final tapCard = find
          .ancestor(
            of: homeCard().first,
            matching: find.byWidgetPredicate(
              (w) => w.runtimeType.toString() == '_TapCard',
            ),
          )
          .first;
      final t = tester.widget<Transform>(
        find.descendant(of: tapCard, matching: find.byType(Transform)).first,
      );
      return t.transform.storage[0]; // x scale
    }

    expect(cardScale(), 1);
    await tester.pageBack();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500)); // page closed
    expect(find.byType(InsuranceScreen), findsNothing);
    await tester.pump(); // the wobble's clock starts on this frame
    await tester.pump(const Duration(milliseconds: 60));
    final dip = cardScale();
    expect(dip, lessThan(0.995));
    expect(dip, greaterThan(0.94));
    await settle(tester);
    expect(cardScale(), closeTo(1, 0.001));

    await unmount(tester, db);
  });

  testWidgets('the Home road tax card springs open too', (tester) async {
    tester.view.physicalSize = const Size(420, 1800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final db = AppDatabase(NativeDatabase.memory());
    final v = await addHatch(tester, db);
    final now = DateTime.now();
    await tester.runAsync(
      () => db.insertRoadTax(
        RoadTaxCompanion.insert(
          vehicleId: v,
          roadTaxType: RoadTaxType.privateVehicle,
          expiryDate: DateTime(now.year, now.month + 5, now.day),
        ),
      ),
    );
    await pumpApp(tester, db);
    await tester.tap(
      find
          .ancestor(
            of: find.text('Road tax ends in'),
            matching: find.byType(InkWell),
          )
          .first,
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(
      ModalRoute.of(tester.element(find.byType(RoadTaxScreen))),
      isA<SpringCardRoute>(),
    );
    await settle(tester);
    await unmount(tester, db);
  });

  testWidgets('the Home tyre card springs open too', (tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    final v = await addHatch(tester, db);
    await tester.runAsync(
      () => db.insertTyre(
        TyresCompanion.insert(
          vehicleId: v,
          wheelPosition: const Value(WheelPosition.frontLeft),
          brand: 'Brand A',
          fittingDate: DateTime(2025, 1, 1),
        ),
      ),
    );
    await pumpApp(tester, db);
    // Fuel comes first on Home, so the tyres sit below this small screen.
    final tyres = find.bySemanticsLabel(RegExp('^Tyres:'));
    await tester.scrollUntilVisible(
      tyres,
      150,
      scrollable: find.byType(Scrollable).first,
    );
    await settle(tester);
    await tester.tap(tyres);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(
      ModalRoute.of(tester.element(find.byType(TyresScreen))),
      isA<SpringCardRoute>(),
    );
    await settle(tester);
    await unmount(tester, db);
  });

  testWidgets('a predictive back swipe commits and closes the spring page', (
    tester,
  ) async {
    final db = await withPolicy(tester);
    await tester.tap(homeCard().first);
    await settle(tester);
    expect(find.byType(InsuranceScreen), findsOneWidget);

    // Start the system back gesture at the left edge: the page claims it and
    // stays fully open (progress 0).
    await backGesture(tester, 'startBackGesture', {
      'touchOffset': <double>[5.0, 300.0],
      'progress': 0.0,
      'swipeEdge': 0,
    });
    await tester.pump();
    final route =
        ModalRoute.of(tester.element(find.byType(InsuranceScreen)))!
            as SpringCardRoute;
    expect(route.backT.value, 1.0);

    // Drag it most of the way across; the page follows the finger.
    await backGesture(tester, 'updateBackGestureProgress', {
      'touchOffset': <double>[300.0, 300.0],
      'progress': 0.6,
      'swipeEdge': 0,
    });
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500)); // it catches up
    expect(route.backT.value, closeTo(0.4, 1e-3));

    // Commit: the page finishes shrinking into the card and the route pops.
    await backGesture(tester, 'commitBackGesture');
    await tester.pump(); // the settle-to-card animation starts
    await tester.pump(const Duration(milliseconds: 320)); // it lands, pop fires
    await tester.pump(const Duration(milliseconds: 400)); // the pop resolves
    expect(find.byType(InsuranceScreen), findsNothing);

    await unmount(tester, db);
  });

  testWidgets('a predictive back swipe cancels and restores the spring page', (
    tester,
  ) async {
    final db = await withPolicy(tester);
    await tester.tap(homeCard().first);
    await settle(tester);

    await backGesture(tester, 'startBackGesture', {
      'touchOffset': <double>[5.0, 300.0],
      'progress': 0.0,
      'swipeEdge': 0,
    });
    await tester.pump();
    final route =
        ModalRoute.of(tester.element(find.byType(InsuranceScreen)))!
            as SpringCardRoute;
    expect(route.backT.value, 1.0);

    await backGesture(tester, 'updateBackGestureProgress', {
      'touchOffset': <double>[200.0, 300.0],
      'progress': 0.5,
      'swipeEdge': 0,
    });
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500)); // it catches up
    expect(route.backT.value, closeTo(0.5, 1e-3));

    // Cancel: the page springs back open and the route's transition resumes.
    await backGesture(tester, 'cancelBackGesture');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 320));
    expect(route.backT.value, isNull); // handed back to the route
    expect(find.byType(InsuranceScreen), findsOneWidget);

    await unmount(tester, db);
  });

  testWidgets('a predictive back swipe drifts the page with the finger', (
    tester,
  ) async {
    final db = await withPolicy(tester);
    await tester.tap(homeCard().first);
    await settle(tester);

    // Start at the left edge; the page has not drifted yet.
    await backGesture(tester, 'startBackGesture', {
      'touchOffset': <double>[5.0, 300.0],
      'progress': 0.0,
      'swipeEdge': 0,
    });
    await tester.pump();
    final route =
        ModalRoute.of(tester.element(find.byType(InsuranceScreen)))!
            as SpringCardRoute;
    expect(route.backFollowX.value, 0);

    // Drag 200 px to the right: damped, the page drifts 30 px.
    await backGesture(tester, 'updateBackGestureProgress', {
      'touchOffset': <double>[205.0, 300.0],
      'progress': 0.5,
      'swipeEdge': 0,
    });
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500)); // it catches up
    expect(route.backFollowX.value, closeTo(30, 1e-3));

    // A long drag is capped so the page can't be flung off.
    await backGesture(tester, 'updateBackGestureProgress', {
      'touchOffset': <double>[415.0, 300.0],
      'progress': 0.9,
      'swipeEdge': 0,
    });
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500)); // it catches up
    // _kBackFollowMax
    expect(route.backFollowX.value, closeTo(50, 1e-3));

    // Committing eases the drift back toward the card before it pops.
    await backGesture(tester, 'commitBackGesture');
    await tester.pump(); // the settle starts
    await tester.pump(const Duration(milliseconds: 100)); // mid-settle
    expect(route.backFollowX.value, lessThan(50)); // easing home
    await tester.pump(const Duration(milliseconds: 400)); // lands + pops
    expect(find.byType(InsuranceScreen), findsNothing);

    await unmount(tester, db);
  });

  testWidgets('a back swipe rounds the corners as pulling down does', (
    tester,
  ) async {
    final db = await withPolicy(tester);
    await tester.tap(homeCard().first);
    await settle(tester);
    final page = find.byType(InsuranceScreen);
    final route = ModalRoute.of(tester.element(page))! as SpringCardRoute;
    double corner() => tester
        .widgetList<ClipRSuperellipse>(
          find.ancestor(of: page, matching: find.byType(ClipRSuperellipse)),
        )
        .map((c) => c.clipper)
        .nonNulls
        .single
        .getClip(const Size(420, 1800))
        .tlRadiusX;
    expect(corner(), 0);

    route.pull.value = 100;
    await tester.pump();
    final pulled = corner();
    expect(pulled, greaterThan(10));
    route.pull.value = 0;
    await tester.pump();

    Future<void> at(String method, double progress) =>
        backGesture(tester, method, {
          'touchOffset': <double>[400 * progress, 300.0],
          'progress': progress,
          'swipeEdge': 0,
        });
    await at('startBackGesture', 0);
    await tester.pump();
    expect(corner(), 0); // grows from square, no jump
    for (final progress in [0.12, 0.4, 0.8]) {
      await at('updateBackGestureProgress', progress);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(corner(), closeTo(pulled, 1), reason: 'at $progress');
    }

    await backGesture(tester, 'cancelBackGesture');
    await settle(tester);
    expect(corner(), 0);
    await unmount(tester, db);
  });

  testWidgets('a back swipe keeps the whole page on screen', (tester) async {
    final db = await withPolicy(tester);
    await tester.tap(homeCard().first);
    await settle(tester);
    final page = find.byType(InsuranceScreen);
    Rect shown() {
      final clip = find.ancestor(
        of: page,
        matching: find.byWidgetPredicate(
          (w) => w is ClipRSuperellipse && w.clipper != null,
        ),
      );
      final r = tester
          .widget<ClipRSuperellipse>(clip)
          .clipper!
          .getClip(const Size(420, 1800));
      return Rect.fromLTRB(
        r.left,
        r.top,
        r.right,
        r.bottom,
      ).shift(tester.getTopLeft(clip));
    }

    // From either edge; the finger travels most of the screen.
    for (final (edge, from, way) in [(0, 0.0, 1), (1, 420.0, -1)]) {
      Future<void> at(String method, double progress) =>
          backGesture(tester, method, {
            'touchOffset': <double>[from + way * 400 * progress, 300.0],
            'progress': progress,
            'swipeEdge': edge,
          });
      await at('startBackGesture', 0);
      await tester.pump();
      expect(shown().width, 420); // no jump as it starts
      for (final progress in [0.2, 0.4, 0.8]) {
        await at('updateBackGestureProgress', progress);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));
        final r = shown();
        final why = 'edge $edge at $progress: $r';
        expect(r.left, greaterThanOrEqualTo(7.9), reason: why);
        expect(r.right, lessThanOrEqualTo(412.1), reason: why);
        expect((r.center.dx - 210) * way, greaterThan(1), reason: why);
      }
      await backGesture(tester, 'cancelBackGesture');
      await settle(tester);
      expect(shown(), const Rect.fromLTWH(0, 0, 420, 1800));
    }
    await unmount(tester, db);
  });

  testWidgets('a slow back swipe moves the page on every frame', (
    tester,
  ) async {
    final db = await withPolicy(tester);
    await tester.tap(homeCard().first);
    await settle(tester);
    Future<void> at(String method, double x) => backGesture(tester, method, {
      'touchOffset': <double>[x, 300.0],
      'progress': x / 400,
      'swipeEdge': 0,
    });
    await at('startBackGesture', 0);
    await tester.pump();
    final route =
        ModalRoute.of(tester.element(find.byType(InsuranceScreen)))!
            as SpringCardRoute;

    // A slow finger: Android reports it only every fourth frame.
    final moved = <double>[];
    var last = route.backT.value!;
    for (var frame = 0; frame < 60; frame++) {
      if (frame % 4 == 0) await at('updateBackGestureProgress', 4.0 + frame);
      await tester.pump(const Duration(microseconds: 16667));
      final now = route.backT.value!;
      if (frame >= 20) moved.add(last - now);
      last = now;
    }
    // 4 px in 4 frames is 0.0025 a frame. No standing still, no jumps.
    expect(moved.reduce(math.min), greaterThan(0.0015));
    expect(moved.reduce(math.max), lessThan(0.0035));

    await backGesture(tester, 'cancelBackGesture');
    await settle(tester);
    expect(route.backT.value, isNull);
    await unmount(tester, db);
  });

  testWidgets('a back button event is left to the normal pop', (tester) async {
    final db = await withPolicy(tester);
    await tester.tap(homeCard().first);
    await settle(tester);

    // A button back carries no touch point, so it is not a predictive
    // gesture and the spring route must not claim it.
    await backGesture(tester, 'startBackGesture', {
      'touchOffset': null,
      'progress': 0.0,
      'swipeEdge': 0,
    });
    await tester.pump();
    final route =
        ModalRoute.of(tester.element(find.byType(InsuranceScreen)))!
            as SpringCardRoute;
    expect(route.backT.value, isNull);

    // Committing falls through to the ordinary pop and close transition.
    await backGesture(tester, 'commitBackGesture');
    await tester.pump();
    await settle(tester);
    expect(find.byType(InsuranceScreen), findsNothing);

    await unmount(tester, db);
  });

  group('every page pulls down to close', () {
    Future<AppDatabase> open(WidgetTester tester, String path) async {
      tester.view.physicalSize = const Size(420, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      final db = AppDatabase(NativeDatabase.memory());
      final v = await addHatch(tester, db);
      await tester.runAsync(
        () => db.insertServiceVisit(
          ServiceVisitsCompanion.insert(
            vehicleId: v,
            date: DateTime.now(),
            cost: const Value(200),
          ),
        ),
      );
      await pumpApp(tester, db);
      // Mark a card the way a tap does, then open the page from it.
      final card = tester.element(find.byType(BentoCard).first);
      CardLaunch.mark(LaunchOrigin(context: card, face: GlobalKey()));
      GoRouter.of(card).push(path);
      await settle(tester);
      // Some forms read their record first.
      await settle(tester);
      return db;
    }

    bool pageOpen(WidgetTester tester) =>
        GoRouter.of(tester.element(find.byType(Scaffold).first)).canPop();

    for (final path in [
      '/more',
      '/insights',
      '/warning-lights',
      '/backup-restore',
      '/about',
      '/history/log',
      '/fuel/log',
      '/fuel/new?vehicle=1',
      '/service/new?vehicle=1',
      '/service/1/edit?vehicle=1',
      '/insurance/new?vehicle=1',
      '/road-tax/new?vehicle=1',
      '/tyre/new?vehicle=1',
      '/battery/new?vehicle=1',
      '/warranty/new?vehicle=1',
      '/vehicles/new',
      '/setup',
      '/vehicles/1/edit',
    ]) {
      testWidgets(path, (tester) async {
        final db = await open(tester, path);
        expect(pageOpen(tester), isTrue);
        await tester.dragFrom(const Offset(210, 300), const Offset(0, 300));
        await settle(tester);
        expect(pageOpen(tester), isFalse);
        await unmount(tester, db);
      });
    }

    testWidgets('but not a form with something typed in it', (tester) async {
      final db = await open(tester, '/service/new?vehicle=1');
      await tester.enterText(find.byType(TextFormField).first, '50000');
      await tester.pump();
      await tester.dragFrom(const Offset(210, 300), const Offset(0, 300));
      await settle(tester);
      expect(pageOpen(tester), isTrue);
      expect(find.text('50000'), findsOneWidget);
      await unmount(tester, db);
    });

    testWidgets('nor on a sideways swipe that drifts down', (tester) async {
      final db = await open(tester, '/insights');
      final chips = find.text('All time');
      final route = ModalRoute.of(tester.element(chips))! as SpringCardRoute;
      final g = await tester.startGesture(tester.getCenter(chips));
      for (var i = 0; i < 10; i++) {
        await g.moveBy(const Offset(12, 3));
        await tester.pump(const Duration(milliseconds: 16));
      }
      expect(route.pull.value, 0);
      await g.up();
      await settle(tester);
      expect(pageOpen(tester), isTrue);
      await unmount(tester, db);
    });
  });
}
