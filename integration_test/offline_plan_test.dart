import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:reclaim/app/app.dart';
import 'package:reclaim/app/providers.dart';
import 'package:reclaim/core/database/database.dart';
import 'package:reclaim/core/calendar.dart';
import 'package:reclaim/features/tasks/plan.dart';
import 'package:reclaim/features/tasks/repository.dart';
import 'package:timezone/timezone.dart' as tz;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets(
    'E01 skips onboarding, creates and completes a chore, then reopens its saved plan',
    (tester) async {
      final directory = await Directory.systemTemp.createTemp('reclaim-e01-');
      final file = File('${directory.path}/reclaim.sqlite');
      Future<AppDatabase> launch() async {
        final db = AppDatabase(executor: NativeDatabase(file));
        await tester.pumpWidget(
          ProviderScope(
            overrides: [databaseProvider.overrideWithValue(db)],
            child: const ReclaimApp(),
          ),
        );
        await tester.pumpAndSettle();
        return db;
      }

      Future<void> shutdown(AppDatabase db) async {
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpAndSettle();
        await db.close();
      }

      var db = await launch();
      try {
        await tester.tap(find.text('Skip'));
        await tester.pumpAndSettle();
        expect(find.textContaining('Nothing scheduled'), findsOneWidget);
        await tester.tap(find.byTooltip('Add task'));
        await tester.pumpAndSettle();
        await tester.enterText(find.byType(TextField), 'Kitchen cleanup');
        await tester.testTextInput.receiveAction(TextInputAction.done);
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.byTooltip('Mark done'));
        await tester.tap(find.byTooltip('Mark done'));
        await tester.pumpAndSettle();
        expect(find.text('1 of 1 tasks completed'), findsOneWidget);
        await shutdown(db);
        db = await launch();
        expect(find.text('1 of 1 tasks completed'), findsOneWidget);
        expect(find.text('Kitchen cleanup'), findsOneWidget);
      } finally {
        await shutdown(db);
        await directory.delete(recursive: true);
      }
    },
  );
  testWidgets(
    'E02 creates a daily series and edits tomorrow without rewriting today',
    (tester) async {
      final db = AppDatabase(executor: NativeDatabase.memory());
      var day = DateTime.utc(2026, 11, 30, 12);
      var serial = 0;
      final repo = TaskRepository(
        db,
        AppClock(tz.UTC, now: () => day),
        () => 'item-${serial++}',
      );
      Future<void> launch() async {
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              readyProvider.overrideWith((_) async {
                await repo.reconcile();
                return repo;
              }),
            ],
            child: const ReclaimApp(),
          ),
        );
        await tester.pumpAndSettle();
      }

      Future<void> tap(Finder target) async {
        await tester.ensureVisible(target);
        await tester.tap(target);
        await tester.pumpAndSettle();
      }

      Future<void> scrollTo(Finder target) async {
        await tester.scrollUntilVisible(
          target,
          220,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
      }

      try {
        await launch();
        await tap(find.text('Skip'));
        await tap(find.byTooltip('Add task'));
        await tester.enterText(find.byType(TextField), 'Kitchen');
        await tap(find.text('Open detailed editor'));
        final repeat = find.text('none').first;
        await scrollTo(repeat);
        await tap(repeat);
        await tap(find.text('daily').last);
        await scrollTo(find.text('Save task'));
        await tap(find.text('Save task'));
        await tap(find.byTooltip('Mark done'));
        expect(find.text('1 of 1 tasks completed'), findsOneWidget);
        day = day.add(const Duration(days: 1));
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpAndSettle();
        await launch();
        expect(find.text('0 of 1 tasks completed'), findsOneWidget);
        await tap(find.text('View task'));
        await scrollTo(find.text('Edit task'));
        await tap(find.text('Edit task'));
        await tap(find.text('This and future'));
        await tester.enterText(
          find.byType(TextFormField).first,
          'Kitchen reset',
        );
        FocusManager.instance.primaryFocus?.unfocus();
        await tester.pumpAndSettle();
        await scrollTo(find.text('Save task'));
        await tap(find.text('Save task'));
        expect(find.text('Kitchen reset'), findsOneWidget);
        final rows = await repo.watchAll().first;
        final yesterday = rows.singleWhere((r) => r.localDate == '2026-11-30');
        expect(yesterday.draft.title, 'Kitchen');
        expect(yesterday.status, 'completed');
        expect(
          rows.singleWhere((r) => r.localDate == '2026-12-02').draft.title,
          'Kitchen reset',
        );
      } finally {
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpAndSettle();
        await db.close();
      }
    },
  );
}
