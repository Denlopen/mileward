import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mileward/theme.dart';
import 'package:mileward/widgets/glass_sheet.dart';

void main() {
  final sheet = find.byType(GlassSheet);
  final row = find.text('Row');

  Future<void> pumpHome(WidgetTester t) async {
    await t.pumpWidget(
      MaterialApp(
        theme: buildTheme(const Color(0xFF3F6B96), Brightness.dark),
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => showGlassSheet<void>(
              context,
              builder: (_) => const GlassSheet(
                child: SizedBox(height: 300, child: Text('Row')),
              ),
            ),
            child: const Text('Open'),
          ),
        ),
      ),
    );
    await t.tap(find.text('Open'));
    await t.pump();
  }

  /// Where the row is on every frame until nothing moves.
  Future<List<double>> track(WidgetTester t) async {
    final ys = <double>[];
    for (var i = 0; i < 90 && row.evaluate().isNotEmpty; i++) {
      ys.add(t.getTopLeft(row).dy);
      await t.pump(const Duration(milliseconds: 16));
    }
    return ys;
  }

  testWidgets('it opens on a spring that gives a little and settles', (
    t,
  ) async {
    await pumpHome(t);
    final ys = await track(t);
    final rest = ys.last;
    final top = ys.reduce((a, b) => a < b ? a : b);
    expect(rest - top, inInclusiveRange(2, 12));
    // Once past its place it comes back slowly, with no jump at the end.
    for (var i = ys.indexOf(top) + 1; i < ys.length; i++) {
      expect((ys[i] - ys[i - 1]).abs(), lessThan(1.5));
    }
  });

  testWidgets('a short drag follows the finger and springs back', (t) async {
    await pumpHome(t);
    await t.pumpAndSettle();
    final rest = t.getTopLeft(row).dy;
    final g = await t.startGesture(t.getCenter(sheet));
    await g.moveBy(const Offset(0, 30));
    await g.moveBy(const Offset(0, 40));
    await t.pump();
    expect(t.getTopLeft(row).dy, greaterThan(rest + 35));
    await g.up();
    await t.pump();
    final ys = await track(t);
    expect(ys[3], greaterThan(rest + 5), reason: 'it must not snap back');
    expect(ys.last, closeTo(rest, 0.1));
  });

  testWidgets('dragged up it barely gives', (t) async {
    await pumpHome(t);
    await t.pumpAndSettle();
    final rest = t.getTopLeft(row).dy;
    final g = await t.startGesture(t.getCenter(sheet));
    for (var i = 0; i < 10; i++) {
      await g.moveBy(const Offset(0, -20));
    }
    await t.pump();
    expect(rest - t.getTopLeft(row).dy, inInclusiveRange(5, 50));
    await g.up();
    await t.pumpAndSettle();
    expect(t.getTopLeft(row).dy, closeTo(rest, 0.1));
  });

  testWidgets('a flick down closes it without slowing first', (t) async {
    await pumpHome(t);
    await t.pumpAndSettle();
    await t.fling(sheet, const Offset(0, 80), 1200);
    await t.pump();
    final ys = await track(t);
    for (var i = 1; i < ys.length; i++) {
      expect(ys[i], greaterThanOrEqualTo(ys[i - 1]));
    }
    await t.pumpAndSettle();
    expect(sheet, findsNothing);
  });
}
