import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:reclaim/core/calendar.dart';
import 'package:reclaim/core/database/database.dart';
import 'package:reclaim/core/failure.dart';
import 'package:reclaim/features/reminders/local_notifications.dart';
import 'package:reclaim/features/reminders/reminders.dart';
import 'package:reclaim/features/tasks/repository.dart';
import 'package:reclaim/features/tasks/task.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

class _Notifications extends Fake implements FlutterLocalNotificationsPlugin {
  final pending = <int, PendingNotificationRequest>{};
  final active = <int, ActiveNotification>{};
  final schedules = <AndroidScheduleMode>[];
  NotificationDetails? lastDetails;
  bool denyExact = false;
  @override
  Future<List<PendingNotificationRequest>>
  pendingNotificationRequests() async => pending.values.toList();
  @override
  Future<List<ActiveNotification>> getActiveNotifications() async =>
      active.values.toList();
  @override
  Future<void> cancel({required int id, String? tag}) async {
    pending.remove(id);
    active.remove(id);
  }

  @override
  Future<void> zonedSchedule({
    required int id,
    required tz.TZDateTime scheduledDate,
    required NotificationDetails notificationDetails,
    required AndroidScheduleMode androidScheduleMode,
    String? title,
    String? body,
    String? payload,
    DateTimeComponents? matchDateTimeComponents,
  }) async {
    if (denyExact &&
        androidScheduleMode == AndroidScheduleMode.exactAllowWhileIdle) {
      throw PlatformException(code: 'exact_alarms_not_permitted');
    }
    schedules.add(androidScheduleMode);
    lastDetails = notificationDetails;
    pending[id] = PendingNotificationRequest(id, title, body, payload);
  }
}

