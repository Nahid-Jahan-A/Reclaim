import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../core/calendar.dart';
import '../../core/database/database.dart';
import '../../core/failure.dart';
import 'task.dart';

class TaskRepository {
  TaskRepository(this.db, this.clock, this.newId);
  final AppDatabase db;
  AppClock clock;
  final String Function() newId;
  int get stamp => clock.nowUtc.millisecondsSinceEpoch;
  Stream<List<Occurrence>> watchAll() {
    final rows =
        db.select(db.occurrences).join([
          innerJoin(
            db.tasks,
            db.tasks.id.equalsExp(db.occurrences.taskId),
            useColumns: false,
          ),
        ])..where(
          db.tasks.archivedAt.isNull() |
              db.occurrences.status.isIn(['completed', 'skipped']),
        );
    return rows.map((r) => r.readTable(db.occurrences)).watch();
  }

  Stream<Set<String>> watchArchived() =>
      (db.select(db.tasks)..where((r) => r.archivedAt.isNotNull())).watch().map(
        (rows) => rows.map((r) => r.id).toSet(),
      );
  Stream<List<TaskEvent>> history(String id) =>
      (db.select(db.taskEvents)
            ..where((e) => e.occurrenceId.equals(id))
            ..orderBy([(e) => OrderingTerm.desc(e.atUtc)]))
          .watch();
  Stream<Preference> watchPreferences() =>
      db.select(db.preferences).watchSingle();
  Future<void> savePreferences(PreferencesCompanion values) =>
      db.transaction(() async {
        await db.update(db.preferences).write(values);
        if (values.quietStart.present || values.quietEnd.present) {
          await _invalidate();
        }
      });
  Future<void> saveSetup(
    PreferencesCompanion values,
    String firstTask, {
    int? reminderMinute,
  }) => db.transaction(() async {
    if (firstTask.trim().isNotEmpty) {
      await create(
        TaskDraft(
          title: firstTask,
          date: clock.today,
          reminderMinute: reminderMinute,
        ),
      );
    }
    await savePreferences(values);
  });
  Future<List<String>> categoryNames() async =>
      (await db.select(db.categories).get()).map((r) => r.name).toList();
  Future<Occurrence> byId(String id) async {
    final row = await (db.select(
      db.occurrences,
    )..where((r) => r.id.equals(id))).getSingleOrNull();
    if (row == null) {
      throw const AppFailure(
        FailureKind.notFound,
        'This task is no longer available.',
      );
    }
    return row;
  }

  Future<String> _category(String name) async {
    final existing = await (db.select(
      db.categories,
    )..where((r) => r.name.equals(name.trim()))).getSingleOrNull();
    if (existing != null) return existing.id;
    final id = newId();
    await db
        .into(db.categories)
        .insert(CategoriesCompanion.insert(id: id, name: name.trim()));
    return id;
  }

  Future<void> _event(String id, String kind, {String? commandId}) => db
      .into(db.taskEvents)
      .insert(
        TaskEventsCompanion.insert(
          id: newId(),
          occurrenceId: id,
          kind: kind,
          atUtc: stamp,
          commandId: Value(commandId),
        ),
      );
  Future<void> _invalidate() async {
    for (final kind in ['widget.publish', 'notifications.reconcile']) {
      await db.customUpdate(
        'INSERT INTO effect_jobs (kind,requested_revision) VALUES (?,1) ON CONFLICT(kind) DO UPDATE SET requested_revision=requested_revision+1',
        variables: [Variable.withString(kind)],
        updates: {db.effectJobs},
      );
    }
  }

  Future<String> create(TaskDraft draft) async {
    draft.validate();
    _checkReminderTime(draft, draft.date);
    return db.transaction(() async {
      final taskId = newId();
      await db
          .into(db.tasks)
          .insert(
            TasksCompanion.insert(
              id: taskId,
              categoryId: await _category(draft.category),
              draftJson: draft.encode(),
              createdAt: stamp,
              updatedAt: stamp,
            ),
          );
      await _generate(taskId, draft);
      await _invalidate();
      return taskId;
    });
  }

