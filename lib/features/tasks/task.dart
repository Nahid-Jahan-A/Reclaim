import 'dart:convert';
import 'dart:math';

import 'package:timezone/timezone.dart' as tz;

import '../../core/calendar.dart';
import '../../core/failure.dart';

enum Repeat { none, daily, weekly, monthly, weekdays }

enum Priority { low, normal, high }

enum TaskState { pending, inProgress, completed, skipped }

const reminderSnoozeMinutes = [5, 10, 15, 30, 60];

final class TaskDraft {
  const TaskDraft({
    required this.title,
    this.description = '',
    this.category = 'Personal',
    this.priority = Priority.normal,
    this.essential = false,
    this.private = false,
    this.estimate = 15,
    this.tiny = 2,
    this.date,
    this.minute,
    this.reminderMinute,
    this.fixedZoneId,
    this.repeat = Repeat.none,
    this.interval = 1,
    this.weekdays = const {},
    this.end,
    this.steps = const [],
  });
  final String title, description, category;
  final Priority priority;
  final bool essential, private;
  final int estimate, tiny, interval;
  final LocalDate? date, end;
  final int? minute;
  final int? reminderMinute;
  final String? fixedZoneId;
  tz.Location scheduleZone(tz.Location deviceZone) =>
      fixedZoneId == null ? deviceZone : tz.getLocation(fixedZoneId!);
  final Repeat repeat;
  final Set<int> weekdays;
  final List<String> steps;

  void validate() {
    void reject(String message) =>
        throw AppFailure(FailureKind.validation, message);
    if (title.trim().isEmpty || title.trim().length > 120) {
      reject('Enter a title of 1–120 characters.');
    }
    if (description.length > 2000) {
      reject('Keep the description under 2,001 characters.');
    }
    if (category.trim().isEmpty || category.length > 80) {
      reject('Enter a category of 1–80 characters.');
    }
    if (estimate < 1 ||
        estimate > 720 ||
        tiny < 1 ||
        tiny > 10 ||
        tiny > estimate) {
      reject(
        'Choose a 1–720 minute estimate and a 1–10 minute tiny start within it.',
      );
    }
    if (minute != null && (date == null || minute! < 0 || minute! >= 1440)) {
      reject('Choose a valid date and time.');
    }
    if (repeat != Repeat.none && date == null) {
      reject('Repeating tasks need a start date.');
    }
    if (reminderMinute != null &&
        (date == null || reminderMinute! < 0 || reminderMinute! >= 1440)) {
      reject('Choose a date and a valid reminder time.');
    }
    if (fixedZoneId != null &&
        (minute == null ||
            !tz.timeZoneDatabase.locations.containsKey(fixedZoneId))) {
      reject('Choose a valid time and timezone.');
    }
    if (interval < 1 || interval > 999) {
      reject('Choose a repeat interval from 1 to 999.');
    }
    if (repeat == Repeat.weekdays &&
        (weekdays.isEmpty || weekdays.any((day) => day < 1 || day > 7))) {
      reject('Select at least one weekday.');
    }
    if (end != null &&
        (repeat == Repeat.none || date == null || end!.compareTo(date!) < 0)) {
      reject('The repeat end must be on or after the start date.');
    }
    if (steps.any((s) => s.trim().isEmpty || s.length > 120)) {
      reject('Give each step a title of 1–120 characters.');
    }
  }

  bool occursOn(LocalDate day) {
    final anchor = date;
    if (anchor == null ||
        day.compareTo(anchor) < 0 ||
        (end != null && day.compareTo(end!) > 0)) {
      return false;
    }
    final delta = day.value.difference(anchor.value).inDays;
    final months =
        (day.value.year - anchor.value.year) * 12 +
        day.value.month -
        anchor.value.month;
    final weekday = day.value.weekday;
    return switch (repeat) {
      Repeat.none => delta == 0,
      Repeat.daily => delta % interval == 0,
      Repeat.weekly => delta % (interval * 7) == 0,
      Repeat.weekdays =>
        weekdays.contains(weekday) &&
            ((delta + anchor.value.weekday - 1) ~/ 7) % interval == 0,
      Repeat.monthly =>
        months % interval == 0 &&
            day.value.day ==
                min(
                  anchor.value.day,
                  DateTime.utc(day.value.year, day.value.month + 1, 0).day,
                ),
    };
  }

  String encode() => jsonEncode({
    'title': title.trim(),
    'description': description.trim(),
    'category': category.trim(),
    'priority': priority.name,
    'essential': essential,
    'private': private,
    'estimate': estimate,
    'tiny': tiny,
    'date': date?.toString(),
    'minute': minute,
    if (reminderMinute != null) 'reminderMinute': reminderMinute,
    if (fixedZoneId != null) 'fixedZoneId': fixedZoneId,
    'repeat': repeat.name,
    'interval': interval,
    'weekdays': weekdays.toList()..sort(),
    'end': end?.toString(),
    'steps': steps.map((s) => s.trim()).toList(),
  });
  factory TaskDraft.decode(String raw) {
    final j = jsonDecode(raw) as Map<String, dynamic>;
    LocalDate? day(String key) =>
        j[key] == null ? null : LocalDate.parse(j[key] as String);
    return TaskDraft(
      title: j['title'] as String,
      description: j['description'] as String,
      category: j['category'] as String,
      priority: Priority.values.byName(j['priority']),
      essential: j['essential'],
      private: j['private'],
      estimate: j['estimate'],
      tiny: j['tiny'],
      date: day('date'),
      minute: j['minute'],
      reminderMinute: j['reminderMinute'] as int?,
      fixedZoneId: j['fixedZoneId'] as String?,
      repeat: Repeat.values.byName(j['repeat']),
      interval: j['interval'],
      weekdays: (j['weekdays'] as List).cast<int>().toSet(),
      end: day('end'),
      steps: List<String>.from(j['steps'] as List),
    )..validate();
  }
}

bool canTransition(TaskState from, TaskState to) => switch (from) {
  TaskState.pending => {
    TaskState.completed,
    TaskState.skipped,
    TaskState.inProgress,
  }.contains(to),
  TaskState.inProgress => to != TaskState.inProgress,
  TaskState.completed || TaskState.skipped => to == TaskState.pending,
};
