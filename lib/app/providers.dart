import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;
import 'package:uuid/uuid.dart';

import '../core/calendar.dart';
import '../core/database/database.dart';
import '../features/tasks/repository.dart';
import '../features/tasks/widget_snapshot.dart';
import '../features/reminders/local_notifications.dart';
import '../features/reminders/reminders.dart';

final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});
Future<AppClock> deviceClock() async {
  tzdata.initializeTimeZones();
  return AppClock(
    tz.getLocation((await FlutterTimezone.getLocalTimezone()).identifier),
  );
}

final readyProvider = FutureProvider<TaskRepository>((ref) async {
  final db = ref.watch(databaseProvider);
  final repo = TaskRepository(db, await deviceClock(), const Uuid().v4);
  await repo.reconcile();
  return repo;
});
final repositoryProvider = Provider(
  (ref) => ref.watch(readyProvider).requireValue,
);
const todayWidgetChannel = MethodChannel('reclaim/today_widget');
final reminderLinkProvider = NotifierProvider<ReminderLink, ReminderTap?>(
  ReminderLink.new,
);

class ReminderLink extends Notifier<ReminderTap?> {
  @override
  ReminderTap? build() => null;
  void set(ReminderTap? tap) => state = tap;
}

final localRemindersProvider = Provider(
  (ref) =>
      LocalReminders((id) => ref.read(reminderLinkProvider.notifier).set(id)),
);
final reminderStatusProvider = StreamProvider<ReminderStatus>((ref) {
  final repo = ref.watch(repositoryProvider);
  final service = ref.watch(localRemindersProvider);
  return repo.watchReminderRevision().asyncMap(
    (_) => service.synchronize(repo),
  );
});
final publishWidgetProvider = StreamProvider<void>((ref) {
  final repo = ref.watch(repositoryProvider);
  return repo.watchWidgetRevision().asyncMap((_) async {
    final snapshot = await repo.widgetSnapshot();
    if (ref.mounted) {
      await todayWidgetChannel.invokeMethod<void>('publish', snapshot);
    }
  });
});
final preferenceProvider = StreamProvider(
  (ref) => ref.watch(repositoryProvider).watchPreferences(),
);
final occurrencesProvider = StreamProvider(
  (ref) => ref.watch(repositoryProvider).watchAll(),
);
final archivedProvider = StreamProvider(
  (ref) => ref.watch(repositoryProvider).watchArchived(),
);
final snoozeProvider = StreamProvider.autoDispose.family<int?, String>((
  ref,
  occurrenceId,
) {
  final db = ref.watch(repositoryProvider).db;
  return (db.select(db.notificationJobs)
        ..where((r) => r.occurrenceId.equals(occurrenceId)))
      .watchSingleOrNull()
      .map((r) => r?.snoozeAt);
});
final historyProvider = StreamProvider.family<List<TaskEvent>, String>(
  (ref, id) => ref.watch(repositoryProvider).history(id),
);
final clockTickProvider = NotifierProvider<ClockTick, int>(ClockTick.new);

class ClockTick extends Notifier<int> {
  @override
  int build() => 0;
  void refresh() => state++;
}
