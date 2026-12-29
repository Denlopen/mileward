import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mileward/theme.dart';
import 'package:mileward/widgets/bento.dart';
import 'package:mileward/widgets/form_group.dart';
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
      final bars = SystemChrome.latestStyle;
      expect(bars?.statusBarIconBrightness, icons);
      // With three-button navigation, the page runs on behind the buttons.
      expect(bars?.systemNavigationBarIconBrightness, icons);
      expect(bars?.systemNavigationBarContrastEnforced, isFalse);
      // Opened with no tabs under it, a page still has its wash.
      expect(find.byType(TintGlow), findsOneWidget);
    });
  }

  testWidgets('a page fades out above the three buttons, not the handle', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.padding = const FakeViewPadding(bottom: 48);
    tester.view.viewPadding = const FakeViewPadding(bottom: 48);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: buildTheme(const Color(0xFF3F6B96), Brightness.light),
        home: const GlassScaffold(title: 'Page', body: SizedBox()),
      ),
    );
    expect(find.byType(ShaderMask), findsOneWidget);

    tester.view.systemGestureInsets = const FakeViewPadding(
      left: 30,
      right: 30,
    );
    // Side edges alone don't tell: some phones report them with buttons too.
    await tester.pump();
    expect(find.byType(ShaderMask), findsOneWidget);

    tester.view.padding = const FakeViewPadding(bottom: 24);
    tester.view.viewPadding = const FakeViewPadding(bottom: 24);
    await tester.pump();
    expect(find.byType(ShaderMask), findsNothing);
  });

  testWidgets('a form scrolls its save button clear of the three buttons', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(400, 800);
    tester.view.padding = const FakeViewPadding(bottom: 48);
    tester.view.viewPadding = const FakeViewPadding(bottom: 48);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: buildTheme(const Color(0xFF3F6B96), Brightness.light),
        home: GlassScaffold(
          title: 'Page',
          body: FormBody(
            formKey: GlobalKey<FormState>(),
            children: [
              const SizedBox(height: 1200),
              SaveButton(label: 'Save', saving: false, onPressed: () {}),
            ],
          ),
        ),
      ),
    );
    await tester.drag(
      find.byType(SingleChildScrollView),
      const Offset(0, -2000),
    );
    await tester.pumpAndSettle();
    expect(
      tester.getBottomLeft(find.byType(SaveButton)).dy,
      lessThanOrEqualTo(800 - 48 - 16),
    );
  });

  testWidgets('no part of a page lies under the three buttons, unscrolled', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(400, 800);
    tester.view.padding = const FakeViewPadding(bottom: 48);
    tester.view.viewPadding = const FakeViewPadding(bottom: 48);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: buildTheme(const Color(0xFF3F6B96), Brightness.light),
        home: GlassScaffold(
          title: 'Page',
          body: FormBody(
            formKey: GlobalKey<FormState>(),
            children: const [SizedBox(height: 1200)],
          ),
        ),
      ),
    );
    expect(
      tester.getBottomLeft(find.byType(SingleChildScrollView)).dy,
      800 - 48,
    );
  });
}