  int? _due(LocalDate? date, TaskDraft draft) =>
      date == null || draft.minute == null
      ? null
      : wallTimeUtc(
          date,
          draft.minute!,
          draft.scheduleZone(clock.zone),
        ).millisecondsSinceEpoch;
  Iterable<LocalDate?> _dates(TaskDraft draft, LocalDate? effective) sync* {
    if (draft.repeat == Repeat.none) {
      yield draft.date;
      return;
    }
    final today = LocalDate.fromFields(
      tz.TZDateTime.from(clock.nowUtc, draft.scheduleZone(clock.zone)),
    );
    final anchor = draft.date!;
    // A series starting beyond the horizon still has a visible first occurrence.
    final start = [today, anchor, ?effective]..sort();
    final first = start.last;
    final horizon = (first.compareTo(today.plusDays(30)) > 0
        ? first.plusDays(6)
        : today.plusDays(30));
    for (var day = first; day.compareTo(horizon) <= 0; day = day.plusDays(1)) {
      if (draft.occursOn(day)) yield day;
    }
  }

  Future<bool> _generate(
    String taskId,
    TaskDraft draft, {
    LocalDate? effective,
  }) async {
    var modified = false;
    for (final day in _dates(draft, effective)) {
      final key = draft.repeat == Repeat.none ? 'once' : day.toString();
      final existing =
          await (db.select(db.occurrences)..where(
                (r) => r.taskId.equals(taskId) & r.recurrenceKey.equals(key),
              ))
              .getSingleOrNull();
      if (existing != null) continue;
      final date = day?.toString();
      final due = _due(day, draft);
      final id = newId();
      await db
          .into(db.occurrences)
          .insert(
            OccurrencesCompanion.insert(
              id: id,
              taskId: taskId,
              recurrenceKey: key,
              originalDate: Value(date),
              originalDueAt: Value(due),
              localDate: Value(date),
              dueAt: Value(due),
              zoneId: Value(draft.scheduleZone(clock.zone).name),
              snapshot: draft.encode(),
              createdAt: stamp,
              updatedAt: stamp,
            ),
          );
      if (draft.reminderMinute != null) {
        await db
            .into(db.notificationJobs)
            .insert(NotificationJobsCompanion.insert(occurrenceId: id));
      }
      await _event(id, 'created');
      modified = true;
    }
    return modified;
  }

  Future<void> reconcile() => db.transaction(() async {
    var changed = false;
    for (final row in await (db.select(
      db.tasks,
    )..where((r) => r.archivedAt.isNull())).get()) {
      // A move can put the occurrence outside its template's generation window.
      final toRezone =
          await (db.select(db.occurrences)..where(
                (r) =>
                    r.taskId.equals(row.id) &
                    r.status.equals('pending') &
                    r.firstStartedAt.isNull() &
                    r.localDate.isBiggerOrEqualValue(clock.today.toString()) &
                    (r.zoneId.isNull() |
                        r.zoneId.equals(clock.zone.name).not()),
              ))
              .get();
      for (final occurrence in toRezone) {
        final day = LocalDate.parse(occurrence.localDate!);
        final draft = TaskDraft.decode(occurrence.snapshot);
        if (draft.fixedZoneId != null) continue;
        await (db.update(
          db.occurrences,
        )..where((r) => r.id.equals(occurrence.id))).write(
          OccurrencesCompanion(
            zoneId: Value(clock.zone.name),
            dueAt: Value(_due(day, draft)),
            updatedAt: Value(stamp),
          ),
        );
        changed = true;
      }
      if (await _generate(
        row.id,
        TaskDraft.decode(row.draftJson),
        effective: row.effectiveFrom == null
            ? null
            : LocalDate.parse(row.effectiveFrom!),
      )) {
        changed = true;
      }
    }
    if (changed) await _invalidate();
  });
  Future<void> transition(
    String id,
    TaskState expected,
    TaskState next, {
    required String commandId,
  }) => db.transaction(() async {
    final previous = await (db.select(
      db.taskEvents,
    )..where((e) => e.commandId.equals(commandId))).getSingleOrNull();
    if (previous != null) return;
    final row = await byId(id);
    if (row.status != expected.name || !canTransition(expected, next)) {
      throw const AppFailure(
        FailureKind.conflict,
        'The task has changed. Review it and try again.',
      );
    }
    await (db.update(db.occurrences)..where((r) => r.id.equals(id))).write(
      OccurrencesCompanion(
        status: Value(next.name),
        isException: const Value(true),
        updatedAt: Value(stamp),
        firstStartedAt: Value(
          row.firstStartedAt ?? (next == TaskState.inProgress ? stamp : null),
        ),
        skippedAt: Value(next == TaskState.skipped ? stamp : null),
        completedAt: Value(next == TaskState.completed ? stamp : null),
      ),
    );
    if (next == TaskState.completed || next == TaskState.skipped) {
      await _clearSnooze(id);
    }
    await _event(id, switch (next) {
      TaskState.pending => switch (expected) {
        TaskState.completed => 'reopened',
        TaskState.skipped => 'restored',
        _ => 'stopped',
      },
      TaskState.inProgress => 'started',
      _ => next.name,
    }, commandId: commandId);
    await _invalidate();
  });
  Future<void> toggleStep(String id, int index, bool done) =>
      db.transaction(() async {
        final row = await byId(id);
        if (index < 0 || index >= TaskDraft.decode(row.snapshot).steps.length) {
          throw const AppFailure(
            FailureKind.conflict,
            'The list of steps changed.',
          );
        }
        final indices = (jsonDecode(row.completedSteps) as List)
            .cast<int>()
            .toSet();
        if (done) {
          indices.add(index);
        } else {
          indices.remove(index);
        }
        await (db.update(db.occurrences)..where((r) => r.id.equals(id))).write(
          OccurrencesCompanion(
            completedSteps: Value(jsonEncode(indices.toList()..sort())),
            isException: const Value(true),
            updatedAt: Value(stamp),
          ),
        );
        await _invalidate();
      });

