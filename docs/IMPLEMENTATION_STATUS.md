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
- [ ] Finish fixed-zone scheduling, broader timezone-change coverage for modified exceptions, accessibility/golden coverage, and localization of remaining English copy.
- [ ] Reminder rules and snooze UI await M2 scheduling. Focus preferences and timed sessions await M3.

### Verification on 30 November 2026

- Formatter, Flutter analyzer and all 11 unit/repository/widget tests passed locally.
- E01 and E02 passed on the physical OnePlus 8T and previously on a Pixel 6 API 37 emulator. E01 rebuilds the app with a reopened file-backed database. E02 uses an injected clock, creates a daily series through the editor, completes today and edits tomorrow, then checks history and later occurrences. The first physical E02 run lost its save button during a keyboard transition. Dismissing the keyboard before scrolling fixed the test.
- A separate normal-APK check created and completed a task, force-stopped the Android process, then cold-launched Reclaim and observed the saved completed task and its 1 of 1 progress.
- `flutter build apk --debug` produced the regular application APK. Installed version 0.1.0 (build 1, min SDK 26, target SDK 36) on the physical OnePlus 8T KB2005 running Android 14/API 34. Android reported a successful cold launch and registered the widget provider.
- CI jobs are configured. Hosted CI, iOS and the API 26 baseline have not been run here.
- After integration testing, the regular application package was absent on the OnePlus. Reinstalled the normal APK and reverified its package path, version and cold launch. Pre-test phone data retention was not verified. Future device checks should use the OnePlus. The emulator has been closed.

### Next milestone

Close the remaining M1 coverage gaps before M2 notification scheduling and live home-screen widget snapshots. Focus and Insights tabs identify their upcoming functionality. The current Android widget is a static launcher entry. iOS still requires the WidgetKit target, shared App Group and signed testing on macOS.
