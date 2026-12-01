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

On 1 December, the moved-occurrence timezone case passed in the repository tests. A future floating task now keeps its edited wall time after travel, even when its original recurrence date has passed. Its recurrence key, original due instant and event history are preserved. All 12 local tests passed. The OnePlus was unavailable for this change.

Fixed-zone scheduling and the live Android Today widget were also implemented on 1 December. The current checkout and installed OnePlus debug app include both. The widget shows up to five real tasks and daily progress. On the existing OnePlus launcher widget, two task rows, completion refresh, the add action, and opening a task after process exit were verified. Both temporary tasks were removed. All 14 local tests passed.

Task reminders are now implemented in the checkout. Quick Add, the editor and the optional onboarding task accept a reminder time. The app schedules local notifications, reconciles edits and cancellations, respects quiet hours and offers a ten-minute snooze. Android now compiles with SDK 37. The OnePlus was disconnected during this change, so the priority device check is to update its existing install, create a reminder, background the app, and verify delivery and tap-to-open. The iOS notification build and delivery still need macOS/Xcode and a device.

After the reminder device check, continue with narrow layouts at 200% text scale and widget settings. The iOS WidgetKit target still needs macOS and Xcode. Focus timers, routines, behavioral tools and screen-time features remain later milestones. The original transfer bundle predates these changes.

Suggested first message in the restored project:

> Read RESUME.md and docs/IMPLEMENTATION_STATUS.md. Continue the Flutter implementation from the first open M1 item in RECLAIM_IMPLEMENTATION_PLAN.md. Run the relevant tests and use my connected OnePlus for device verification.

A private Git remote is convenient for repeated moves between computers. No remote is configured at this checkpoint. The bundle is a one-time snapshot; make a new bundle after later commits if you continue transferring by file.
