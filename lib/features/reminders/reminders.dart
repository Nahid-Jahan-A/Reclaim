import 'package:drift/drift.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../core/calendar.dart';
import '../tasks/repository.dart';
import '../tasks/task.dart';

enum ReminderAction {
  start('Start'),
  snooze('Snooze'),
  complete('Mark done');

  const ReminderAction(this.label);
  final String label;
}

typedef ReminderTap = ({
  String occurrenceId,
  int platformId,
  int at,
  ReminderAction? action,
});

ReminderTap? parseReminderTap(String? payload, int? id, String? actionId) {
  final parts = payload?.split('/');
  if (parts == null ||
      parts.length != 6 ||
      parts[0] != 'reminder' ||
      !{'v1', 'v2'}.contains(parts[1]) ||
      id == null ||
      id <= 0 ||
      !RegExp(r'^[A-Za-z0-9-]{1,80}$').hasMatch(parts[2]) ||
      !{'0', '1'}.contains(parts[4]) ||
      !{'0', '1'}.contains(parts[5])) {
    return null;
  }
  final at = int.tryParse(parts[3]);
  if (at == null || at <= 0) return null;
  final action = ReminderAction.values
      .where((a) => a.name == actionId)
      .firstOrNull;
  if (actionId != null &&
      actionId.isNotEmpty &&
      (action == null || parts[1] != 'v2')) {
    return null;
  }
  return (occurrenceId: parts[2], platformId: id, at: at, action: action);
}

class TaskReminder {
  const TaskReminder(
    this.id,
    this.occurrenceId,
    this.title,
    this.at,
    this.quiet,
  );
  final int id;
  final String occurrenceId, title;
  final DateTime at;
  final bool quiet;
  String payload(bool exact) =>
      'reminder/v2/$occurrenceId/${at.millisecondsSinceEpoch}/${quiet ? 1 : 0}/${exact ? 1 : 0}';
}

bool isQuietMinute(int minute, int start, int end) => start <= end
    ? minute >= start && minute < end
    : minute >= start || minute < end;

extension ReminderProjection on TaskRepository {
  Stream<int> watchReminderRevision() =>
      (db.select(db.effectJobs)
            ..where((j) => j.kind.equals('notifications.reconcile')))
          .watchSingleOrNull()
          .map((j) => j?.requestedRevision ?? 0)
          .distinct();

  Future<List<TaskReminder>> reminders({String? occurrenceId}) =>
      db.transaction(() async {
        final prefs = await db.select(db.preferences).getSingle();
        final rows =
            await (db.select(db.notificationJobs).join([
                  innerJoin(
                    db.occurrences,
                    db.occurrences.id.equalsExp(
                      db.notificationJobs.occurrenceId,
                    ),
                  ),
                  innerJoin(
                    db.tasks,
                    db.tasks.id.equalsExp(db.occurrences.taskId),
                    useColumns: false,
                  ),
                ])..where(
                  db.tasks.archivedAt.isNull() &
                      db.occurrences.status.isIn(['pending', 'inProgress']) &
                      (occurrenceId == null
                          ? const Constant(true)
                          : db.occurrences.id.equals(occurrenceId)),
                ))
                .get();
        final result = <TaskReminder>[];
        for (final entry in rows) {
          final row = entry.readTable(db.occurrences);
          final job = entry.readTable(db.notificationJobs);
          final draft = TaskDraft.decode(row.snapshot);
          if (draft.reminderMinute == null || row.localDate == null) continue;
          final at = job.snoozeAt == null
              ? wallTimeUtc(
                  LocalDate.parse(row.localDate!),
                  draft.reminderMinute!,
                  draft.scheduleZone(clock.zone),
                )
              : DateTime.fromMillisecondsSinceEpoch(job.snoozeAt!, isUtc: true);
          final local = tz.TZDateTime.from(at, clock.zone);
          result.add(
            TaskReminder(
              job.platformId,
              row.id,
              draft.private ? 'Personal task' : draft.title,
              at,
              isQuietMinute(
                local.hour * 60 + local.minute,
                prefs.quietStart,
                prefs.quietEnd,
              ),
            ),
          );
        }
        return result..sort(
          (a, b) => a.at == b.at ? a.id.compareTo(b.id) : a.at.compareTo(b.at),
        );
      });

  Future<bool> applyReminderAction(ReminderTap tap, {int minutes = 10}) =>
      db.transaction(() async {
        final action = tap.action;
        if (action == null) return false;
        final commandId = 'reminder/${tap.platformId}/${tap.at}/${action.name}';
        final previous = await (db.select(
          db.taskEvents,
        )..where((e) => e.commandId.equals(commandId))).getSingleOrNull();
        if (previous != null) return previous.occurrenceId == tap.occurrenceId;
        final job = (await reminders(occurrenceId: tap.occurrenceId))
            .singleOrNull;
        if (job == null ||
            job.id != tap.platformId ||
            job.at.millisecondsSinceEpoch != tap.at) {
          return false;
        }
        final row = await byId(tap.occurrenceId);
        final state = TaskState.values.byName(row.status);
        switch (action) {
          case ReminderAction.start:
            if (state != TaskState.pending) return false;
            await transition(
              row.id,
              state,
              TaskState.inProgress,
              commandId: commandId,
            );
          case ReminderAction.complete:
            await transition(
              row.id,
              state,
              TaskState.completed,
              commandId: commandId,
            );
          case ReminderAction.snooze:
            await snoozeReminder(
              row.id,
              minutes: minutes,
              commandId: commandId,
            );
        }
        return true;
      });
}
