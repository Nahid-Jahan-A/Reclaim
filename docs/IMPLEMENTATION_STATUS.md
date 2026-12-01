# Implementation status

## M0 · 30 November 2026

- [x] Scaffold Android and iOS, pin the resolved dependency graph, configure baselines and CI.
- [x] Material 3 theme, five state-preserving navigation destinations, Riverpod injection and English localization scaffold.
- [x] Injectable calendar clock, DST gap/fold policy and typed error model.
- [x] Android Glance provider compiled, installed and registered.
- [x] Verified static widget picker entry, placement, rendering and tap-to-open on the Pixel 6 API 37 stock launcher. Physical OnePlus widget provider registration also verified.
- [ ] Build iOS and verify the WidgetKit target and App Group on macOS. Setup instructions are in PLATFORM_SETUP.md.
- [ ] Distribution identity, Family Controls approval and signed native testing remain pending.

M0 evidence: clean shell analysis, passing navigation and calendar tests, arm64 debug APK, successful cold launch on DISHARI K11 (Android 16/API 36). Android's appwidget service listed TodayWidgetReceiver after installation. The first build failed because Kotlin incremental cache paths crossed Windows drives. Disabling Kotlin incremental compilation fixed the build.

## M1 · Offline tasks and Today

- [x] Drift schema v1, foreign keys, seeded preferences/categories, persisted templates, independent occurrence snapshots and event history.
- [x] Skippable onboarding, optional first task, goals, typical workdays, arrival/quiet times, preferred intensity and persistent appearance.
- [x] Quick add, detailed editor, custom categories, priorities, essential/private titles, estimates, ordered steps, search, date filters and duplicate/archive/delete.
- [x] Date-only, anytime and floating timed tasks. Daily, weekly, selected weekdays, monthly, intervals and stop dates. Bounded generation and stable keys for moved occurrences.
- [x] Occurrence-only and future edits, start without timer, complete, reopen, skip, restore, undo, move overdue tasks to today and view history.
- [x] Today recommendations, recovery preference, collapsed overdue group, daily progress and neutral empty state.
- [x] Transactional notification/widget revision intents. Dispatch and retry belong to M2.
- [x] Local data reset, Android backup disabled, iOS private storage directory with backup exclusion configured. iOS behavior needs a signed device check.
- [x] Timed tasks can follow the device or use a searchable IANA timezone. Repository coverage includes recurring fixed-zone tasks across DST, device-local Today membership across midnight and moved floating occurrences after travel.
- [ ] Accessibility/golden coverage and localization of remaining English copy.
- [x] Optional task reminder time and a ten-minute snooze. Focus preferences and timed sessions await M3.

### Verification on 30 November 2026

- Formatter, Flutter analyzer and all 11 unit/repository/widget tests passed locally.
- E01 and E02 passed on the physical OnePlus 8T and previously on a Pixel 6 API 37 emulator. E01 rebuilds the app with a reopened file-backed database. E02 uses an injected clock, creates a daily series through the editor, completes today and edits tomorrow, then checks history and later occurrences. The first physical E02 run lost its save button during a keyboard transition. Dismissing the keyboard before scrolling fixed the test.
- A separate normal-APK check created and completed a task, force-stopped the Android process, then cold-launched Reclaim and observed the saved completed task and its 1 of 1 progress.
- `flutter build apk --debug` produced the regular application APK. Installed version 0.1.0 (build 1, min SDK 26, target SDK 36) on the physical OnePlus 8T KB2005 running Android 14/API 34. Android reported a successful cold launch and registered the widget provider.
- CI jobs are configured. Hosted CI, iOS and the API 26 baseline have not been run here.
- After integration testing, the regular application package was absent on the OnePlus. Reinstalled the normal APK and reverified its package path, version and cold launch. Pre-test phone data retention was not verified. Future device checks should use the OnePlus. The emulator has been closed.

### Live Android Today widget · 1 December 2026

The Android Glance widget uses a native method channel to store a revisioned, device-private projection of today's tasks. It adapts to launcher size and appearance, lists up to five tasks with open tasks first, and shows progress, scheduled times or estimates. Private titles are redacted before the snapshot leaves Flutter. Tapping a row opens the occurrence, the header opens Today, and the plus button opens the editor.

On the physical OnePlus 8T, the installed widget displayed two temporary tasks, including a completed row, and showed 1 of 2 done. The row opened its task with the app running and after process exit. The add button opened the editor. Removing both temporary tasks restored the empty state. All 14 local tests passed, Flutter analysis was clean, and the debug APK built and installed. Midnight rollover, reboot, and dark appearance have not been verified on the phone.

### Local task reminders · 1 December 2026

Quick Add, the optional first task and the detailed editor accept a separate reminder time. Drift schema v2 allocates a persistent notification ID for each occurrence with a reminder and stores snoozes. The existing notification revision triggers a comparison with platform requests after task changes. App startup and resume refresh the queue. The nearest 60 iOS or 120 Android reminders are queued from materialized tasks. Recurring series extend when Reclaim opens. Private tasks use a generic title, and quiet-hour reminders are silent.

Notification settings show permission status, a test button and optional Android exact-alarm access. Android uses inexact alarms when precise scheduling is unavailable. Automated coverage includes the v1 migration, Quick Add, fixed and floating reminders through a DST transition, alarm replacement, snooze, cancellation, queue caps and permission fallback. Physical delivery and tap-to-open are pending. ADB did not list the OnePlus during implementation. iOS compilation and delivery require macOS/Xcode and a device.

### Next milestone

Verify reminder delivery and tap-to-open on the OnePlus, check narrow layouts at 200% text scale, and add widget privacy and setup controls. Focus and Insights tabs identify their upcoming functionality. iOS still requires the WidgetKit target, shared App Group and signed testing on macOS.
