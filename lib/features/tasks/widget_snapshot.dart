import 'dart:convert';

import 'package:drift/drift.dart';

import 'plan.dart';
import 'repository.dart';

extension TodayWidgetProjection on TaskRepository {
  Stream<int> watchWidgetRevision() =>
      (db.select(db.effectJobs)
            ..where((job) => job.kind.equals('widget.publish')))
          .watchSingleOrNull()
          .map((job) => job?.requestedRevision ?? 0)
          .distinct();

  Future<String> widgetSnapshot() => db.transaction(() async {
    final now = clock.nowUtc;
    final day = clock.today;
    final revision = await (db.select(
      db.effectJobs,
    )..where((job) => job.kind.equals('widget.publish'))).getSingleOrNull();
    // A fixed-zone occurrence can fall on a different calendar day on the device.
    final rows =
        await (db.select(db.occurrences).join([
              innerJoin(
                db.tasks,
                db.tasks.id.equalsExp(db.occurrences.taskId),
                useColumns: false,
              ),
            ])..where(
              db.occurrences.localDate.isBetweenValues(
                    day.plusDays(-2).toString(),
                    day.plusDays(2).toString(),
                  ) &
                  (db.tasks.archivedAt.isNull() |
                      db.occurrences.status.equals('completed')),
            ))
            .map((row) => row.readTable(db.occurrences))
            .get();
    final plan = DayPlan(
      rows,
      day.toString(),
      now.millisecondsSinceEpoch,
      deviceZone: clock.zone,
    );
    final visible = [
      ...plan.today.where((r) => r.open),
      ...plan.today.where((r) => r.status == 'completed'),
    ];
    return jsonEncode({
      'schemaVersion': 1,
      'revision': revision?.requestedRevision ?? 0,
      'generatedAtUtc': now.toIso8601String(),
      'localDate': day.toString(),
      'timeZoneId': clock.zone.name,
      'completedCount': plan.completed,
      'plannedCount': plan.planned,
      'taskRows': [
        for (final row in visible.take(5))
          {
            'occurrenceId': row.id,
            'title': row.draft.private ? 'Personal task' : row.draft.title,
            'status': row.status,
            'dueAtUtc': row.dueAt == null
                ? null
                : DateTime.fromMillisecondsSinceEpoch(
                    row.dueAt!,
                    isUtc: true,
                  ).toIso8601String(),
            'estimatedMinutes': row.draft.estimate,
          },
      ],
    });
  });
}
