import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mileward/features/reminders/reminder_plan.dart';
import 'package:mileward/features/reminders/reminder_scheduler.dart';

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('dexterous.com/flutter/local_notifications');

  PlannedReminder reminder(String title) => PlannedReminder(
    at: DateTime.now().add(const Duration(days: 30)),
    title: title,
    body: 'Acme Hatch (ABC 1234)',
  );

  // One test, because the question is asked once per run.
  test('an iPhone is asked once, and reminders wait for the answer', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    IOSFlutterLocalNotificationsPlugin.registerWith();

    final calls = <MethodCall>[];
    final answer = Completer<bool>();
    binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (call) {
      calls.add(call);
      return call.method == 'requestPermissions'
          ? answer.future
          : Future.value(call.method == 'initialize' ? true : null);
    });
    Iterable<MethodCall> named(String name) =>
        calls.where((c) => c.method == name);

    final sink = LocalNotificationSink();
    await sink.replaceAll([]);
    expect(named('requestPermissions'), isEmpty);
    final start = named('initialize').single.arguments as Map;
    expect(start['requestAlertPermission'], isFalse);

    final setup = askToNotify();
    final older = sink.replaceAll([reminder('Old'), reminder('Old too')]);
    final newer = sink.replaceAll([reminder('New')]);
    await pumpEventQueue();
    expect(named('requestPermissions'), hasLength(1));
    expect(named('zonedSchedule'), isEmpty);

    answer.complete(true);
    await Future.wait([setup, older, newer]);
    expect(named('requestPermissions'), hasLength(1));
    expect(named('zonedSchedule').map((c) => (c.arguments as Map)['title']), [
      'New',
    ]);
  });
}
