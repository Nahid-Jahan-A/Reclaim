import 'dart:io';

import 'package:drift/drift.dart';
import 'package:flutter/services.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:uuid/uuid.dart';
part 'database.g.dart';

@DriftDatabase(include: {'schema.drift'})
class AppDatabase extends _$AppDatabase {
  AppDatabase({QueryExecutor? executor})
    : super(
        executor ??
            driftDatabase(
              name: 'reclaim',
              native: Platform.isIOS
                  ? DriftNativeOptions(
                      databaseDirectory: () async =>
                          (await const MethodChannel('reclaim/storage')
                              .invokeMethod<String>('privateDirectory'))!,
                    )
                  : null,
            ),
      );
  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await seedDefaults();
    },
    onUpgrade: (m, from, to) async {
      if (from < 2) await m.createTable(notificationJobs);
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  Future<void> seedDefaults() async {
    await into(preferences)
        .insert(PreferencesCompanion.insert(id: const Value(1)));
    for (final name in ['Household', 'Work', 'Health', 'Personal', 'Other']) {
      await into(
        categories,
      ).insert(CategoriesCompanion.insert(id: const Uuid().v4(), name: name));
    }
  }
}
