import 'dart:convert';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:mileward/data/database.dart';
import 'package:mileward/dev/demo_data.dart';

import 'helpers.dart';

const tabs = ['/dashboard', '/fuel', '/history', '/health'];
final pages = {
  for (final t in tabs) t.substring(1): t,
  'setup': '/setup',
  'car_new': '/vehicles/new',
  'car_edit': '/vehicles/1/edit',
  'fuel_new': '/fuel/new?vehicle=1',
  'fuel_edit': '/fuel/4/edit?vehicle=1',
  'svc_car': '/service/new?vehicle=1',
  'svc_edit': '/service/2/edit?vehicle=1',
  'svc_due': '/service/1/due?vehicle=1',
  'svc_moto': '/service/new?vehicle=3',
  'svc_van': '/service/new?vehicle=4',
  'svc_pickup': '/service/new?vehicle=5',
  'svc_ev': '/service/new?vehicle=6',
  'tyres': '/tyres?vehicle=1',
  'tyre_new': '/tyre/new?vehicle=1',
  'tyre_edit': '/tyre/1/edit?vehicle=1',
  'tyre_moto': '/tyre/new?vehicle=3',
  'batt_new': '/battery/new?vehicle=1',
  'batt_edit': '/battery/1/edit?vehicle=1',
  'warr_new': '/warranty/new?vehicle=1',
  'warr_edit': '/warranty/1/edit?vehicle=1',
  'ins': '/insurance?vehicle=1',
  'ins_new': '/insurance/new?vehicle=1',
  'ins_edit': '/insurance/1/edit?vehicle=1',
  'ins_renew': '/insurance/new?vehicle=1&renew=1&both=1',
  'tax': '/road-tax?vehicle=1',
  'tax_new': '/road-tax/new?vehicle=1',
  'tax_edit': '/road-tax/1/edit?vehicle=1',
  'more': '/more',
  'lights': '/warning-lights',
  'backup': '/backup-restore',
  'insights': '/insights',
  'about': '/about',
};

/// A note is only previewed in a list; its own page has all of it.
const previews = {'Front tyres replaced at service centre'};

/// Text that ends in "…", words broken in two, and values wider than their
/// field.
Set<String> unreadable(WidgetTester tester) {
  final found = <String>{};
  for (final e in find.byType(RichText).evaluate()) {
    final p = e.renderObject;
    if (p is! RenderParagraph || !p.hasSize) continue;
    final text = p.text.toPlainText();
    if (p.didExceedMaxLines && !previews.contains(text)) {
      found.add('cut off: $text');
    }
    for (final word in RegExp(r'[A-Za-z0-9,.]+').allMatches(text)) {
      final lines = {
        for (final box in p.getBoxesForSelection(
          TextSelection(baseOffset: word.start, extentOffset: word.end),
        ))
          box.top.round(),
      };
      if (lines.length > 1) found.add('broken: ${word[0]} in $text');
    }
  }
  for (final s in tester.stateList<EditableTextState>(
    find.byType(EditableText),
  )) {
    if (s.widget.maxLines == 1 && s.renderEditable.maxScrollExtent > 0) {
      found.add('too wide: ${s.widget.controller.text}');
    }
  }
  return found;
}

void main() {
  // The app's own fonts: the test font is far wider.
  setUpAll(() async {
    for (final f in jsonDecode(
      await rootBundle.loadString('FontManifest.json'),
    ) as List) {
      final l = FontLoader(f['family'] as String);
      for (final a in f['fonts'] as List) {
        l.addFont(rootBundle.load(a['asset'] as String));
      }
      await l.load();
    }
  });

  for (final scale in [1.0, 1.5, 2.0]) {
    pages.forEach((name, path) {
      testWidgets('$name is readable at ${scale}x text', (tester) async {
        tester.view.physicalSize = Size(412, 1500 * scale);
        tester.view.devicePixelRatio = 1;
        tester.platformDispatcher.textScaleFactorTestValue = scale;
        addTearDown(tester.view.reset);
        addTearDown(tester.platformDispatcher.clearAllTestValues);
        final db = AppDatabase(NativeDatabase.memory());
        await tester.runAsync(() async {
          await seedDemoData(db);
          for (final (kind, fuel) in [
            ('motorcycle', 'petrol'),
            ('van', 'petrol'),
            ('pickup', 'diesel'),
            ('car', 'electric'),
          ]) {
            await db
                .into(db.vehicles)
                .insert(
                  VehiclesCompanion.insert(
                    make: 'Acme',
                    model: kind,
                    plate: '$kind $fuel',
                    vehicleType: Value(kind),
                    fuelType: Value(fuel),
                    odometerKm: const Value(20000),
                  ),
                );
          }
        });
        await pumpApp(tester, db);
        await settle(tester);
        final router = GoRouter.of(tester.element(find.byType(Scaffold).first));
        if (path != '/dashboard') {
          tabs.contains(path) ? router.go(path) : router.push(path);
        }
        for (var i = 0; i < 4; i++) {
          await settle(tester);
        }
        expect(unreadable(tester), isEmpty);
        await unmount(tester, db);
      });
    });
  }
}