  Future<void> edit(String id, TaskDraft draft, {required bool future}) async {
    draft.validate();
    await db.transaction(() async {
      final row = await byId(id);
      if (row.status != 'pending') {
        throw const AppFailure(
          FailureKind.conflict,
          'Reopen the task before editing.',
        );
      }
      final old = TaskDraft.decode(row.snapshot);
      final recurring = old.repeat != Repeat.none;
      if (old.reminderMinute != draft.reminderMinute ||
          row.localDate != draft.date?.toString() ||
          old.fixedZoneId != draft.fixedZoneId) {
        _checkReminderTime(draft, draft.date);
      }
      if (recurring && !future) {
        await _rewrite(row, draft, draft.date, exception: true);
      } else {
        final boundary = recurring ? LocalDate.parse(row.originalDate!) : null;
        await (db.update(
          db.tasks,
        )..where((t) => t.id.equals(row.taskId))).write(
          TasksCompanion(
            draftJson: Value(draft.encode()),
            categoryId: Value(await _category(draft.category)),
            effectiveFrom: Value(boundary?.toString()),
            updatedAt: Value(stamp),
          ),
        );
        final siblings = await (db.select(
          db.occurrences,
        )..where((r) => r.taskId.equals(row.taskId))).get();
        for (final sibling in siblings) {
          if (sibling.status != 'pending' ||
              sibling.firstStartedAt != null && sibling.id != id ||
              sibling.isException && sibling.id != id) {
            continue;
          }
          final day = sibling.originalDate == null
              ? null
              : LocalDate.parse(sibling.originalDate!);
          if (boundary != null && day!.compareTo(boundary) < 0) continue;
          if (draft.repeat == Repeat.none && sibling.recurrenceKey == 'once') {
            await _rewrite(sibling, draft, draft.date, exception: false);
          } else if (draft.repeat != Repeat.none &&
              sibling.recurrenceKey != 'once' &&
              day != null &&
              draft.occursOn(day)) {
            await _rewrite(sibling, draft, day, exception: false);
          } else {
            await (db.delete(
              db.occurrences,
            )..where((r) => r.id.equals(sibling.id))).go();
          }
        }
        await _generate(row.taskId, draft, effective: boundary);
      }
      await _invalidate();
    });
  }

  Future<void> _rewrite(
    Occurrence row,
    TaskDraft draft,
    LocalDate? day, {
    required bool exception,
  }) async {
    final old = TaskDraft.decode(row.snapshot);
    final sameSteps = jsonEncode(old.steps) == jsonEncode(draft.steps);
    if (old.reminderMinute != draft.reminderMinute ||
        row.localDate != day?.toString() ||
        old.fixedZoneId != draft.fixedZoneId) {
      if (draft.reminderMinute == null) {
        await (db.delete(
          db.notificationJobs,
        )..where((r) => r.occurrenceId.equals(row.id))).go();
      } else {
        await db
            .into(db.notificationJobs)
            .insert(
              NotificationJobsCompanion.insert(occurrenceId: row.id),
              mode: InsertMode.insertOrIgnore,
            );
        await _clearSnooze(row.id);
      }
    }
    await (db.update(db.occurrences)..where((r) => r.id.equals(row.id))).write(
      OccurrencesCompanion(
        snapshot: Value(draft.encode()),
        localDate: Value(day?.toString()),
        dueAt: Value(_due(day, draft)),
        zoneId: Value(draft.scheduleZone(clock.zone).name),
        completedSteps: sameSteps ? const Value.absent() : const Value('[]'),
        isException: Value(exception),
        updatedAt: Value(stamp),
      ),
    );
    await _event(row.id, 'edited');
  }

