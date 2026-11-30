# Resume Reclaim development

**Checkpoint · 30 November 2026.** The Flutter app runs on the physical OnePlus 8T (KB2005, Android 14). Use the connected phone for subsequent device checks. The user's latest device preference is physical hardware only.

## Restore on the home computer

Copy `Reclaim.bundle` to the home computer. It contains the committed Flutter project, lockfile, generated sources, this handoff and the Git history on `main`. With Git and Flutter 3.47.9 installed, run these commands from the directory containing the bundle.

```sh
git clone -b main Reclaim.bundle Reclaim
cd Reclaim
flutter doctor -v
flutter pub get --enforce-lockfile
flutter analyze
flutter test
flutter devices
```

Connect the OnePlus by USB, authorize this computer on the phone, then run `flutter run -d <OnePlus-device-id>`. To update the existing installation in place, the APK must be signed with the same debug key. Keep any signing-key transfer private. The bundle contains source code, not device data or signing keys.

The workspace also contains a separate, untracked `RECLAIM_KMP_IMPLEMENTATION_PLAN.md`. Copy that file alongside the bundle if you want the alternate plan at home. The current app follows `RECLAIM_IMPLEMENTATION_PLAN.md`.

## Current implementation

- M0 established the Flutter project, Riverpod injection, GoRouter navigation, light/dark themes, calendar utilities, CI and a static Android Glance widget.
- M1 has an offline path from onboarding through adding, editing, scheduling and completing tasks. Drift stores templates, occurrence snapshots, checklist state, preferences, durable effect revisions and events.
- On the physical OnePlus, E01 passed the onboarding, quick-add, completion and database-reopen flow. E02 passed creation of a daily series and editing future tasks while preserving completed history. The normal 0.1.0 debug app was installed and cold-launched again after the test run.
- The local analyzer, formatter, 11 unit/repository/widget tests, code regeneration checks and debug APK build passed. iOS requires macOS/Xcode. Detailed evidence and outstanding items are in [implementation status](docs/IMPLEMENTATION_STATUS.md).
- Main code areas are `lib/features/tasks`, `lib/features/settings`, `lib/core/database` and `lib/app`. The two device flows are in `integration_test/offline_plan_test.dart`.

## Continue from here

Start with the remaining M1 scheduling cases. Add a test for a moved, timed recurring occurrence when the device changes timezone. Preserve its original recurrence identity and historical UTC timestamps while recomputing its future floating due time. Finish fixed-zone support and check narrow layouts at 200% text scale. Then advance to M2 notifications and live widgets using the existing transactional effect revisions. Focus timers, routines, behavioral tools and screen-time features remain later milestones.

Suggested first message in the restored project:

> Read RESUME.md and docs/IMPLEMENTATION_STATUS.md. Continue the Flutter implementation from the first open M1 item in RECLAIM_IMPLEMENTATION_PLAN.md. Run the relevant tests and use my connected OnePlus for device verification.

A private Git remote is convenient for repeated moves between computers. No remote is configured at this checkpoint. The bundle is a one-time snapshot; make a new bundle after later commits if you continue transferring by file.
