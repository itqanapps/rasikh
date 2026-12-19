import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart' show AppLifecycleListener;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

import 'diagnostics/log_error.dart';
import 'notifications.dart';
import 'reminder_schedule.dart';

/// Ids of the test notifications (reminder ids are dates, e.g. 20261219).
const testNotificationId = 1;
const laterTestNotificationId = 2;

const _channelId = 'daily_reminder';

/// Longest wait for a plugin call that should answer at once.
const _callTimeout = Duration(seconds: 10);

/// Reminders through `flutter_local_notifications` (Android).
///
/// Uses inexact alarms, so no exact-alarm permission is needed; a reminder
/// may arrive a little late. The plugin reschedules after a reboot or an
/// app update, and the app reschedules on every start and resume.
///
/// Every call is bounded by a timeout and never throws; failures are
/// logged with [logError].
class LocalNotificationsReminders implements ReminderService {
  LocalNotificationsReminders({FlutterLocalNotificationsPlugin? plugin})
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;
  static const _device = MethodChannel('rasikh/device');

  Future<bool>? _ready;
  ReminderSchedule? _next;
  Future<bool>? _applying;

  AndroidFlutterLocalNotificationsPlugin? get _android => _plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();

  /// Initializes the plugin once; a failed attempt is retried next time.
  Future<bool> _init() {
    final ready = _ready ??= guarded(
      'notifications.init',
      _plugin
          .initialize(
            settings: const InitializationSettings(
              android: AndroidInitializationSettings('ic_notification'),
            ),
          )
          .then((ok) => ok ?? false),
      timeout: _callTimeout,
      fallback: false,
    );
    return ready.then((ok) {
      if (!ok) _ready = null;
      return ok;
    });
  }

  @override
  Future<bool> requestPermission() async {
    if (!await _init()) return false;
    final android = _android;
    if (android == null) return false;
    if (await allowed()) return true;
    return awaitPermissionAnswer(
      android.requestNotificationsPermission().then((v) => v ?? false),
      check: allowed,
    );
  }

  @override
  Future<bool> allowed() async {
    if (!await _init()) return false;
    return guarded(
      'notifications.allowed',
      _android?.areNotificationsEnabled().then((v) => v ?? false) ??
          Future.value(false),
      timeout: _callTimeout,
      fallback: false,
    );
  }

  /// Applies [schedule]. Calls that arrive while one is being applied are
  /// coalesced: only the latest schedule is applied next.
  @override
  Future<bool> apply(ReminderSchedule schedule) {
    _next = schedule;
    return _applying ??= _drain().whenComplete(() => _applying = null);
  }

  Future<bool> _drain() async {
    var ok = await _init();
    while (ok && _next != null) {
      final next = _next!;
      _next = null;
      ok = await guarded(
        'notifications.schedule',
        _replace(next).then((_) => true),
        timeout: const Duration(seconds: 30),
        fallback: false,
      );
    }
    _next = null;
    return ok;
  }

  Future<void> _replace(ReminderSchedule schedule) async {
    await _createChannel(schedule.channelName, schedule.channelDescription);
    // Only the daily reminders are replaced; a pending test notification
    // stays.
    for (final pending in await _plugin.pendingNotificationRequests()) {
      if (pending.id != laterTestNotificationId) {
        await _plugin.cancel(id: pending.id);
      }
    }
    if (schedule.todayClear) {
      await _plugin.cancel(id: reminderId(schedule.today));
    }
    final details = _details(schedule.channelName, schedule.channelDescription);
    final now = DateTime.now();
    for (final r in schedule.reminders) {
      if (!r.at.isAfter(now)) continue;
      await _schedule(r.id, r.title, r.body, r.at, details);
    }
  }

  @override
  Future<bool> sendTest(
    TestNotification test, {
    Duration delay = const Duration(minutes: 1),
  }) async {
    if (!await _init()) return false;
    final details = _details(test.channelName, test.channelDescription);
    return guarded(
      'notifications.test',
      () async {
        await _createChannel(test.channelName, test.channelDescription);
        await _plugin.show(
          id: testNotificationId,
          title: test.title,
          body: test.body,
          notificationDetails: details,
        );
        await _plugin.cancel(id: laterTestNotificationId);
        await _schedule(
          laterTestNotificationId,
          test.title,
          test.laterBody,
          DateTime.now().add(delay),
          details,
        );
        return true;
      }(),
      timeout: _callTimeout,
      fallback: false,
    );
  }

