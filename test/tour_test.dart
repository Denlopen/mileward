import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:mileward/data/database.dart';
import 'package:mileward/data/providers.dart';
import 'package:mileward/features/more/more_screen.dart';
import 'package:mileward/features/tour/tour.dart';
import 'package:mileward/main.dart';

import 'helpers.dart';

void main() {
  late Directory folder;
  setUp(() => folder = Directory.systemTemp.createTempSync('tour'));
  tearDown(() => folder.deleteSync(recursive: true));
  bool seen() => File('${folder.path}/tour_seen').existsSync();

  void phone(WidgetTester tester, [Size size = const Size(411, 890)]) {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  /// The app with its tour on; helpers.dart's runs without one, as there is
  /// no app folder in a test.
  Future<void> start(WidgetTester tester, AppDatabase db) async {
    await tester.pumpWidget(
      ProviderScope(
        key: UniqueKey(),
        overrides: [
          databaseProvider.overrideWithValue(db),
          tourProvider.overrideWith(() => Tour(() async => folder)),
        ],
        child: const MilewardApp(),
      ),
    );
    await settle(tester);
    await settle(tester);
  }

  Finder title(TourStop s) => find.text(s.title);
  Rect spot(WidgetTester tester, TourStop s) => tester.getRect(
    find.byWidgetPredicate((w) => w is TourSpot && w.stop == s),
  );

  testWidgets('waits for the first car, then runs once', (tester) async {
    phone(tester);
    final db = AppDatabase(NativeDatabase.memory());
    await start(tester, db);
    expect(title(TourStop.due), findsNothing);

    await addHatch(tester, db);
    await settle(tester);
    await settle(tester);
    for (final s in TourStop.values) {
      expect(title(s), findsOneWidget, reason: s.name);
      expect(seen(), isFalse);
      await tester.tap(find.text(s == TourStop.values.last ? 'Done' : 'Next'));
      await settle(tester);
    }
    expect(title(TourStop.values.last), findsNothing);
    expect(seen(), isTrue);

    await start(tester, db);
    expect(title(TourStop.due), findsNothing);
    await unmount(tester, db);
  });

  testWidgets('Skip ends it for good', (tester) async {
    phone(tester);
    final db = AppDatabase(NativeDatabase.memory());
    await addHatch(tester, db);
    await start(tester, db);
    await tester.tap(find.text('Skip'));
    await settle(tester);
    expect(title(TourStop.due), findsNothing);
    expect(seen(), isTrue);
    await unmount(tester, db);
  });

  testWidgets('Back returns to the stop before', (tester) async {
    phone(tester);
    final db = AppDatabase(NativeDatabase.memory());
    await addHatch(tester, db);
    await start(tester, db);
    await tester.tap(find.text('Next'));
    await settle(tester);
    expect(title(TourStop.log), findsOneWidget);

    await tester.binding.handlePopRoute();
    await settle(tester);
    expect(title(TourStop.due), findsOneWidget);
    expect(title(TourStop.log), findsNothing);

    await tester.binding.handlePopRoute();
    await settle(tester);
    expect(title(TourStop.due), findsNothing);
    await unmount(tester, db);
  });

  testWidgets('More shows it again', (tester) async {
    phone(tester);
    File('${folder.path}/tour_seen').createSync();
    final db = AppDatabase(NativeDatabase.memory());
    await addHatch(tester, db);
    await start(tester, db);
    expect(title(TourStop.due), findsNothing);

    await tester.tap(find.byTooltip('More'));
    await settle(tester);
    await tester.tap(find.text('Show the tour'));
    await settle(tester);
    await settle(tester);
    expect(find.byType(MoreScreen), findsNothing);
    expect(title(TourStop.due), findsOneWidget);
    await unmount(tester, db);
  });

  for (final (size, text) in const [
    (Size(411, 890), 1.0),
    (Size(411, 890), 1.3),
    (Size(360, 640), 1.0),
  ]) {
    testWidgets('never covers what it points at: $size at $text', (
      tester,
    ) async {
      phone(tester, size);
      tester.platformDispatcher.textScaleFactorTestValue = text;
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      final db = AppDatabase(NativeDatabase.memory());
      await addHatch(tester, db);
      await start(tester, db);
      for (final s in TourStop.values) {
        final card = tester.getRect(
          find
              .ancestor(of: title(s), matching: find.byType(BackdropFilter))
              .first,
        );
        final at = spot(tester, s);
        final screen = Offset.zero & size;
        expect(card.overlaps(at), isFalse, reason: '${s.name}: $card $at');
        expect(screen.intersect(card), card, reason: s.name);
        expect(screen.intersect(at), at, reason: s.name);
        if (s == TourStop.values.last) break;
        await tester.tap(find.text('Next'));
        await settle(tester);
      }
      await unmount(tester, db);
    });
  }
}