  Future<void> archive(String taskId) => db.transaction(() async {
    await (db.update(db.tasks)..where((t) => t.id.equals(taskId))).write(
      TasksCompanion(archivedAt: Value(stamp), updatedAt: Value(stamp)),
    );
    await _invalidate();
  });
  Future<void> deleteIncludingHistory(String taskId) =>
      db.transaction(() async {
        await (db.delete(
          db.occurrences,
        )..where((r) => r.taskId.equals(taskId))).go();
        await (db.delete(db.tasks)..where((r) => r.id.equals(taskId))).go();
        await _invalidate();
      });
  Future<void> moveToToday(String id) => db.transaction(() async {
    final row = await byId(id);
    if (row.status != 'pending' && row.status != 'inProgress') {
      throw const AppFailure(
        FailureKind.conflict,
        'Reopen the task before moving it.',
      );
    }
    final draft = TaskDraft.decode(row.snapshot);
    final zone = draft.scheduleZone(clock.zone);
    var date = clock.today;
    if (draft.fixedZoneId != null) {
      // Choose the schedule-zone date whose due instant lands on today at home.
      final instant = DateTime.fromMillisecondsSinceEpoch(
        _due(date, draft)!,
        isUtc: true,
      );
      final deviceDate = LocalDate.fromFields(
        tz.TZDateTime.from(instant, clock.zone),
      );
      date = date.plusDays(date.value.difference(deviceDate.value).inDays);
    }
    await (db.update(db.occurrences)..where((r) => r.id.equals(id))).write(
      OccurrencesCompanion(
        localDate: Value(date.toString()),
        dueAt: Value(_due(date, draft)),
        zoneId: Value(zone.name),
        updatedAt: Value(stamp),
        isException: const Value(true),
      ),
    );
    await _clearSnooze(id);
    await _event(id, 'rescheduled');
    await _invalidate();
  });
  void _checkReminderTime(TaskDraft draft, LocalDate? date) {
    if (draft.reminderMinute == null ||
        date == null ||
        draft.repeat != Repeat.none) {
      return;
    }
    if (!wallTimeUtc(
      date,
      draft.reminderMinute!,
      draft.scheduleZone(clock.zone),
    ).isAfter(clock.nowUtc)) {
      throw const AppFailure(
        FailureKind.validation,
        'Choose a future reminder time.',
      );
    }
  }

  Future<void> _clearSnooze(String id) =>
      (db.update(db.notificationJobs)..where((r) => r.occurrenceId.equals(id)))
          .write(const NotificationJobsCompanion(snoozeAt: Value(null)));

  Future<void> snoozeReminder(
    String id, {
    int minutes = 10,
    String? commandId,
  }) => db.transaction(() async {
    if (!reminderSnoozeMinutes.contains(minutes)) {
      throw const AppFailure(
        FailureKind.validation,
        'Choose an available snooze duration.',
      );
    }
    final row = await byId(id);
    final task = await (db.select(
      db.tasks,
    )..where((r) => r.id.equals(row.taskId))).getSingle();
    if (task.archivedAt != null ||
        !['inProgress', 'pending'].contains(row.status) ||
        TaskDraft.decode(row.snapshot).reminderMinute == null) {
      throw const AppFailure(
        FailureKind.conflict,
        'This reminder is no longer available.',
      );
    }
    await (db.update(
      db.notificationJobs,
    )..where((r) => r.occurrenceId.equals(id))).write(
      NotificationJobsCompanion(
        snoozeAt: Value(
          clock.nowUtc.add(Duration(minutes: minutes)).millisecondsSinceEpoch,
        ),
      ),
    );
    await _event(id, 'snoozed', commandId: commandId);
    await _invalidate();
  });
  Future<void> reset() => db.transaction(() async {
    await db.delete(db.taskEvents).go();
    await db.delete(db.occurrences).go();
    await db.delete(db.tasks).go();
    await db.delete(db.categories).go();
    await db.delete(db.preferences).go();
    await db.seedDefaults();
    await _invalidate();
  });
}
