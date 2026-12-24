import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:mileward/theme.dart';
import 'package:mileward/widgets/form_group.dart';

void main() {
  for (final (size, text) in const [
    (Size(411, 890), 1.0),
    (Size(360, 640), 1.0),
    (Size(360, 640), 1.5),
    (Size(800, 360), 1.0),
  ]) {
    testWidgets('picks a date on glass, $size at $text', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      tester.platformDispatcher.textScaleFactorTestValue = text;
      addTearDown(tester.platformDispatcher.clearAllTestValues);

      DateTime? date = DateTime(2026, 6, 10);
      const paint = Color(0xFFB3261E);
      await tester.pumpWidget(
        MaterialApp(
          theme: buildTheme(const Color(0xFF2F5F8F), Brightness.light),
          home: Theme(
            data: buildTheme(paint, Brightness.light),
            child: Scaffold(
              body: StatefulBuilder(
                builder: (context, setState) => DateField(
                  label: 'Insurance ends',
                  value: date,
                  firstDate: DateTime(2000),
                  lastDate: DateTime(2040),
                  onChanged: (d) => setState(() => date = d),
                ),
              ),
            ),
          ),
        ),
      );

      Future<void> press(Finder f) async {
        await tester.ensureVisible(f);
        await tester.pumpAndSettle();
        await tester.tap(f);
        await tester.pumpAndSettle();
      }

      await press(find.byType(DateField));
      expect(find.byType(BackdropFilter), findsOneWidget);
      // In the colours of the page it was opened from.
      expect(
        Theme.of(tester.element(find.byType(CalendarDatePicker)))
            .colorScheme
            .primary,
        buildTheme(paint, Brightness.light).colorScheme.primary,
      );

      await press(find.text('18'));
      await press(find.text('Cancel'));
      expect(date, DateTime(2026, 6, 10));

      await press(find.byType(DateField));
      await press(find.byTooltip('Next month'));
      await press(find.text('18'));
      await press(find.text('Done'));
      expect(date, DateTime(2026, 7, 18));
      expect(find.byType(CalendarDatePicker), findsNothing);
    });
  }

  testWidgets('an open calendar follows the phone into dark', (tester) async {
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    const seed = Color(0xFF2F5F8F);
    const paint = Color(0xFFB3261E);
    await tester.pumpWidget(
      MaterialApp(
        theme: buildTheme(seed, Brightness.light),
        darkTheme: buildTheme(seed, Brightness.dark),
        home: Builder(
          // Fades after the app does, as setup's colours do.
          builder: (context) => AnimatedTheme(
            data: buildTheme(paint, Theme.of(context).brightness),
            child: Scaffold(
              body: DateField(
                label: 'Date',
                value: DateTime(2026, 6, 10),
                firstDate: DateTime(2000),
                lastDate: DateTime(2040),
                onChanged: (_) {},
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byType(DateField));
    await tester.pumpAndSettle();
    await tester.tap(find.text('18'));
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    await tester.pumpAndSettle();

    final scheme = Theme.of(tester.element(find.byType(CalendarDatePicker)))
        .colorScheme;
    expect(
      scheme.primary,
      buildTheme(paint, Brightness.dark).colorScheme.primary,
    );
    // The day picked before the switch is still picked.
    expect(find.text('Thu 18 Jun 2026'), findsOneWidget);
  });
}