void main() {
  late AppDatabase db;
  late TaskRepository repo;
  late DateTime now;
  late _Notifications os;
  Directory? migrationDirectory;
  var serial = 0;
  setUp(() {
    tzdata.initializeTimeZones();
    db = AppDatabase(executor: NativeDatabase.memory());
    now = DateTime.utc(2026, 12, 1, 12);
    repo = TaskRepository(
      db,
      AppClock(tz.UTC, now: () => now),
      () => 'id-${serial++}',
    );
    os = _Notifications();
  });
  tearDown(() async {
    await db.close();
    await migrationDirectory?.delete(recursive: true);
    migrationDirectory = null;
  });
  Future<int> sync({
    bool enabled = true,
    bool exact = true,
    int limit = 60,
  }) async => reconcileNotifications(
    os,
    await repo.reminders(),
    now: now,
    enabled: enabled,
    exact: exact,
    limit: limit,
  );

  test('edits replace an alarm, snooze survives reconciliation, completion and delete cancel it', () async {
    TaskDraft draft(int minute) => TaskDraft(
      title: 'Sensitive title',
      private: true,
      date: repo.clock.today,
      reminderMinute: minute,
    );
    final taskId = await repo.create(draft(18 * 60));
    await sync();
    final initial = os.pending.values.single;
    expect(initial.title, 'Personal task');
    expect(initial.payload, isNot(contains('Sensitive')));
    await sync();
    expect(os.schedules, hasLength(1));
    final occurrence = (await repo.watchAll().first).single.id;
    await repo.edit(occurrence, draft(23 * 60), future: false);
    await sync();
    expect(os.pending.keys.single, initial.id);
    expect(os.pending.values.single.payload, isNot(initial.payload));
    expect((await repo.reminders()).single.quiet, isTrue);
    await repo.snoozeReminder(occurrence);
    await repo.reconcile();
    expect(
      (await repo.reminders()).single.at,
      now.add(const Duration(minutes: 10)),
    );
    await repo.transition(
      occurrence,
      TaskState.pending,
      TaskState.completed,
      commandId: 'done',
    );
    await sync();
    expect(os.pending, isEmpty);
    await repo.transition(
      occurrence,
      TaskState.completed,
      TaskState.pending,
      commandId: 'undo',
    );
    expect((await repo.reminders()).single.at, DateTime.utc(2026, 12, 1, 23));
    await sync();
    expect(os.pending.keys.single, initial.id);
    await repo.deleteIncludingHistory(taskId);
    await sync();
    expect(os.pending, isEmpty);
  });

  test('existing alarms gain actions and old notification body taps still open details', () async {
    await repo.create(
      TaskDraft(title: 'Walk', date: repo.clock.today, reminderMinute: 15 * 60),
    );
    final job = (await repo.reminders()).single;
    final oldPayload = job.payload(true).replaceFirst('v2', 'v1');
    os.pending[job.id] = PendingNotificationRequest(
      job.id,
      job.title,
      '',
      oldPayload,
    );
    await sync();
    expect(os.schedules, hasLength(1));
    expect(os.lastDetails!.android!.actions!.map((a) => a.id), [
      'start',
      'snooze',
      'complete',
    ]);
    expect(os.lastDetails!.iOS!.categoryIdentifier, 'task_actions');
    expect(reminderDetails(false).android!.actions, isNull);
    expect(
      parseReminderTap(oldPayload, job.id, null)?.occurrenceId,
      job.occurrenceId,
    );
    expect(parseReminderTap(oldPayload, job.id, 'complete'), isNull);
    expect(parseReminderTap(job.payload(true), job.id, 'delete'), isNull);
    expect(
      parseReminderTap('reminder/v2/../bad/1/1', job.id, 'snooze'),
      isNull,
    );
  });

  test('notification actions target the current alarm and repeated callbacks are idempotent', () async {
    final taskId = await repo.create(
      TaskDraft(title: 'Walk', date: repo.clock.today, reminderMinute: 15 * 60),
    );
    final job = (await repo.reminders()).single;
    ReminderTap tap(TaskReminder source, String action) =>
        parseReminderTap(source.payload(true), source.id, action)!;
    expect(await repo.applyReminderAction(tap(job, 'start')), isTrue);
    expect((await repo.byId(job.occurrenceId)).status, 'inProgress');
    await expectLater(
      repo.applyReminderAction(tap(job, 'snooze'), minutes: 2),
      throwsA(isA<AppFailure>()),
    );
    expect(
      await repo.applyReminderAction(tap(job, 'snooze'), minutes: 5),
      isTrue,
    );
    now = now.add(const Duration(minutes: 1));
    expect(
      await repo.applyReminderAction(tap(job, 'snooze'), minutes: 5),
      isTrue,
    );
    final snoozed = (await repo.reminders()).single;
    expect(snoozed.at, now.add(const Duration(minutes: 4)));
    expect(await repo.applyReminderAction(tap(job, 'complete')), isFalse);
    expect(await repo.applyReminderAction(tap(snoozed, 'complete')), isTrue);
    expect(await repo.applyReminderAction(tap(snoozed, 'complete')), isTrue);
    expect((await repo.byId(job.occurrenceId)).status, 'completed');
    final events = await repo.history(job.occurrenceId).first;
    expect(events.where((e) => e.kind == 'completed'), hasLength(1));
    expect(events.where((e) => e.kind == 'snoozed'), hasLength(1));
    await repo.deleteIncludingHistory(taskId);
    expect(await repo.applyReminderAction(tap(snoozed, 'complete')), isFalse);
  });

  test('nearest alarms get slots, revocation cancels, precision falls back, and elapsed alerts never replay', () async {
    for (final hour in [21, 17, 18]) {
      await repo.create(
        TaskDraft(
          title: 'At $hour',
          date: repo.clock.today,
          reminderMinute: hour * 60,
        ),
      );
    }
    os.denyExact = true;
    await sync(limit: 2);
    expect(os.pending.values.map((p) => p.title), ['At 17', 'At 18']);
    expect(
      os.schedules,
      everyElement(AndroidScheduleMode.inexactAllowWhileIdle),
    );
    await sync(enabled: false);
    expect(os.pending, isEmpty);
    now = DateTime.utc(2026, 12, 1, 19);
    await sync(exact: false);
    expect(os.pending.values.single.title, 'At 21');
    await repo.reset();
    await sync();
    expect(os.pending, isEmpty);
  });

  test('floating and fixed recurring reminders use their own wall clocks after travel', () async {
    now = DateTime.utc(2024, 3, 8, 12);
    final start = LocalDate.parse('2024-03-10');
    for (final fixed in [true, false]) {
      await repo.create(
        TaskDraft(
          title: fixed ? 'Fixed' : 'Floating',
          date: start,
          repeat: Repeat.daily,
          end: start,
          minute: 10 * 60,
          reminderMinute: 2 * 60 + 30,
          fixedZoneId: fixed ? 'America/New_York' : null,
        ),
      );
    }
    repo.clock = AppClock(tz.getLocation('Asia/Dhaka'), now: () => now);
    await repo.reconcile();
    final reminders = await repo.reminders();
    expect(
      reminders.firstWhere((r) => r.title == 'Fixed').at,
      DateTime.utc(2024, 3, 10, 7),
    );
    expect(
      reminders.firstWhere((r) => r.title == 'Floating').at,
      DateTime.utc(2024, 3, 9, 20, 30),
    );
    expect(isQuietMinute(23 * 60, 22 * 60, 7 * 60), isTrue);
    expect(isQuietMinute(7 * 60, 22 * 60, 7 * 60), isFalse);
    expect(isQuietMinute(30, 30, 30), isFalse);
    await expectLater(
      repo.create(
        TaskDraft(title: 'Past', date: repo.clock.today, reminderMinute: 1),
      ),
      throwsA(isA<AppFailure>()),
    );
  });

  test('delayed alarms survive refresh, while skipped and archived reminders are cleared', () async {
    await repo.create(
      TaskDraft(
        title: 'Walk',
        date: repo.clock.today,
        reminderMinute: 12 * 60 + 5,
      ),
    );
    await sync(exact: false);
    final alarm = os.pending.values.single;
    now = now.add(const Duration(minutes: 6));
    await sync(exact: false);
    expect(os.pending.keys, contains(alarm.id));
    os.pending.clear();
    os.active[alarm.id] = ActiveNotification(
      id: alarm.id,
      title: alarm.title,
      channelId: 'tasks',
    );
    os.active[2000] = const ActiveNotification(id: 2000, channelId: 'other');
    await sync(exact: false);
    expect(os.schedules, hasLength(1));
    final row = (await repo.watchAll().first).single;
    await repo.transition(
      row.id,
      TaskState.pending,
      TaskState.skipped,
      commandId: 'skip',
    );
    await sync();
    expect(os.active.keys, [2000]);
    final taskId = await repo.create(
      TaskDraft(
        title: 'Later',
        date: repo.clock.today,
        reminderMinute: 14 * 60,
      ),
    );
    await sync();
    await repo.archive(taskId);
    await sync();
    expect(os.pending, isEmpty);
  });

  test(
    'a v1 database upgrades in place and existing tasks stay reminder-free',
    () async {
      final temp = await Directory.systemTemp.createTemp('reclaim-v1-');
      migrationDirectory = temp;
      final file = File('${temp.path}/reclaim.db');
      await db.close();
      final old = AppDatabase(executor: NativeDatabase(file));
      final oldRepo = TaskRepository(old, repo.clock, repo.newId);
      final taskId = await oldRepo.create(
        TaskDraft(title: 'Existing task', date: repo.clock.today),
      );
      await old.customStatement('DROP TABLE notification_jobs');
      await old.customStatement('PRAGMA user_version = 1');
      await old.close();
      final upgraded = AppDatabase(executor: NativeDatabase(file));
      db = upgraded;
      final restored = TaskRepository(upgraded, repo.clock, repo.newId);
      final row = (await restored.watchAll().first).single;
      expect(row.taskId, taskId);
      expect(await restored.reminders(), isEmpty);
      await restored.edit(
        row.id,
        TaskDraft(
          title: 'Existing task',
          date: repo.clock.today,
          reminderMinute: 18 * 60,
        ),
        future: false,
      );
      expect((await restored.reminders()).single.occurrenceId, row.id);
    },
  );
}
