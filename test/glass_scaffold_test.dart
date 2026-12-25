import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mileward/theme.dart';
import 'package:mileward/widgets/bento.dart';
import 'package:mileward/widgets/glass_sheet.dart';
import 'package:mileward/widgets/grouped.dart';
import 'package:mileward/widgets/quiet_tab_bar.dart';

void main() {
  testWidgets('the + and the tabs are the same glass as the cards', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildTheme(const Color(0xFF3F6B96), Brightness.light),
        home: Scaffold(
          bottomNavigationBar: QuietTabBar(
            tabs: const [
              QuietTab(
                label: 'Home',
                icon: Icons.home_outlined,
                selectedIcon: Icons.home_rounded,
              ),
            ],
            selectedIndex: 0,
            onSelected: (_) {},
            onLog: (_) {},
          ),
        ),
      ),
    );
    final faces = tester.widgetList<Material>(
      find.descendant(
        of: find.byType(QuietTabBar),
        matching: find.byType(Material),
      ),
    );
    final glass = MilewardColors.of(tester.element(find.byType(QuietTabBar)))
        .glass;
    expect(faces.map((m) => m.color), [glass, glass]);
    // The page passes behind both, so both blur it.
    expect(
      find.descendant(
        of: find.byType(QuietTabBar),
        matching: find.byType(BackdropFilter),
      ),
      findsNWidgets(2),
    );
  });

  testWidgets('a drawer is one sheet of the cards\' glass', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildTheme(const Color(0xFF3F6B96), Brightness.dark),
        home: GlassScaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => showGlassSheet<void>(
                context,
                builder: (_) => GlassSheet(
                  child: GroupedList(
                    children: [GroupedTile(title: 'Fill-up', onTap: () {})],
                  ),
                ),
              ),
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    final sheet = find.byType(GlassSheet);
    expect(
      find.descendant(of: sheet, matching: find.byType(BackdropFilter)),
      findsOneWidget,
    );
    // One face: the group on it draws no card, and nothing is solid.
    final faces = tester
        .widgetList<Material>(
          find.descendant(
            of: find.byType(BottomSheet),
            matching: find.byType(Material),
          ),
        )
        .map((m) => m.color)
        .toSet();
    expect(faces, {
      Colors.transparent,
      MilewardColors.of(tester.element(sheet)).glass,
    });
  });

  testWidgets('nothing solid is painted behind a choice button', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildTheme(const Color(0xFF3F6B96), Brightness.dark),
        home: const GlassScaffold(
          title: 'Page',
          body: ChoiceChip(label: Text('2026'), selected: false),
        ),
      ),
    );
    final material = find.descendant(
      of: find.byType(ChoiceChip),
      matching: find.byType(Material),
    );
    final context = tester.element(material.first);
    expect(tester.widget<Material>(material.first).color, isNull);
    expect(Theme.of(context).canvasColor.a, 0);
    expect(Theme.of(context).chipTheme.backgroundColor!.a, lessThan(1));
  });

  for (final (brightness, icons) in [
    (Brightness.light, Brightness.dark),
    (Brightness.dark, Brightness.light),
  ]) {
    testWidgets('status bar icons show on the ${brightness.name} ground', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: buildTheme(const Color(0xFF3F6B96), brightness),
          home: const GlassScaffold(title: 'Page', body: SizedBox()),
        ),
      );
      await tester.pump();
      expect(SystemChrome.latestStyle?.statusBarIconBrightness, icons);
      // Opened with no tabs under it, a page still has its wash.
      expect(find.byType(TintGlow), findsOneWidget);
    });
  }
}
