import 'dart:ui' show SemanticsAction, Tristate;

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/semantics.dart' show SemanticsNode;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:mileward/data/database.dart';

import 'helpers.dart';

/// Buttons a screen reader announces but can't press.
List<String> deadButtons() => [
  for (final SemanticsNode node in find.semantics.byPredicate((node) {
    final data = node.getSemanticsData();
    return data.flagsCollection.isButton &&
        data.flagsCollection.isEnabled != Tristate.isFalse &&
        !data.hasAction(SemanticsAction.tap);
  }).evaluate())
    '${node.getSemanticsData().label} ${node.getSemanticsData().tooltip}',
];

void main() {
  Future<AppDatabase> start(WidgetTester tester) async {
    tester.view.physicalSize = const Size(420, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final db = AppDatabase(NativeDatabase.memory());
    final v = await addHatch(tester, db);
    await tester.runAsync(
      () => db.insertTyre(
        TyresCompanion.insert(
          vehicleId: v,
          wheelPosition: const Value(WheelPosition.frontLeft),
          brand: 'Brand',
          model: const Value('One'),
          fittingDate: DateTime.now(),
        ),
      ),
    );
    await pumpApp(tester, db);
    return db;
  }

  testWidgets('a screen reader can change tab and log something', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final db = await start(tester);
    tester.semantics.tap(find.semantics.byLabel(RegExp('^Fuel, tab')));
    await settle(tester);
    expect(
      find.semantics
          .byLabel(RegExp('^Fuel, tab'))
          .evaluate()
          .single
          .getSemanticsData()
          .flagsCollection
          .isSelected,
      Tristate.isTrue,
    );
    tester.semantics.tap(
      find.semantics.byLabel('Log a fill-up, service or record'),
    );
    await settle(tester);
    expect(find.byType(BottomSheet), findsOneWidget);
    await unmount(tester, db);
    semantics.dispose();
  });

  testWidgets('a screen reader can copy a tyre', (tester) async {
    final semantics = tester.ensureSemantics();
    final db = await start(tester);
    GoRouter.of(tester.element(find.byType(Scaffold).first))
        .push('/tyre/new?vehicle=1');
    await settle(tester);
    await settle(tester);
    expect(find.widgetWithText(TextFormField, 'Brand'), findsOneWidget);
    tester.semantics.tap(find.semantics.byLabel(RegExp('^Copy Brand One')));
    await settle(tester);
    expect(find.widgetWithText(TextFormField, 'One'), findsOneWidget);
    await unmount(tester, db);
    semantics.dispose();
  });

  for (final path in [
    '/dashboard',
    '/history',
    '/fuel',
    '/health',
    '/more',
    '/warning-lights',
    '/tyres?vehicle=1',
    '/insurance?vehicle=1',
    '/road-tax?vehicle=1',
    '/tyre/1/edit?vehicle=1',
    '/insights',
    '/backup-restore',
    '/about',
    '/fuel/new?vehicle=1',
    '/service/new?vehicle=1',
    '/insurance/new?vehicle=1',
    '/road-tax/new?vehicle=1',
    '/tyre/new?vehicle=1',
    '/battery/new?vehicle=1',
    '/warranty/new?vehicle=1',
    '/vehicles/new',
    '/vehicles/1/edit',
  ]) {
    testWidgets('every button on $path can be pressed by a screen reader', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      final db = await start(tester);
      final router = GoRouter.of(tester.element(find.byType(Scaffold).first));
      const tabs = ['/dashboard', '/history', '/fuel', '/health'];
      tabs.contains(path) ? router.go(path) : router.push(path);
      await settle(tester);
      await settle(tester);
      expect(find.textContaining('Page Not Found'), findsNothing);
      expect(deadButtons(), isEmpty);
      await unmount(tester, db);
      semantics.dispose();
    });
  }
}
