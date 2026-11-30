import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:reclaim/core/calendar.dart';
import 'package:reclaim/core/database/database.dart';
import 'package:reclaim/core/failure.dart';
import 'package:reclaim/features/tasks/plan.dart';
import 'package:reclaim/features/tasks/repository.dart';
import 'package:reclaim/features/tasks/task.dart';
import 'package:timezone/timezone.dart' as tz;

void main() {
  late AppDatabase db;
  late TaskRepository repo;
  late DateTime now;
  Directory? temporaryDirectory;
  var serial = 0;
  setUp(() {
    now = DateTime.utc(2024, 1, 31, 17);
    db = AppDatabase(executor: NativeDatabase.memory());
    repo = TaskRepository(
      db,
      AppClock(tz.UTC, now: () => now),
      () => 'id-${serial++}',
    );
  });
  tearDown(() async {
    await db.close();
    await temporaryDirectory?.delete(recursive: true);
    temporaryDirectory = null;
  });
  test('schema v1 enables foreign keys and seeds defaults only', () async {
    expect(
      (await db.customSelect('PRAGMA foreign_keys').getSingle())
          .data
          .values
          .single,
      1,
    );
    expect(
      (await db.customSelect('PRAGMA user_version').getSingle())
          .data
          .values
          .single,
      1,
    );
    expect(await repo.watchAll().first, isEmpty);
    expect(await repo.categoryNames(), hasLength(5));
    expect((await repo.watchPreferences().first).onboardingDone, isFalse);
    await expectLater(
      repo.create(const TaskDraft(title: '  ')),
      throwsA(isA<AppFailure>()),
    );
    expect(await db.select(db.tasks).get(), isEmpty);
  });
  test('monthly clamping, end date and repeated materialization', () async {
    final draft = TaskDraft(
      title: 'Kitchen',
      date: repo.clock.today,
      repeat: Repeat.monthly,
      end: LocalDate.parse('2024-03-31'),
    );
    await repo.create(draft);
    await repo.reconcile();
    expect((await repo.watchAll().first).map((r) => r.localDate), [
      '2024-01-31',
      '2024-02-29',
    ]);
    now = DateTime.utc(2024, 3, 30);
    await repo.reconcile();
    expect((await repo.watchAll().first).last.localDate, '2024-03-31');
    expect(draft.occursOn(LocalDate.parse('2024-04-30')), isFalse);
  });
  test(
    'weekday and weekly intervals stay anchored across month boundaries',
    () {
      final start = LocalDate.parse('2024-01-31');
      final days = TaskDraft(
        title: 'x',
        date: start,
        repeat: Repeat.weekdays,
        interval: 2,
        weekdays: {1, 5},
      );
      expect(days.occursOn(LocalDate.parse('2024-02-02')), isTrue);
      expect(days.occursOn(LocalDate.parse('2024-02-05')), isFalse);
      expect(days.occursOn(LocalDate.parse('2024-02-12')), isTrue);
      final everyOther = TaskDraft(
        title: 'x',
        date: start,
        repeat: Repeat.weekly,
        interval: 2,
      );
      expect(everyOther.occursOn(start.plusDays(14)), isTrue);
      expect(everyOther.occursOn(start.plusDays(7)), isFalse);
    },
  );
  test('complete, advance a day and edit future preserves history and moved exception', () async {
    await repo.create(
      TaskDraft(
        title: 'Kitchen',
        date: repo.clock.today,
        repeat: Repeat.daily,
        steps: ['Clear sink'],
      ),
    );
    final rows = await repo.watchAll().first;
    await repo.toggleStep(rows[0].id, 0, true);
    await repo.transition(
      rows[0].id,
      TaskState.pending,
      TaskState.completed,
      commandId: 'done',
    );
    await repo.transition(
      rows[0].id,
      TaskState.pending,
      TaskState.completed,
      commandId: 'done',
    );
    await repo.edit(
      rows[3].id,
      TaskDraft(
        title: 'Moved',
        date: repo.clock.today.plusDays(6),
        repeat: Repeat.daily,
      ),
      future: false,
    );
    now = now.add(const Duration(days: 1));
    await repo.reconcile();
    await repo.edit(
      rows[1].id,
      TaskDraft(
        title: 'Kitchen reset',
        date: repo.clock.today,
        repeat: Repeat.daily,
        steps: ['Wash dishes'],
      ),
      future: true,
    );
    expect((await repo.byId(rows.first.id)).draft.title, 'Kitchen');
    expect((await repo.byId(rows.first.id)).completedSteps, '[0]');
    expect((await repo.byId(rows[1].id)).draft.title, 'Kitchen reset');
    expect((await repo.byId(rows[1].id)).completedSteps, '[]');
    expect((await repo.byId(rows[3].id)).draft.title, 'Moved');
    expect((await repo.byId(rows[3].id)).recurrenceKey, rows[3].recurrenceKey);
    final events = await db.select(db.taskEvents).get();
    expect(events.where((e) => e.kind == 'completed'), hasLength(1));
    expect(await db.select(db.effectJobs).get(), hasLength(2));
  });
  test(
    'start, stop, skip and reopen preserve the first start and events',
    () async {
      await repo.create(const TaskDraft(title: 'Water plants'));
      final id = (await repo.watchAll().first).single.id;
      await repo.transition(
        id,
        TaskState.pending,
        TaskState.inProgress,
        commandId: 'a',
      );
      final stamp = (await repo.byId(id)).firstStartedAt;
      now = now.add(const Duration(minutes: 2));
      await repo.transition(
        id,
        TaskState.inProgress,
        TaskState.skipped,
        commandId: 'b',
      );
      await expectLater(
        repo.transition(
          id,
          TaskState.pending,
          TaskState.completed,
          commandId: 'stale',
        ),
        throwsA(isA<AppFailure>()),
      );
      await repo.transition(
        id,
        TaskState.skipped,
        TaskState.pending,
        commandId: 'c',
      );
      expect((await repo.byId(id)).firstStartedAt, stamp);
      expect((await repo.byId(id)).skippedAt, isNull);
    },
  );
  test(
    'Today respects due ordering, recovery and skipped denominator',
    () async {
      final today = repo.clock.today;
      for (final draft in [
        TaskDraft(title: 'High', date: today, priority: Priority.high),
        TaskDraft(title: 'Due', date: today, minute: 5),
        TaskDraft(
          title: 'Essential',
          essential: true,
          date: today.plusDays(-1),
        ),
        TaskDraft(title: 'Future', date: today.plusDays(1), essential: true),
        const TaskDraft(title: 'Floating'),
      ]) {
        await repo.create(draft);
      }
      var rows = await repo.watchAll().first;
      DayPlan plan({bool recovery = false}) =>
          DayPlan(rows, today.toString(), repo.stamp, recovery: recovery);
      expect(plan().planned, 2);
      expect(plan().overdue.length, 1);
      expect(plan().next!.draft.title, 'Essential');
      await repo.transition(
        plan().next!.id,
        TaskState.pending,
        TaskState.completed,
        commandId: 'complete',
      );
      rows = await repo.watchAll().first;
      expect(plan().next!.draft.title, 'Due');
      expect(plan(recovery: true).next, isNull);
      await repo.transition(
        plan().next!.id,
        TaskState.pending,
        TaskState.skipped,
        commandId: 'skip',
      );
      rows = await repo.watchAll().first;
      expect(plan().planned, 1);
      expect(plan().skipped, 1);
    },
  );
  test('file-backed database reopens with the completed occurrence, reset removes personal records', () async {
    final dir = await Directory.systemTemp.createTemp('reclaim-test-');
    temporaryDirectory = dir;
    final file = File('${dir.path}/plan.sqlite');
    await db.close();
    db = AppDatabase(executor: NativeDatabase(file));
    repo = TaskRepository(db, repo.clock, repo.newId);
    await repo.create(TaskDraft(title: 'Cook dinner', date: repo.clock.today));
    final row = (await repo.watchAll().first).single;
    await repo.transition(
      row.id,
      TaskState.pending,
      TaskState.completed,
      commandId: 'finish',
    );
    await db.close();
    db = AppDatabase(executor: NativeDatabase(file));
    repo = TaskRepository(db, repo.clock, repo.newId);
    expect((await repo.byId(row.id)).state, TaskState.completed);
    await repo.reset();
    expect(await repo.watchAll().first, isEmpty);
    expect(await db.select(db.taskEvents).get(), isEmpty);
    expect(await repo.categoryNames(), hasLength(5));
  });
}
