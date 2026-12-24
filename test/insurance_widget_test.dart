import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:mileward/data/database.dart';

import 'package:mileward/features/health/cover_detail_screen.dart';

import 'helpers.dart';

/// Scrolls the Health tab's list until [finder] is built and centred.
Future<void> _scrollHealthTo(WidgetTester tester, Finder finder) async {
  await tester.scrollUntilVisible(
    finder,
    200,
    scrollable: find
        .descendant(
          of: find.byType(ListView),
          matching: find.byType(Scrollable),
        )
        .first,
  );
  await tester.runAsync(
    () => Scrollable.ensureVisible(tester.element(finder), alignment: 0.3),
  );
  await tester.pump(const Duration(milliseconds: 300));
}

Future<List<Insurance>> _insurances(
  WidgetTester tester,
  AppDatabase db,
) async => (await tester.runAsync(() => db.select(db.insurances).get()))!;

void main() {
  testWidgets('add and edit an insurance from the Health tab', (tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    final vehicleId = await addHatch(tester, db);
    await pumpApp(tester, db);

    // Open the Health tab.
    await tester.tap(find.byIcon(Icons.favorite_outline_rounded));
    await settle(tester);
    await _scrollHealthTo(tester, find.text('No insurance tracked yet'));
    expect(find.text('No insurance tracked yet'), findsOneWidget);

    // --- Add ---
    await openHealthAdd(tester, 'Insurance');
    expect(find.text('Add insurance'), findsWidgets);

    await tester.enterText(
      find.byKey(const Key('insurance-provider')),
      'Insurer A',
    );
    await tester.enterText(
      find.byKey(const Key('insurance-policy')),
      'ETQ-001',
    );
    await tester.enterText(
      find.byKey(const Key('insurance-vehicle-details')),
      'ABC 1234',
    );
    await tester.enterText(
      find.byKey(const Key('insurance-premium')),
      '1250.50',
    );
    await tapVisible(
      tester,
      find.widgetWithText(FilledButton, 'Add insurance'),
    );
    await settle(tester);

    var rows = await _insurances(tester, db);
    expect(rows, hasLength(1));
    expect(rows.single.vehicleId, vehicleId);
    expect(rows.single.insuranceType, InsuranceType.comprehensive);
    expect(rows.single.provider, 'Insurer A');
    expect(rows.single.policyNumber, 'ETQ-001');
    expect(rows.single.vehicleDetails, 'ABC 1234');
    expect(rows.single.status, InsuranceStatus.active);
    expect(rows.single.notes, isNull);
    expect(rows.single.premium, 1250.5);

    // Back on Health, the new policy is listed.
    final tile = find.text('Comprehensive · Insurer A');
    await _scrollHealthTo(tester, tile);
    expect(tile, findsOneWidget);
    expect(find.text('No insurance tracked yet'), findsNothing);

    // --- Edit ---
    await tester.tap(tile);
    await settle(tester);
    // The card opens the detail page; Edit opens the form.
    await tester.tap(find.widgetWithText(TextButton, 'Edit'));
    await settle(tester);
    expect(find.text('Edit insurance'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('insurance-provider')),
      'Insurer B',
    );
    // Road tax is not an insurance type in the form any more.
    expect(find.widgetWithText(ChoiceChip, 'Road tax'), findsNothing);
    await tapVisible(tester, find.widgetWithText(ChoiceChip, 'Third party'));
    await tapVisible(tester, find.text('Claim pending'));
    await tapVisible(tester, find.widgetWithText(FilledButton, 'Save changes'));
    await settle(tester);

    rows = await _insurances(tester, db);
    expect(rows, hasLength(1));
    expect(rows.single.provider, 'Insurer B');
    expect(rows.single.policyNumber, 'ETQ-001');
    expect(rows.single.insuranceType, InsuranceType.thirdParty);
    expect(rows.single.status, InsuranceStatus.claimPending);
    expect(rows.single.premium, 1250.5, reason: 'edit keeps the premium');

    // Saving returns to the Insurance page; Back returns to Health.
    expect(find.byType(InsuranceScreen), findsOneWidget);
    await tester.pageBack();
    await settle(tester);
    final edited = find.text('Third party · Insurer B');
    await _scrollHealthTo(tester, edited);
    expect(edited, findsOneWidget);
    expect(find.textContaining('Insurer A'), findsNothing);

    await unmount(tester, db);
  });
}
