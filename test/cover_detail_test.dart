import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:mileward/data/database.dart';
import 'package:mileward/features/dashboard/due_items.dart';
import 'package:mileward/features/health/cover_logic.dart';
import 'package:mileward/features/reminders/reminder_plan.dart';
import 'package:mileward/widgets/form_group.dart';

import 'helpers.dart';

DateTime? _date(WidgetTester tester, String label) => tester
    .widget<DateField>(
      find.byWidgetPredicate((w) => w is DateField && w.label == label),
    )
    .value;

void main() {
  final now = DateTime(2026, 12, 4, 15);

  Insurance policy(String status, DateTime expiry) => Insurance(
    id: 1,
    vehicleId: 1,
    insuranceType: InsuranceType.comprehensive,
    provider: 'Insurer A',
    startDate: DateTime(expiry.year - 1, expiry.month, expiry.day),
    expiryDate: expiry,
    status: status,
    createdAt: now,
  );

  group('one rule for the current policy', () {
    final pending = policy(InsuranceStatus.claimPending, DateTime(2027, 2, 1));

    test('a claim-pending policy is still due on Home', () {
      final items = dueItems(
        visits: const [],
        odometerKm: 0,
        insurances: [pending],
        roadTaxes: const [],
        now: now,
      );
      expect(items.map((i) => i.kind), [DueKind.insurance]);
    });

    test('a claim-pending policy still gets its expiry reminders', () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final id = await db.insertVehicle(
        VehiclesCompanion.insert(
          make: 'Acme',
          model: 'Hatch',
          plate: 'ABC 1234',
        ),
      );
      final plan = planReminders(
        vehicles: await db.select(db.vehicles).get(),
        insurances: [pending.copyWith(vehicleId: id)],
        roadTaxes: const [],
        warranties: const [],
        batteries: const [],
        serviceVisits: const [],
        now: now,
      );
      expect(plan, isNotEmpty);
    });

    test('a cancelled policy is never current', () {
      expect(
        currentInsurance([policy(InsuranceStatus.cancelled, DateTime(2027))]),
        isNull,
      );
    });
  });

  test('cover still holds on its expiry day and ends the day after', () {
    expect(isPast(DateTime(2026, 12, 4), now), isFalse);
    expect(isPast(DateTime(2026, 12, 3), now), isTrue);
  });

  group('cover rules', () {
    test('days until counts calendar days', () {
      expect(daysUntil(DateTime(2026, 12, 4), now), 0);
      expect(daysUntil(DateTime(2026, 12, 5, 1), now), 1);
      expect(daysUntil(DateTime(2026, 11, 24), now), -10);
    });

    test('term progress is clamped between start and end', () {
      expect(
        termProgress(DateTime(2026, 6, 4), DateTime(2027, 6, 4), now),
        closeTo(0.5, 0.01),
      );
      expect(termProgress(DateTime(2027, 1, 1), DateTime(2028, 1, 1), now), 0);
      expect(termProgress(DateTime(2025, 1, 1), DateTime(2026, 1, 1), now), 1);
    });

    test('a renewal starts at the old expiry, or today once expired', () {
      expect(renewalTerm(DateTime(2027, 5, 31), now), (
        start: DateTime(2027, 5, 31),
        expiry: DateTime(2028, 5, 31),
      ));
      expect(renewalTerm(DateTime(2026, 11, 1), now), (
        start: DateTime(2026, 12, 4),
        expiry: DateTime(2027, 12, 4),
      ));
    });
  });

  testWidgets('the Insurance page shows the policy and Renew fills a form', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(420, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final db = AppDatabase(NativeDatabase.memory());
    final v = await addHatch(tester, db);
    final today = DateTime.now();
    final expiry = DateTime(today.year, today.month, today.day + 40);
    await tester.runAsync(() async {
      await db.insertInsurance(
        InsuranceCompanion.insert(
          vehicleId: v,
          insuranceType: InsuranceType.comprehensive,
          provider: const Value('Insurer A'),
          policyNumber: const Value('ETQ-001'),
          premium: const Value(1250),
          startDate: DateTime(expiry.year - 1, expiry.month, expiry.day),
          expiryDate: expiry,
        ),
      );
    });
    await pumpApp(tester, db);
    GoRouter.of(tester.element(find.byType(Scaffold).first))
        .push('/insurance?vehicle=$v');
    await settle(tester);

    expect(find.textContaining('40', findRichText: true), findsOneWidget);
    expect(find.textContaining('days', findRichText: true), findsWidgets);
    expect(find.text('ETQ-001'), findsOneWidget);
    expect(find.text('RM 1,250.00'), findsOneWidget);

    await tester.tap(find.text('Renew insurance'));
    await settle(tester);
    await settle(tester); // the form reads the current policy first
    expect(find.widgetWithText(AppBar, 'Renew insurance'), findsOneWidget);
    expect(
      tester
          .widget<TextField>(
            find.descendant(
              of: find.byKey(const Key('insurance-provider')),
              matching: find.byType(TextField),
            ),
          )
          .controller!
          .text,
      'Insurer A',
    );
    expect(_date(tester, 'Start date'), expiry);
    expect(
      _date(tester, 'Expiry date'),
      DateTime(expiry.year + 1, expiry.month, expiry.day),
    );

    await unmount(tester, db);
  });

  testWidgets('Renew on the Road tax page sets next year\'s expiry', (
    tester,
  ) async {
    final db = AppDatabase(NativeDatabase.memory());
    final v = await addHatch(tester, db);
    final expiry = DateTime(2031, 6, 1);
    await tester.runAsync(
      () => db.insertRoadTax(
        RoadTaxCompanion.insert(
          vehicleId: v,
          roadTaxType: RoadTaxType.commercialVehicle,
          expiryDate: expiry,
        ),
      ),
    );
    await pumpApp(tester, db);
    GoRouter.of(tester.element(find.byType(Scaffold).first))
        .push('/road-tax/new?vehicle=$v&renew=1');
    await settle(tester);
    await settle(tester); // the form reads the current road tax first

    expect(_date(tester, 'Expiry date'), DateTime(2032, 6, 1));
    expect(
      tester
          .widget<ChoiceChip>(
            find.widgetWithText(ChoiceChip, 'Commercial vehicle'),
          )
          .selected,
      isTrue,
    );

    await unmount(tester, db);
  });
}
