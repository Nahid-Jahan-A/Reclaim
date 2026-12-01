import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

import '../tasks/repository.dart';
import 'reminders.dart';

typedef ReminderStatus = ({bool enabled, bool exact, int scheduled});

class LocalReminders {
  LocalReminders(this.onTap);
  final void Function(ReminderTap) onTap;
  final plugin = FlutterLocalNotificationsPlugin();
  Future<void>? _initializing;
  Future<void> _lastSync = Future.value();
  static bool get supported => Platform.isAndroid || Platform.isIOS;
  AndroidFlutterLocalNotificationsPlugin? get android => plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();
  IOSFlutterLocalNotificationsPlugin? get ios => plugin
      .resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin
      >();

  Future<void> initialize() =>
      _initializing ??= _initialize().onError((Object error, StackTrace stack) {
        _initializing = null;
        Error.throwWithStackTrace(error, stack);
      });
  Future<void> _initialize() async {
    await plugin.initialize(
      settings: InitializationSettings(
        android: const AndroidInitializationSettings('ic_reminder'),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestSoundPermission: false,
          requestBadgePermission: false,
          notificationCategories: [
            DarwinNotificationCategory(
              'task_actions',
              actions: [
                for (final action in ReminderAction.values)
                  DarwinNotificationAction.plain(
                    action.name,
                    action.label,
                    options: {DarwinNotificationActionOption.foreground},
                  ),
              ],
            ),
          ],
        ),
      ),
      onDidReceiveNotificationResponse: _response,
    );
    final launch = await plugin.getNotificationAppLaunchDetails();
    if (launch?.didNotificationLaunchApp == true &&
        launch?.notificationResponse != null) {
      _response(launch!.notificationResponse!);
    }
  }

  void _response(NotificationResponse response) {
    final tap = parseReminderTap(
      response.payload,
      response.id,
      response.actionId,
    );
    if (tap != null) onTap(tap);
  }

  Future<bool> enabled() async => Platform.isAndroid
      ? await android!.areNotificationsEnabled() == true
      : (await ios!.checkPermissions())?.isEnabled == true;
  Future<bool> request() async {
    await initialize();
    if (await enabled()) return true;
    return Platform.isAndroid
        ? await android!.requestNotificationsPermission() == true
        : await ios!.requestPermissions(alert: true, sound: true) == true;
  }

  Future<void> openSettings() async {
    if (Platform.isAndroid) {
      await android!.openAppNotificationSettings();
    } else {
      await ios!.openAppNotificationSettings();
    }
  }

  Future<ReminderStatus> synchronize(TaskRepository repo) {
    final result = _lastSync.then((_) async {
      await initialize();
      final allowed = await enabled();
      final exact =
          Platform.isIOS ||
          await android!.canScheduleExactNotifications() == true;
      final count = await reconcileNotifications(
        plugin,
        await repo.reminders(),
        now: repo.clock.nowUtc,
        enabled: allowed,
        exact: exact,
        limit: Platform.isIOS ? 60 : 120,
      );
      return (enabled: allowed, exact: exact, scheduled: count);
    });
    _lastSync = result.then<void>((_) {}, onError: (Object _, StackTrace _) {});
    return result;
  }
}

NotificationDetails reminderDetails(bool quiet, {bool actionable = false}) =>
    NotificationDetails(
      android: AndroidNotificationDetails(
        quiet ? 'tasks_quiet' : 'tasks',
        quiet ? 'Quiet task reminders' : 'Task reminders',
        importance: quiet ? Importance.low : Importance.high,
        priority: quiet ? Priority.low : Priority.high,
        enableVibration: !quiet,
        playSound: !quiet,
        silent: quiet,
        actions: actionable
            ? [
                for (final action in ReminderAction.values)
                  AndroidNotificationAction(
                    action.name,
                    action.label,
                    showsUserInterface: true,
                  ),
              ]
            : null,
      ),
      iOS: DarwinNotificationDetails(
        categoryIdentifier: actionable ? 'task_actions' : null,
        presentSound: !quiet,
        interruptionLevel: quiet
            ? InterruptionLevel.passive
            : InterruptionLevel.active,
      ),
    );

Future<int> reconcileNotifications(
  FlutterLocalNotificationsPlugin plugin,
  List<TaskReminder> jobs, {
  required DateTime now,
  required bool enabled,
  required bool exact,
  required int limit,
}) async {
  final pending = {
    for (final p in await plugin.pendingNotificationRequests()) p.id: p,
  };
  final eligible = {
    if (enabled)
      for (final job in jobs) job.id: job,
  };
  final desired = {
    for (final job
        in eligible.values.where((j) => j.at.isAfter(now)).take(limit))
      job.id: job,
  };
  for (final p in pending.values) {
    final prior = parseReminderTap(p.payload, p.id, null);
    if (prior == null || desired.containsKey(p.id)) {
      continue;
    }
    final job = eligible[p.id];
    // Android may still be delivering an inexact alarm shortly after its target.
    if (job != null &&
        !job.at.isAfter(now) &&
        now.difference(job.at) < const Duration(hours: 1) &&
        p.title == job.title &&
        prior.occurrenceId == job.occurrenceId &&
        prior.at == job.at.millisecondsSinceEpoch) {
      continue;
    }
    await plugin.cancel(id: p.id);
  }
  for (final active in await plugin.getActiveNotifications()) {
    final id = active.id;
    final taskChannel =
        active.channelId == 'tasks' || active.channelId == 'tasks_quiet';
    if (id == null ||
        id <= 0 ||
        (!taskChannel && parseReminderTap(active.payload, id, null) == null)) {
      continue;
    }
    final job = eligible[id];
    if (job == null || active.title != job.title || job.at.isAfter(now)) {
      await plugin.cancel(id: id);
      pending.remove(id);
    }
  }
  for (final job in desired.values) {
    final p = pending[job.id];
    if (p?.payload == job.payload(exact) && p?.title == job.title) continue;
    Future<void> schedule(bool precise) => plugin.zonedSchedule(
      id: job.id,
      title: job.title,
      body: 'Tap to open your task.',
      payload: job.payload(precise),
      scheduledDate: tz.TZDateTime.from(job.at, tz.UTC),
      notificationDetails: reminderDetails(job.quiet, actionable: true),
      androidScheduleMode: precise
          ? AndroidScheduleMode.exactAllowWhileIdle
          : AndroidScheduleMode.inexactAllowWhileIdle,
    );
    try {
      await schedule(exact);
    } on PlatformException catch (e) {
      if (!exact || e.code != 'exact_alarms_not_permitted') rethrow;
      await schedule(false);
    }
  }
  return desired.length;
}
