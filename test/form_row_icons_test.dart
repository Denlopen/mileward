import 'dart:ui' show SemanticsAction;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mileward/theme.dart';
import 'package:mileward/widgets/form_group.dart';

void main() {
  testWidgets('icons at the end of form rows are centred under each other', (
    tester,
  ) async {
    DateTime? ends = DateTime(2026, 6, 10);
    Widget row(String label, DateTime? value, {VoidCallback? onCleared}) =>
        DateField(
          label: label,
          value: value,
          firstDate: DateTime(2000),
          lastDate: DateTime(2040),
          onChanged: (_) {},
          onCleared: onCleared,
        );
    await tester.pumpWidget(
      MaterialApp(
        theme: buildTheme(const Color(0xFF2F5F8F), Brightness.light),
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) => FormGroup(
              children: [
                row('Starts', DateTime(2026, 1, 1)),
                row('Ends', ends, onCleared: () => setState(() => ends = null)),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    RowButton(
                      icon: Icons.photo_camera_outlined,
                      tooltip: 'Scan',
                      onPressed: () {},
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );

    final calendar = find.byIcon(Icons.calendar_today_outlined);
    final clear = find.byIcon(Icons.cancel_rounded);
    final x = tester.getCenter(calendar).dx;
    expect(tester.getCenter(clear).dx, closeTo(x, 0.1));
    expect(
      tester.getCenter(find.byIcon(Icons.photo_camera_outlined)).dx,
      closeTo(x, 0.1),
    );

    // Clearing the date doesn't change the row's height.
    final rows = find.byType(DateField);
    final height = tester.getSize(rows.last).height;
    expect(height, tester.getSize(rows.first).height);
    // A tap just off the circle clears it too.
    await tester.tapAt(tester.getCenter(clear) - const Offset(24, 0));
    await tester.pumpAndSettle();
    expect(ends, isNull);
    expect(calendar, findsNWidgets(2));
    expect(tester.getCenter(calendar.last).dx, closeTo(x, 0.1));
    expect(tester.getSize(rows.last).height, height);
  });

  testWidgets('a screen reader can open a date and clear it', (tester) async {
    final semantics = tester.ensureSemantics();
    DateTime? ends = DateTime(2026, 6, 10);
    await tester.pumpWidget(
      MaterialApp(
        theme: buildTheme(const Color(0xFF2F5F8F), Brightness.light),
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) => DateField(
              label: 'Ends',
              value: ends,
              firstDate: DateTime(2000),
              lastDate: DateTime(2040),
              onChanged: (_) {},
              onCleared: () => setState(() => ends = null),
            ),
          ),
        ),
      ),
    );

    final date = find.semantics.byLabel('Ends, Wed 10 Jun 2026');
    expect(date, findsOne);
    expect(
      date.evaluate().single.getSemanticsData().hasAction(SemanticsAction.tap),
      isTrue,
    );
    tester.semantics.tap(
      find.semantics.byPredicate(
        (node) => node.getSemanticsData().tooltip == 'Clear Ends',
      ),
    );
    await tester.pumpAndSettle();
    expect(ends, isNull);
    expect(find.semantics.byLabel('Ends, Not set'), findsOne);
    semantics.dispose();
  });
}
