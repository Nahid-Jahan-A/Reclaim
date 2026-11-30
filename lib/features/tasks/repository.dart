import 'dart:convert';

import 'package:drift/drift.dart';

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
      db.update(db.preferences).write(values);
  Future<void> saveSetup(PreferencesCompanion values, String firstTask) =>
      db.transaction(() async {
        if (firstTask.trim().isNotEmpty) {
          await create(TaskDraft(title: firstTask, date: clock.today));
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
      await db.customStatement(
        'INSERT INTO effect_jobs (kind,requested_revision) VALUES (?,1) ON CONFLICT(kind) DO UPDATE SET requested_revision=requested_revision+1',
        [kind],
      );
    }
  }

  Future<String> create(TaskDraft draft) async {
    draft.validate();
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

  int? _due(LocalDate? date, int? minute) => date == null || minute == null
      ? null
      : wallTimeUtc(date, minute, clock.zone).millisecondsSinceEpoch;
  Iterable<LocalDate?> _dates(TaskDraft draft, LocalDate? effective) sync* {
    if (draft.repeat == Repeat.none) {
      yield draft.date;
      return;
    }
    final today = clock.today;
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
      final date = day?.toString();
      final due = _due(day, draft.minute);
      if (existing != null) {
        if (!existing.isException &&
            existing.status == 'pending' &&
            existing.firstStartedAt == null &&
            day != null &&
            day.compareTo(clock.today) >= 0 &&
            existing.zoneId != clock.zone.name) {
          await (db.update(
            db.occurrences,
          )..where((r) => r.id.equals(existing.id))).write(
            OccurrencesCompanion(
              zoneId: Value(clock.zone.name),
              dueAt: Value(due),
              updatedAt: Value(stamp),
            ),
          );
          modified = true;
        }
        continue;
      }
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
              zoneId: Value(clock.zone.name),
              snapshot: draft.encode(),
              createdAt: stamp,
              updatedAt: stamp,
            ),
          );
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
    await (db.update(db.occurrences)..where((r) => r.id.equals(row.id))).write(
      OccurrencesCompanion(
        snapshot: Value(draft.encode()),
        localDate: Value(day?.toString()),
        dueAt: Value(_due(day, draft.minute)),
        zoneId: Value(clock.zone.name),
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
    final date = clock.today;
    await (db.update(db.occurrences)..where((r) => r.id.equals(id))).write(
      OccurrencesCompanion(
        localDate: Value(date.toString()),
        dueAt: Value(_due(date, TaskDraft.decode(row.snapshot).minute)),
        zoneId: Value(clock.zone.name),
        updatedAt: Value(stamp),
        isException: const Value(true),
      ),
    );
    await _event(id, 'rescheduled');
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
