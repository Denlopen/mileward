import 'dart:async';
import 'dart:io' show Platform;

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
    final serviceDue = <int, DateTime?>{
      for (final v in vehicles) v.id: (await db.computeNextServiceDue(v.id)).$1,
    };
    return planReminders(
      vehicles: vehicles,
      insurances: await db.select(db.insurances).get(),
      roadTaxes: await db.select(db.roadTaxes).get(),
      serviceDue: serviceDue,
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

bool _asked = false;

/// Asks Android to allow notifications, once per run however many places
/// call it, so setup and the scheduler never ask twice.
Future<void> askToNotify() async {
  if (_asked || !Platform.isAndroid) return;
  _asked = true;
  await FlutterLocalNotificationsPlugin()
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >()
      ?.requestNotificationsPermission();
}

final askToNotifyProvider = Provider<Future<void> Function()>(
  (ref) => askToNotify,
);

/// Schedules reminders as Android notifications, entirely on the device.
class LocalNotificationSink implements ReminderSink {
  LocalNotificationSink([FlutterLocalNotificationsPlugin? plugin])
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;
  bool _initialized = false;

  /// Android allows a few hundred pending alarms per app; stay well below.
  static const maxScheduled = 64;

  static const _details = NotificationDetails(
    android: AndroidNotificationDetails(
      'reminders',
      'Reminders',
      channelDescription: 'Insurance, road tax and service reminders',
    ),
  );

  @override
  Future<void> replaceAll(List<PlannedReminder> reminders) async {
    if (!_initialized) {
      await _plugin.initialize(
        settings: const InitializationSettings(
          // Android keeps only its outline, so not the launcher icon.
          android: AndroidInitializationSettings('@drawable/ic_stat_gauge'),
        ),
      );
      _initialized = true;
    }
    // Ask only once there is something to remind about.
    if (reminders.isNotEmpty) await askToNotify();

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
