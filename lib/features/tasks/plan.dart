import '../../core/database/database.dart';
import '../../core/calendar.dart';

import 'package:timezone/timezone.dart' as tz;

import 'task.dart';

extension OccurrenceView on Occurrence {
  TaskDraft get draft => TaskDraft.decode(snapshot);
  TaskState get state => TaskState.values.byName(status);
  bool get open => state == TaskState.pending || state == TaskState.inProgress;
  String? calendarDate(tz.Location? deviceZone) {
    if (deviceZone == null || dueAt == null || draft.fixedZoneId == null) {
      return localDate;
    }
    return LocalDate.fromFields(
      tz.TZDateTime.fromMillisecondsSinceEpoch(deviceZone, dueAt!),
    ).toString();
  }
}

class DayPlan {
  DayPlan(
    List<Occurrence> all,
    this.date,
    this.now, {
    bool recovery = false,
    this.deviceZone,
  }) {
    today = all.where((r) => r.calendarDate(deviceZone) == date).toList()
      ..sort(_compare);
    overdue =
        all
            .where(
              (r) =>
                  r.open &&
                  r.localDate != null &&
                  r.calendarDate(deviceZone)!.compareTo(date) < 0,
            )
            .toList()
          ..sort(_compare);
    final options = [...today.where((r) => r.open), ...overdue]..sort(_compare);
    next = options.where((r) => !recovery || r.draft.essential).firstOrNull;
  }
  final String date;
  final tz.Location? deviceZone;
  final int now;
  late final List<Occurrence> today, overdue;
  late final Occurrence? next;
  int get completed =>
      today.where((r) => r.state == TaskState.completed).length;
  int get skipped => today.where((r) => r.state == TaskState.skipped).length;
  int get planned => today.length - skipped;
  int _rank(Occurrence r) {
    final due =
        (r.dueAt != null && r.dueAt! <= now) ||
        r.calendarDate(deviceZone)!.compareTo(date) < 0;
    if (due) return r.draft.essential ? 0 : 1;
    return r.draft.essential || r.draft.priority == Priority.high ? 2 : 3;
  }

  int _compare(Occurrence a, Occurrence b) {
    final order = [
      _rank(a).compareTo(_rank(b)),
      (a.dueAt ?? 0x1fffffffffffff).compareTo(b.dueAt ?? 0x1fffffffffffff),
      b.draft.priority.index.compareTo(a.draft.priority.index),
      a.createdAt.compareTo(b.createdAt),
      a.id.compareTo(b.id),
    ];
    return order.firstWhere((v) => v != 0, orElse: () => 0);
  }
}
