import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:reclaim/app/app.dart';
import 'package:reclaim/app/providers.dart';
import 'package:reclaim/core/calendar.dart';
import 'package:reclaim/core/database/database.dart';
import 'package:reclaim/features/tasks/repository.dart';
import 'package:reclaim/features/reminders/reminders.dart';
import 'package:timezone/timezone.dart' as tz;

void main() {
  testWidgets('skip onboarding, add a task, mark done, undo and search', (
    tester,
  ) async {
    final db = AppDatabase(executor: NativeDatabase.memory());
    var serial = 0;
    final repo = TaskRepository(
      db,
      AppClock(tz.UTC, now: () => DateTime.utc(2024, 2, 1)),
      () => 'id-${serial++}',
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [readyProvider.overrideWith((_) async => repo)],
        child: const ReclaimApp(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Nothing scheduled'), findsOneWidget);
    await tester.tap(find.byTooltip('Add task'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Wash dishes');
    await tester.tap(find.text('Reminder time'));
    await tester.pumpAndSettle();
    Navigator.of(tester.element(find.byType(TimePickerDialog)))
        .pop(const TimeOfDay(hour: 16, minute: 15));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save task'));
    await tester.pumpAndSettle();
    expect(find.text('Wash dishes'), findsNWidgets(2));
    final reminder = (await repo.reminders()).single;
    expect(reminder.at, DateTime.utc(2024, 2, 1, 16, 15));
    await tester.drag(find.byType(ListView).first, const Offset(0, -350));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Mark done'));
    await tester.pumpAndSettle();
    expect(find.text('1 of 1 tasks completed'), findsOneWidget);
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(find.text('0 of 1 tasks completed'), findsOneWidget);
    await tester.tap(find.widgetWithText(NavigationDestination, 'Tasks'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Missing');
    await tester.pumpAndSettle();
    expect(find.text('No tasks in this view.'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    await db.close();
  });
}
