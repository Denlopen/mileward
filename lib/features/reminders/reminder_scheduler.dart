import 'dart:async';

import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../data/database.dart';
import 'reminder_plan.dart';

/// Where planned reminders end up. The real one is the system notification
/// scheduler; tests use a fake.
abstract class ReminderSink {
  /// Replaces every scheduled reminder with [reminders].
  Future<void> replaceAll(List<PlannedReminder> reminders);
}

/// Keeps scheduled notifications in step with the logbook: plans on start
/// and again shortly after any change to the database.
class ReminderScheduler {
  ReminderScheduler(
    this.db,
    this.sink, {
    this.debounce = const Duration(seconds: 2),
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final AppDatabase db;
  final ReminderSink sink;
  final Duration debounce;
  final DateTime Function() _clock;

  StreamSubscription<Object?>? _sub;
  Timer? _timer;

  Future<List<PlannedReminder>> plan() async {
    final vehicles = await db.select(db.vehicles).get();
    return planReminders(
      vehicles: vehicles,
      insurances: await db.select(db.insurances).get(),
      roadTaxes: await db.select(db.roadTaxes).get(),
      warranties: await db.select(db.warranties).get(),
      batteries: await db.select(db.batteries).get(),
      serviceVisits: await db.select(db.serviceVisits).get(),
      now: _clock(),
    );
  }

  Future<void> reschedule() async => sink.replaceAll(await plan());

  /// Reschedules now and after every database change (debounced).
  Future<void> start() async {
    _sub ??= db.tableUpdates().listen((_) {
      _timer?.cancel();
      _timer = Timer(debounce, reschedule);
    });
    await reschedule();
  }

  Future<void> stop() async {
    _timer?.cancel();
    await _sub?.cancel();
    _sub = null;
  }
}

Future<void>? _asking;

/// Asks the phone to allow notifications, once per run however many places
/// call it, so setup and the scheduler never ask twice. Everyone who calls
/// waits for the same answer: an iPhone drops reminders scheduled before it.
Future<void> askToNotify() => _asking ??= _ask().onError((Object e, st) {
  _asking = null; // Nothing was answered, so a later call may ask again.
  Error.throwWithStackTrace(e, st);
});

Future<void> _ask() async {
  final plugin = FlutterLocalNotificationsPlugin();
  if (defaultTargetPlatform == TargetPlatform.iOS) {
    await plugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >()
        ?.requestPermissions(alert: true, sound: true);
  } else {
    await plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.requestNotificationsPermission();
  }
}

final askToNotifyProvider = Provider<Future<void> Function()>(
  (ref) => askToNotify,
);

/// Schedules reminders as system notifications, entirely on the device.
class LocalNotificationSink implements ReminderSink {
  LocalNotificationSink([FlutterLocalNotificationsPlugin? plugin])
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;
  bool _initialized = false;
  int _latest = 0;

  /// The most an iPhone keeps per app. Android allows a few hundred.
  static const maxScheduled = 64;

  static const _details = NotificationDetails(
    android: AndroidNotificationDetails(
      'reminders',
      'Reminders',
      channelDescription: 'Insurance, road tax, warranty and service reminders',
    ),
  );

  @override
  Future<void> replaceAll(List<PlannedReminder> reminders) async {
    final call = ++_latest;
    if (!_initialized) {
      await _plugin.initialize(
        settings: const InitializationSettings(
          // Android keeps only its outline, so not the launcher icon.
          android: AndroidInitializationSettings('@drawable/ic_stat_gauge'),
          // Not at launch: askToNotify asks when there is a reason to.
          iOS: IOSInitializationSettings(
            requestAlertPermission: false,
            requestSoundPermission: false,
            requestBadgePermission: false,
          ),
        ),
      );
      _initialized = true;
    }
    // Ask only once there is something to remind about.
    if (reminders.isNotEmpty) await askToNotify();
    // A newer plan came in while the question was on screen.
    if (call != _latest) return;

    await _plugin.cancelAll();
    var id = 0;
    for (final r in reminders.take(maxScheduled)) {
      await _plugin.zonedSchedule(
        id: id++,
        // An absolute instant: the phone's own clock rules (including
        // daylight saving) already fixed the local 9:00.
        scheduledDate: tz.TZDateTime.from(r.at.toUtc(), tz.UTC),
        notificationDetails: _details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        title: r.title,
        body: r.body,
      );
    }
  }
}
