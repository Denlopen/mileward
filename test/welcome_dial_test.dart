import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mileward/data/database.dart';
import 'package:mileward/features/setup/setup_screen.dart';
import 'package:mileward/features/setup/welcome_view.dart';
import 'package:mileward/widgets/fade_through.dart';

import 'helpers.dart';

void main() {
  test('the needle holds a speed, near but never quite steady', () {
    const frame = 1 / 60;
    expect(needleAt(0), 0);
    var rising = 0, falling = 0;
    var low = 1.0, high = 0.0;
    for (var t = 3.0; t < 120; t += frame) {
      final now = needleAt(t);
      final step = now - needleAt(t - frame);
      step > 0 ? rising++ : falling++;
      expect(step.abs(), lessThan(0.002), reason: 'a jump at $t');
      if (now < low) low = now;
      if (now > high) high = now;
    }
    expect(low, inInclusiveRange(needleRest - 0.018, needleRest - 0.008));
    expect(high, inInclusiveRange(needleRest + 0.008, needleRest + 0.018));
    // It sags for longer than it takes to bring back.
    expect(falling, greaterThan(rising));
  });

  testWidgets('it moves on the welcome and rests under setup', (tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    await pumpApp(tester, db);
    await tester.pump(const Duration(seconds: 3));
    expect(tester.hasRunningAnimations, isTrue);

    await tester.tap(find.text('Get started'));
    await settle(tester);
    await settle(tester);
    expect(find.byType(SetupScreen), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
    expect(tester.hasRunningAnimations, isFalse);

    await tester.binding.handlePopRoute();
    await settle(tester);
    await settle(tester);
    expect(find.byType(SetupScreen), findsNothing);
    await tester.pump(const Duration(seconds: 3));
    expect(tester.hasRunningAnimations, isTrue);
    await unmount(tester, db);
  });

  testWidgets('the welcome is gone before setup shows, and back again', (
    tester,
  ) async {
    final db = AppDatabase(NativeDatabase.memory());
    await pumpApp(tester, db);

    // The page may only come or go while the wash hides everything.
    Future<void> watch({required bool opening}) async {
      final setup = find.byType(SetupScreen);
      var shown = !opening;
      var swaps = 0;
      for (var ms = 0; ms < 600; ms += 8) {
        await tester.pump(const Duration(milliseconds: 8));
        final now = setup.evaluate().isNotEmpty; // Not while offstage.
        final washes = tester.widgetList<Wash>(find.byType(Wash)).toList();
        if (now) expect(washes.first.opacity, 1);
        if (now != shown) {
          swaps++;
          if (now) expect(washes.last.opacity, greaterThan(0.9));
        }
        shown = now;
      }
      expect(swaps, 1);
    }

    await tester.tap(find.text('Get started'));
    await tester.pump();
    await watch(opening: true);
    // Nothing is left over the form.
    expect(find.byType(Wash), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pump();
    await watch(opening: false);
    expect(find.text('Get started'), findsOneWidget);
    await unmount(tester, db);
  });

  testWidgets('it stays still when animations are off', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    final db = AppDatabase(NativeDatabase.memory());
    await pumpApp(tester, db);
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(WelcomeView), findsOneWidget);
    expect(tester.hasRunningAnimations, isFalse);
    await unmount(tester, db);
  });
}
