import 'package:drift/native.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter/services.dart' show FontLoader, rootBundle;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:mileward/data/database.dart';

import 'helpers.dart';

/// Hints, labels and errors in the form's fields that end in "…".
Set<String> cutOff(WidgetTester tester) => {
  for (final e
      in find
          .descendant(
            of: find.byType(TextFormField),
            matching: find.byType(RichText),
          )
          .evaluate())
    if (e.renderObject case final RenderParagraph p when p.didExceedMaxLines)
      p.text.toPlainText(),
};

void main() {
  // The test font is far wider than the app's.
  setUpAll(
    () => (FontLoader(
      'Inter',
    )..addFont(rootBundle.load('assets/fonts/Inter-Regular.ttf'))).load(),
  );

  for (final path in [
    '/vehicles/new',
    '/fuel/new?vehicle=1',
    '/service/new?vehicle=1',
    '/tyre/new?vehicle=1',
    '/battery/new?vehicle=1',
    '/warranty/new?vehicle=1',
    '/insurance/new?vehicle=1',
    '/road-tax/new?vehicle=1',
  ]) {
    testWidgets('large text cuts off nothing in the fields of $path', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(412, 4000);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 1.5;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final db = AppDatabase(NativeDatabase.memory());
      await addHatch(tester, db);
      await pumpApp(tester, db);
      await settle(tester);
      GoRouter.of(tester.element(find.byType(Scaffold).first)).push(path);
      await settle(tester);
      await settle(tester);
      expect(find.byType(TextFormField), findsWidgets);
      expect(cutOff(tester), isEmpty);

      // And what it says when nothing is filled in.
      tester.widget<FilledButton>(find.byType(FilledButton).last).onPressed!();
      await settle(tester);
      expect(cutOff(tester), isEmpty);
      await unmount(tester, db);
    });
  }
}
