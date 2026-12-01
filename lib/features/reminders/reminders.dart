import 'package:drift/drift.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../core/calendar.dart';
import '../tasks/repository.dart';
import '../tasks/task.dart';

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
      'reminder/v1/$occurrenceId/${at.millisecondsSinceEpoch}/${quiet ? 1 : 0}/${exact ? 1 : 0}';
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

  Future<List<TaskReminder>> reminders() => db.transaction(() async {
    final prefs = await db.select(db.preferences).getSingle();
    final rows =
        await (db.select(db.notificationJobs).join([
              innerJoin(
                db.occurrences,
                db.occurrences.id.equalsExp(db.notificationJobs.occurrenceId),
              ),
              innerJoin(
                db.tasks,
                db.tasks.id.equalsExp(db.occurrences.taskId),
                useColumns: false,
              ),
            ])..where(
              db.tasks.archivedAt.isNull() &
                  db.occurrences.status.isIn(['pending', 'inProgress']),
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
}
