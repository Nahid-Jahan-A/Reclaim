import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;
import 'package:uuid/uuid.dart';

import '../core/calendar.dart';
import '../core/database/database.dart';
import '../features/tasks/repository.dart';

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
final preferenceProvider = StreamProvider(
  (ref) => ref.watch(repositoryProvider).watchPreferences(),
);
final occurrencesProvider = StreamProvider(
  (ref) => ref.watch(repositoryProvider).watchAll(),
);
final archivedProvider = StreamProvider(
  (ref) => ref.watch(repositoryProvider).watchArchived(),
);
final historyProvider = StreamProvider.family<List<TaskEvent>, String>(
  (ref, id) => ref.watch(repositoryProvider).history(id),
);
final clockTickProvider = NotifierProvider<ClockTick, int>(ClockTick.new);

class ClockTick extends Notifier<int> {
  @override
  int build() => 0;
  void refresh() => state++;
}