  @override
  Future<Set<int>?> armed(List<int> ids) async {
    final armed = await guarded(
      'notifications.armed',
      _device.invokeListMethod<int>('armedReminders', {'ids': ids}),
      timeout: _callTimeout,
      fallback: null,
    );
    return armed?.toSet();
  }

  @override
  Future<ReminderDelivery> delivery() async {
    final allowed = await this.allowed();
    final power = await guarded(
      'notifications.power',
      _device.invokeMapMethod<String, bool>('power'),
      timeout: _callTimeout,
      fallback: null,
    );
    return ReminderDelivery(
      allowed: allowed,
      backgroundRestricted: power?['backgroundRestricted'] ?? false,
      batteryOptimized: power?['batteryOptimized'] ?? false,
    );
  }

  @override
  Future<void> openNotificationSettings() async {
    if (!await _init()) return;
    final opened = await guarded(
      'notifications.openSettings',
      _android?.openAppNotificationSettings().then((v) => v ?? false) ??
          Future.value(false),
      timeout: _callTimeout,
      fallback: false,
    );
    if (!opened) await openAppSettings();
  }

  @override
  Future<void> openAppSettings() async {
    await guarded<bool?>(
      'device.openAppSettings',
      _device.invokeMethod<bool>('openAppSettings'),
      timeout: _callTimeout,
      fallback: false,
    );
  }

  Future<void> _createChannel(String name, String description) async =>
      _android?.createNotificationChannel(
        AndroidNotificationChannel(_channelId, name, description: description),
      );

  NotificationDetails _details(String channelName, String description) =>
      NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          channelName,
          channelDescription: description,
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
          category: AndroidNotificationCategory.reminder,
        ),
      );

  Future<void> _schedule(
    int id,
    String title,
    String body,
    DateTime at,
    NotificationDetails details,
  ) => _plugin.zonedSchedule(
    id: id,
    title: title,
    body: body,
    // The local wall-clock time as an absolute instant; schedules are
    // rebuilt on every app start and resume, so time zone changes are
    // picked up.
    scheduledDate: tz.TZDateTime.from(at, tz.UTC),
    notificationDetails: details,
    androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
  );
}

/// The answer to a permission [request].
///
/// Some systems never report the answer back to the app, which would leave
/// the request waiting forever. So once the app is back in the foreground
/// after the system dialog, and the answer has not arrived within [grace],
/// [check] reads the current state instead. Failures are logged and count
/// as "not allowed" unless [check] says otherwise.
Future<bool> awaitPermissionAnswer(
  Future<bool> request, {
  required Future<bool> Function() check,
  Duration grace = const Duration(seconds: 2),
  Duration timeout = const Duration(minutes: 2),
}) async {
  final answer = Completer<bool>();
  void complete(bool value) {
    if (!answer.isCompleted) answer.complete(value);
  }

  Future<void> fallBack() async => complete(await check());

  Timer? graceTimer;
  final listener = AppLifecycleListener(
    onResume: () {
      graceTimer?.cancel();
      graceTimer = Timer(grace, () {
        if (answer.isCompleted) return;
        logError(
          'notifications.permission',
          CallTimeout('requestNotificationsPermission after resume', grace),
          StackTrace.current,
        );
        fallBack();
      });
    },
  );
  request.then(
    complete,
    onError: (Object e, StackTrace s) {
      logError('notifications.permission', e, s);
      fallBack();
    },
  );
  try {
    return await answer.future.timeout(
      timeout,
      onTimeout: () {
        logError(
          'notifications.permission',
          CallTimeout('requestNotificationsPermission', timeout),
          StackTrace.current,
        );
        return check();
      },
    );
  } finally {
    graceTimer?.cancel();
    listener.dispose();
  }
}
