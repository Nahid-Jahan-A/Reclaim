# Reclaim — Kotlin Multiplatform implementation specification

**Version:** 2.0 (KMP edition) • 30 November 2026  
**Target:** Android and iOS phones • offline-first • single-user  
**Audience:** AI coding agents, Kotlin Multiplatform developers, native mobile developers, QA and product designers  
**Status:** implementation-ready product specification, not implemented or device-tested code  
**Working name:** Reclaim — *Take back control of your time.*

---

## 0. Instructions to the implementing AI agent

This is the complete, standalone product and engineering specification for Reclaim. It supersedes the earlier framework-specific plan. Build an actual runnable Android and iOS app, not static screens or a second planning document. MUST means required at the assigned milestone; SHOULD is the recommended default; MAY is optional. Follow section 18 and ship small, tested vertical slices.

1. Inspect repository, available SDKs and host OS. For a new project, use the official Kotlin Multiplatform wizard (https://kmp.jetbrains.com/) or IDE template: Android + iOS, shared Compose UI, no server or desktop target. Use developer-owned namespace and bundle IDs before distribution; `com.example.reclaim` is a development placeholder. If a repository exists, preserve unrelated work and review migrations before changing architecture. Do not overwrite working code.
2. Check JDK, Gradle, Kotlin, Android Gradle Plugin, Compose Multiplatform, Compose compiler, KSP, Android SDK, Xcode and available devices. Choose mutually compatible stable versions using official docs; record exact versions in `gradle/libs.versions.toml`, commit Gradle wrapper, verification/lock metadata where configured, and any resolved iOS package lockfiles. Avoid dynamic versions, unnecessary previews and guessed plugin coordinates. A newly generated template's module names and AGP integration can vary; adapt section 6 while preserving boundaries.
3. Create README, `docs/IMPLEMENTATION_STATUS.md`, `docs/DECISIONS.md`, `docs/PLATFORM_SETUP.md`. Record build commands, toolchain versions, native target setup, permissions, entitlement status, outstanding work and tests actually run. Implemented vs verified vs gated must remain distinct.
4. Implement milestones sequentially; run Gradle checks, formatting, tests and builds per slice. On macOS build the iOS app and widget extension with Xcode; test native integrations on physical devices. On a host without Xcode, proceed with common/Android work and record the exact iOS blocker. Never claim a native capability or build is verified without evidence.
5. Use real local persistence and production adapters; test fakes are only for tests or clearly labeled previews. Do not populate new installs with invented usage history. No dummy buttons for claimed features. No new backend, account, AI API, telemetry or subscription required. Request permissions only in context. Do not bypass OS restrictions or store rules.
6. When a capability is absent, provide the documented fallback and status. In particular, iOS Family Controls distribution entitlements may require approval; they are not required for core tasks or widgets. Don't substitute mocks for working screen-time monitoring.
7. At each milestone report changed files, completed requirements, actual test/build results, known failures and next tasks. If the execution environment cannot finish a gate, leave the app buildable where possible and report the blocker; do not mark the gate passed.

### Selected implementation defaults

Kotlin Multiplatform + Compose Multiplatform, Material 3 and custom design tokens, Kotlin coroutines/StateFlow, lifecycle ViewModel, Koin, Room KMP with bundled SQLite, Kotlin serialization, Kotlin time/datetime, multiplatform Navigation Compose, native Android Glance and iOS WidgetKit. Offline-first with no server. Use native AlarmManager/NotificationManager and UserNotifications. Android API 26 and iOS 16 are proposed minimums; raise only when verified dependencies require it. Interactive iOS widgets are an optional iOS 17+ enhancement. Use store-required target SDKs at actual release. English initially; localizable resources and system timezone. Start with a small module graph, not one module per feature. Shared UI is the default; native screens are used for system pickers/reports and extensions. These are engineering choices, not benchmark claims.

## 1. Product vision

### 1.1 Problem and target user

A person can function effectively at work or around others but struggles to initiate ordinary tasks at home, particularly when alone or after a tiring workday. They may spend longer than intended on a phone, postpone cooking or cleaning, feel guilty, and find it difficult to stop scrolling or other automatic behaviors. External structure and accountability can help them take action. Reclaim is intended to supply a gentle, temporary structure and support independent self-regulation over time, without diagnosing the user.

### 1.2 Desired outcome

- Make the next useful action obvious and easy to start, even with low energy.
- Make household care, meals, sleep, and intentional rest part of a realistic routine.
- Help users notice and interrupt unwanted distraction and impulses, without moralizing.
- Provide timely reminders and glanceable home-screen widgets so users do not need to keep opening the app.
- Gradually reduce reliance on prompts, not maximize app engagement.

### 1.3 Product principles

- Action over waiting for motivation; two minutes counts as meaningful effort.
- Consistency over perfection; no punishment, lost streaks, or shame-based scoring.
- Rest is a valid goal, not a reward that must be earned. Let users take breaks before chores if needed.
- Choice over coercion: easy overrides, flexible tasks and revocable permissions.
- Privacy by default: personal notes and impulse-management logs remain local and never appear on widgets or lock screens by default.
- The product is a general wellbeing aid, not a medical device, therapist, ADHD diagnosis, or treatment for addiction. Never make such claims or imply that masturbation is inherently unhealthy.

### 1.4 Non-goals for initial release

Social feeds, leaderboards, advertising, gamified engagement loops, mandatory accounts, cloud sync, parental surveillance, remote device control, always-on monitoring, AI-generated medical advice, blocking essential/emergency apps, or guaranteed prevention of behavior. No automatic location tracking in v1. No exact real-time cross-platform device monitoring promises.

## 2. Scope and priorities

| ID | Capability | Milestone | Release requirement |
|---|---|---|---|
| F01 | Onboarding, theme, preferences, permissions education | M1 | MUST |
| F02 | Task CRUD, subtasks, categories, recurrence, occurrence history | M1 | MUST |
| F03 | Local reminders, actions, snooze, quiet hours | M2 | MUST |
| F04 | Today dashboard and next-action prioritization | M1 | MUST |
| F05 | Home-screen widgets (Android + iOS), deep links | M2 | MUST |
| F06 | Guided task start, two-minute option, focus sessions | M3 | MUST |
| F07 | Routine builder, Home Mode, reusable templates | M3 | MUST |
| F08 | Intentional rest, bedtime, recovery/balanced/productive modes | M3 | MUST |
| F09 | Rescue Mode, accountability prompts and deterministic coaching | M4 | MUST |
| F10 | Pause-and-choose impulse management and optional reflection | M4 | MUST |
| F11 | Insights, daily check-ins and weekly review | M4 | MUST |
| F12 | Android usage statistics / limits and screen-free reminders | M5 | MUST where permission and APIs permit |
| F13 | iOS Screen Time selection, reporting, limits/shields | M5 | Conditional on entitlement and OS capability |
| F14 | Android hard blocking | M6+ | Optional, gated by feasibility/policy; not promised |
| F15 | Direct interactive widget completion | M6 | SHOULD where safely supported; deep-link fallback mandatory |
| F16 | Data export/delete, accessibility, release readiness | M1–M6 | MUST |
| F17 | Location-triggered Home Mode, optional sync, accountability partner, AI coach | Future | MAY |

M1+M2 is the first useful MVP; widgets are part of that MVP, not a late extra. M3–M4 deliver the distinctive behavioral functionality. M5 is a native capability milestone, not a blocker for using the rest of the product. M6 hardens release readiness and adds carefully gated enhancements.

## 3. UX design system

### 3.1 Visual direction

Calm, clean, warm, modern and utilitarian. Prefer one dominant action per screen, low information density, flat cards with subtle borders, no attention-grabbing motion, no scrolling feed. Use Material 3 and platform-aware date/time pickers, navigation behavior and permissions. Do not reproduce iOS controls that conflict with platform guidance.

| Token | Light | Dark |
|---|---|---|
| Background | `#F6F8F5` | `#101714` |
| Surface | `#FFFFFF` | `#19231F` |
| Surface variant | `#E8EFEA` | `#25332D` |
| Primary | `#246D58` | `#8AD5B5` |
| On primary | `#FFFFFF` | `#103829` |
| Text | `#172B24` | `#E8F2EC` |
| Secondary text | `#50665C` | `#ADC2B7` |
| Border | `#D6E2D9` | `#3A4D43` |
| Attention | `#95620F` | `#EBC075` |
| Error | `#A63838` | `#FFB4AB` |

Use semantic color roles, not raw colors in feature widgets. Verify actual foreground/background contrast (WCAG AA as target). Never communicate state by color alone. Typography: system sans-serif; optional bundled, licensed font only if needed. Display 28–32sp, page title 24sp, section 18–20sp, body 14–16sp, labels 12–14sp; adapt to system text scaling. Use 4/8/12/16/20/24/32 spacing, 12–20dp radii, minimum 48dp touch targets. Use accessible icons with labels for non-obvious actions. Dark mode follows OS by default, user can override.

### 3.2 Components

Create reusable `ReclaimScaffold`, `SectionHeader`, `PrimaryActionCard`, `TaskTile`, `StatusChip`, `EmptyState`, `ErrorState`, `PermissionCard`, `ProgressSummary`, `DurationPicker`, `FocusTimerView`, `RoutineStepTile`, `RestCard`, `PrivacyNotice`, `AdaptiveBottomSheet`, and native-matched widget color tokens. Support loading, data, empty, disabled, error and permission-denied states. Avoid shimmer on frequently visited screens; use short, reduced-motion-friendly transitions. All buttons need handlers.

### 3.3 Navigation and screen map

Use stable multiplatform Navigation Compose with typed serializable destinations and a root NavHost; preserve tab state with saveState/restoreState and launchSingleTop or equivalent verified APIs. Avoid duplicating navigation in the Swift shell. Five bottom destinations: Today, Tasks, Focus, Insights, Settings. On larger layouts, use a navigation rail if appropriate. FAB for adding a task on Today/Tasks only; primary CTA remains visible when keyboard is closed.

| Route | Screen / behavior |
|---|---|
| `/onboarding` | 3–4 skippable steps, no forced permissions |
| `/today` | Daily summary, next action, routine entry, planned rest, remaining tasks |
| `/tasks` | Today/upcoming/all, search/filter, overdue, completed |
| `/tasks/new` | Task editor |
| `/tasks/:taskId/edit` | Edit task or series; choose scope |
| `/occurrences/:id` | Task details, subtasks, start/complete/snooze |
| `/focus` | Focus, rest, Home Mode, Pause & Choose, Rescue |
| `/focus/session/:id` | Active or historical session |
| `/routines` | Manage reusable routines |
| `/routines/:id/edit` | Edit steps and schedule |
| `/routines/run/:id` | Active routine execution |
| `/rest` | Rest timer, bedtime planning |
| `/pause` | Private urge-delay tool |
| `/rescue` | Generate a small plan from remaining day |
| `/insights` | Daily and weekly progress, reflections |
| `/screen-time` | Capability-aware device usage/report and limits |
| `/settings` | Preferences, notifications, permissions, data, about |
| `/settings/widgets` | Widget previews, privacy settings, add instructions |
| `/settings/privacy` | Export, delete, backup choice, private data settings |

Handle cold-start and warm-start navigation uniformly. Never open private content from a widget or notification by default. Unknown/deleted task ID routes safely to Today with a neutral message. Route registration must not depend on optional native entitlements.

### 3.4 Today screen wireframe (reference, not literal pixels)

```text
┌────────────────────────────────────┐
│ Monday, 30 November       [profile]│
│ Small steps. Better days.          │
│ [Balanced ▾]        [Check in]      │
│ [3 of 5 tasks]    [Rest: 15 min]   │
│ ┌────────────────────────────────┐ │
│ │ UP NEXT                        │ │
│ │ Clean the kitchen · 15 min     │ │
│ │ [Start]      [Just 2 minutes]   │ │
│ └────────────────────────────────┘ │
│ [Home Mode] [Rescue] [Pause]        │
│ Today                     [See all]│
│ ☑ Make the bed            07:00    │
│ ○ Clean the kitchen       19:00    │
│ ○ Prepare dinner          19:30    │
│ Next break: 20:00       [Rest now] │
│                            [+]     │
│ Today  Tasks  Focus Insights  ⚙    │
└────────────────────────────────────┘
```

No upcoming tasks: show “Nothing scheduled right now. Rest or add a small task.” Do not show a fake screen-time number before authorization. If a focus/rest session is active, its resume card supersedes the normal next-action card. If data loading fails, keep previous safe data if available and show retry.

## 4. Detailed feature requirements

### 4.1 Onboarding and setup (F01)

- First page: value proposition, local privacy, skip. Second: choose goals (household routines, intentional phone use, task initiation, rest, optional impulse management). Third: choose typical workdays, arrival-home time, sleep/quiet hours, preferred intensity; defaults work without answers. Fourth: optional first task/template and notification permission request with a rationale.
- Provide a manually activated Home Mode and widget setup guide. Offer usage access only when the user visits Screen Time. Optional permissions must never prevent task creation.
- Default: balanced mode, 22:00–07:00 quiet hours (editable), 10-minute snooze, 2-minute tiny start, no exact alarm request until justified, no private logging unless opted in. Onboarding settings can all be changed later.

### 4.2 Task creation and management (F02)

Task editor fields: title (required, trimmed, max 120 chars); description (optional, max 2000); category (Household, Work, Health, Personal, Other or custom); priority (low, normal, high); essential flag; estimated duration (1–720 minutes, default 15); tiny-start duration (1–10 min, default 2, not greater than estimate); due date/time or anytime/unscheduled; repeat; reminders; ordered subtasks; optional private-title flag; optional preferred focus behavior. A time is optional; a due date without time is a date-only commitment, not a midnight notification.

- Create/edit/delete/archive/duplicate; reorder subtasks; mark complete or reopen. Confirm destructive actions; support undo for reversible transitions. Filter and search locally. Archived tasks stay in history. Deleting a series cancels future reminders and preserves historical occurrences unless user explicitly deletes history.
- Recurrence v1: none, daily, selected weekdays, weekly, monthly (clamp missing day to last valid calendar day), interval N days/weeks/months, optional end date. All-day, scheduled and floating tasks are distinct. No RRULE import required; validate JSON recurrence shape.
- Separate template from occurrence. Snapshot title, estimate, tiny duration, priority, essential flag, subtasks and original due time per occurrence. Each occurrence has independent completion/subtask state. Editing a recurring task offers “this occurrence” vs “this and future”; historical occurrences must not change. No retrospective generation of endless missed repeats.
- Overdue occurrences remain available, but reminders expire after their valid window. Offer move to today, skip occurrence, or reschedule. Do not silently mark complete. Skips are neutral and recorded. Rescheduling a single occurrence preserves its original recurrence identity.
- Quick-add supports title only; default date today with no time; save immediately. Provide detailed editor separately. Form validates recurrence, reminder and due inputs before persistence. If duration is tiny, suggest a reasonable value but do not force completion.

### 4.3 Occurrence state machine

```mermaid
stateDiagram-v2
  [*] --> pending
  pending --> inProgress: start / tiny start
  pending --> completed: mark done
  pending --> skipped: skip
  inProgress --> pending: stop / return to list
  inProgress --> completed: mark done
  inProgress --> skipped: skip
  completed --> pending: reopen
  skipped --> pending: restore
```

Snooze and overdue are NOT terminal statuses. Snooze updates reminder scheduling only; overdue is derived from due time/date and state. Completing a focus timer does not automatically complete a task. `firstStartedAt` records initial start and is immutable for metric purposes unless the occurrence is deleted. A reopened task clears current `completedAt` but retains event history. Completion updates task state, event history, notification cancellation intent, widget projection invalidation and analytics inputs via a committed transaction plus durable effect reconciliation (section 9).

### 4.4 Today and next action (F04)

Show today's tasks, overdue items in a separate collapsed group, daily progress, active session, planned rest, Home Mode, and small action shortcuts. Choose next task deterministically: due/overdue essential tasks first; then tasks scheduled now or overdue; then other today essential/high-priority tasks; then other today tasks; within a group sort by due time, priority, creation time and ID. Exclude skipped/completed, tasks outside current day unless overdue, and snoozed tasks until snooze expires from automatic recommendations (still visible). Do not pull future tasks forward by default. In recovery mode prefer essential tasks; if none, suggest rest or an optional tiny action. If a planned break is due, explicitly offer rest rather than hiding it. The user can always choose another task.

Daily progress = completed occurrences / (pending + inProgress + completed occurrences scheduled for selected local date), excluding skipped; all-day tasks count. Display skipped count separately. If denominator 0 show “No tasks planned,” not 0% failure. Do not use an all-or-nothing streak.

### 4.5 Notifications (F03)

- Local, actionable, offline reminders for due tasks, routine start, rest, bedtime, focus/session end and optional coaching. Categories/channels: tasks, routines, rest, coaching, focus. Users can disable independently. Default coaching is low frequency; privacy-sensitive text is generic on lock screens.
- Task actions: Start, Tiny start, Snooze, Complete (platform support varies). Tap opens occurrence detail. For Start/Tiny start open app to confirmation/session as appropriate. For Complete background action use a validated idempotent handler only if reliable; otherwise open a confirmation route, never fake completion.
- Snooze default 10 min, options 5/10/15/30/60 min. Multiple snoozes may trigger a gentle in-app suggestion; no notification spam. If a task is late, provide reschedule/skip.
- Rest notifications may be explicitly scheduled by user or generated from a planned focus cycle. “Rest now” always available; don't lock rest behind completed chores.
- Quiet hours can cross midnight. By default suppress coaching and move or suppress reminders inside quiet hours according to category preference; explicit user-set alarms may bypass only if user enabled that category exception. Never bypass system DND/Focus policies. No reminder storms on resume. See detailed scheduling in section 10.

### 4.6 Guided execution and focus (F06)

Task detail offers Start full duration, Start tiny (2 min by default), Start without timer, Snooze, Mark done, Skip. Focus view is intentionally sparse: task title, one concrete next step, large timer, pause/resume/end, optional sound/haptic, screen-off instruction. Full and tiny sessions both support user marking task done, continuing, or returning later.

- Only one active timed session across focus/rest/urge-delay at once; if starting another, offer end or return to current session. A routine may orchestrate the active session; it is not a separate timer.
- Persist session immediately. Use UTC deadlines and stored remaining duration on pause; foreground ticker renders from deadline instead of decrementing counters. Timer continues when app backgrounded; completion is reconciled on return. Schedule local end notification where permitted. A force quit must not reset the session. No continuous background coroutine or process required.
- On expiry, mark session elapsed (not task completed), show “Done / Continue / Stop here.” If unattended, no auto-start of another session. Paused sessions cancel end reminder and resume sets new deadline. Handle device-clock changes by using monotonic time when available in process and wall-clock reconciliation after restart; never claim exact elapsed time across arbitrary clock changes.
- Session types: focus, tiny, rest, pauseChoose. Status: running, paused, elapsed, endedEarly, cancelled. Untimed focus can have nullable deadline and explicit end. Persist start/pause/end transitions with unique event IDs.

### 4.7 Routines and Home Mode (F07)

A routine is an ordered list of reusable steps. Each step: title, type (task reference, focus, rest, prompt), duration, optional existing task ID, tiny alternative, optional flag. Config: name, days, optional local start time, active/inactive, reminder policy. Templates: arrival home, morning reset, bedtime, weekend reset; editable, opt-in only.

Default arrival template (example): put phone down 1 min → freshen up 9 min → rest 15 min → kitchen reset 10 min → meal 25 min → intentional leisure. User may rearrange/skip/pause. Routine builder offers add/edit/reorder/remove, schedule, duplicate. Manual Home Mode button creates or resumes a run; no GPS required. Scheduled Home Mode sends a prompt, does not auto-start a timer.

A run snapshots all steps; step start/complete/skip recorded. If a step references an existing task, resolve eligible occurrence for current local date; if none, create a single occurrence only after explicit user action; don't duplicate scheduled tasks. Completion from a routine and task screen updates the same occurrence. Never mark an unrelated chore complete merely because time elapsed. If the user ends a routine, preserve finished steps and offer resume or discard remaining steps without penalty.

### 4.8 Rest and intensity (F08)

- Rest now, scheduled rest, optional focus-to-rest suggestions (default after 25 minutes focus, offer 5-minute break, adjustable), sleep routine and screen-free activities. Rest can be untimed. Sample activities: stretch, water, sit quietly, walk, eat, read, listen to music. Avoid medical claims.
- Recovery: show essentials and optional tiny tasks; balanced: ordinary plan; productive: user-chosen extra tasks. Modes affect recommendations, not permanently hide or delete tasks. Daily override expires on next local day; preferred baseline remains.
- If energy is low, offer recovery mode; never apply it without consent. Remind users to eat/rest without framing these as obligations earned by productivity.

### 4.9 Rescue Mode and accountability (F09)

When the user feels stuck or the day has not gone to plan, show “Start fresh from here.” Inputs: available minutes (default 15), energy (low/medium/high), optionally choose priority. Select at most three non-overlapping suggested actions including rest if low energy or break due. Prefer essential overdue/today tasks, use tiny versions where needed, reserve reasonable transition time. Preview total duration and allow reorder/edit/accept; do not reschedule without consent. Accepted rescue plan is a transient routine run with source references. If no tasks, suggest rest or a small reset without inventing obligations.

Virtual accountability: optional “Did you manage to start?” prompt after snooze/notification; answer Started, Try 2 minutes, Rest, Reschedule, Skip. Optional pre-recorded or device-generated simple timer cues, not fake real-person presence. Body-doubling audio is a future enhancement unless licensed/created and accessibility-tested.

### 4.10 Pause & Choose (F10)

A neutral, optional self-restraint tool, never required to log sexual behavior or any private detail. User opens a shortcut and chooses a delay (2/5/10/15 min, default 10). Optional generic trigger (bored, tired, stressed, lonely, habit, other, prefer not to say) and urge intensity (1–5 or skip). Display one suggested alternative activity; start a screen-off timer. At end: Continue delay, choose a small task, rest, or end. Optional after-intensity/reflection, no success/failure label. Privacy: no sensitive content in notifications/widgets, no explicit behavior labels by default, opt-in history, per-record delete and disable logging. No compulsory abstinence or claims of dopamine reset.

### 4.11 Check-ins, coaching and insights (F11)

Daily optional energy (1–5), mood (1–5), stress (1–5), optional private note. Skip any field. Weekly review: what helped, what was difficult, choose one adjustment. Rules in section 12 generate explainable suggestions. Show tasks planned/completed/skipped, median initiation delay, tiny starts, focus/rest minutes, routines completed and screen time where available. Present neutral trends, accessible chart labels and data coverage. No ranking people, scores of moral worth or diagnosis. Analytics definitions in section 13.

### 4.12 Screen-time control (F12/F13/F14)

- User chooses daily total or selected-app limits, optional threshold nudges and screen-free windows. Dashboard distinguishes device-wide, selected-app and in-app/manual measurements. Never label a partial measure as total device time.
- Explain permissions in context, show current authorization and supported capabilities, allow revocation. Provide manual screen-free timer, native Digital Wellbeing/Screen Time settings guidance and notification-based reminders without usage permission.
- Android M5: usage access statistics and best-effort periodic threshold checks; no guarantee of instant detection or continuous background monitoring. iOS M5: user-authorized selections, scheduled/threshold events, native report UI and optional shields where supported. More detail in section 11.
- Overrides: user can end a screen-free period immediately, snooze a nudge, disable a limit, or revoke authorization. Optional friction such as a short confirmation is acceptable; never block access to emergency, phone, authentication, health, essential navigation, Settings, or permission revocation. No bypass of OS controls, no hidden surveillance or content capture.

## 5. Home-screen widgets (F05, F15) — mandatory MVP feature

### 5.1 Product requirements

The widget is a first-class surface: users should see what matters and initiate an action without browsing the app. Support Android launcher widgets and iOS Home Screen widgets. No widget is installed automatically without user approval. No continuous widget refresh or live ticking assumption.

| Variant | Layout / content | Actions |
|---|---|---|
| Small / Next Step | Brand, next task (up to two lines), time or estimated duration, progress e.g. 2/5 | Open task or start confirmation; entire widget opens Today if no next task |
| Medium / Today | Daily progress, next action, up to three task rows, next rest if space | Open individual task, open Today, optional Home Mode shortcut |
| Large / Day Plan | Up to five tasks, progress, next rest, active session state, Home Mode / Rescue shortcuts | Deep links to corresponding actions |

Android: support resize-friendly approximate 2×2, 4×2 and 4×4 layouts; actual cells vary by launcher. iOS: `systemSmall`, `systemMedium`, `systemLarge` where supported; adapt to system appearance/tint and available size. Use separate configurations or responsive layouts. Lock Screen widgets and Live Activities are future enhancements, not required.

```text
 SMALL                           MEDIUM
 ┌──────────────────┐           ┌────────────────────────────────────┐
 │ Reclaim      2/5  │           │ Reclaim · Today             2 of 5 │
 │ NEXT STEP         │           │ Next: Clean kitchen       19:00    │
 │ Clean the kitchen │           │ ○ Prepare dinner           19:30    │
 │ 15 min · 7 PM     │           │ ○ Put clothes away         20:00    │
 │ [Start]           │           │ [Home Mode]         Rest at 20:30  │
 └──────────────────┘           └────────────────────────────────────┘
```

Empty: “No tasks planned” or “All planned tasks done”; offer Today. Active timer: show task/session label and end time or system-supported dynamic time text, not a refresh every second. When data is stale, use “Open Reclaim to refresh” and avoid misleading completion/progress. Private task title becomes “Personal task”; setting to hide all titles defaults ON if user enabled privacy mode. Do not show notes, energy/mood logs, usage-app names or urge details on any widget.

### 5.2 Native implementation

Widgets are native, not shared Compose composables. Reuse shared Kotlin task rules and snapshot serializer, not app screen rendering. Use a common `WidgetGateway` with Android and iOS adapters; no cross-platform widget wrapper dependency needed. Keep widget rendering independent of the UI process and tolerant of unavailable data.

**Android:** implement Jetpack Glance `GlanceAppWidget`, `GlanceAppWidgetReceiver`, provider XML, initial/preview layout, size definitions and manifest registration in the Android host module. Use Glance-specific components and responsive size buckets. Read the published snapshot from a single app-private atomic file or dedicated Preferences DataStore instance (default: atomic file; serialize writers). Renderer only reads; update via `updateAll(context)` or per instance. Use Glance `actionStartActivity` with explicit activity intent and validated URI; handle cold start and `onNewIntent`. Use immutable PendingIntents as applicable, distinct action identity, no exported arbitrary mutation endpoint. AppWidget receiver export settings follow system registration requirements; validate all incoming data. If Glance dependency compatibility blocks the chosen template, document and use RemoteViews only as a fallback.

**iOS:** create `ReclaimWidgets` Widget Extension target in Xcode; implement SwiftUI `Widget`/`TimelineProvider` and matching App Group capability for app and widget. Proposed ID `group.<owned.bundle.id>.shared`. Shared container atomic JSON file (e.g. `Library/Application Support/reclaim-widget-v1.json`) is preferred over direct DB access. Resolve container using `FileManager.containerURL(forSecurityApplicationGroupIdentifier:)`, write using atomic replacement, handle protection/locked device and missing group gracefully. The host Swift `WidgetReloader` calls `WidgetCenter.shared.reloadTimelines(ofKind:)`; inject it into Kotlin via a small native interface (or implement directly in iosMain if the selected SDK bindings support it). Use kind `ReclaimTodayWidget`; small `widgetURL`, medium/large `Link` where supported. Main SwiftUI app forwards `.onOpenURL` to the shared action queue; register the scheme in host Info.plist. No extension needs to load Compose or open the app-private Room DB for MVP. Test signing, App Group membership and widget bundle embedding separately.

**MVP actions:** open task, Today, Home Mode or other supported routes, then confirm any mutation in the app. Start routes may land on a ready-to-start screen; don't silently start twice. M6 direct completion on Android may use a Glance `ActionCallback` calling the same Kotlin use case/transaction with command ID, revision and validation; use bounded worker if appropriate. iOS 17+ App Intents direct actions are conditional: keep MVP deep links unless a tested single-source-of-truth path exists. Candidate: extract a UI-free shared core framework and use an extension-safe coordinated command store or shared Room DB in the App Group with explicit migrations, locking, effect reconciliation, notification cancellation, privacy and failure recovery. Do not move the entire database to a shared group merely to claim widget interactivity. An intent that only queues a command must display pending/open-app state, never falsely mark a task complete; app processes command idempotently. Do not assume the main app wakes on every intent or extension can run arbitrary app code. No direct check-off by editing the snapshot. Fallback remains deep link on older OS, stale actions, missing DB or unverified headless execution.

### 5.3 Snapshot contract and single source of truth

Room is authoritative for all app task state. `WidgetProjectionService` produces a small read-only JSON value written atomically under `reclaim.widget.snapshot.v1` to the Android atomic snapshot file / iOS App Group atomic snapshot file. Do not put sensitive records or database paths in the snapshot. Use camelCase field names, UTC ISO 8601 times and an explicit local date and timezone. `revision` increases monotonically in local DB; prevent older writers from overwriting newer snapshots by serializing projection effects.

```json
{
  "schemaVersion": 1,
  "revision": 18,
  "generatedAtUtc": "2026-11-30T12:00:00Z",
  "localDate": "2026-11-30",
  "timeZoneId": "Asia/Dhaka",
  "showTaskTitles": true,
  "completedCount": 2,
  "plannedCount": 5,
  "nextTask": {
    "occurrenceId": "example-occurrence-id",
    "title": "Clean the kitchen",
    "dueAtUtc": "2026-11-30T13:00:00Z",
    "estimatedMinutes": 15,
    "tinyMinutes": 2
  },
  "taskRows": [
    {"occurrenceId": "example-occurrence-id", "title": "Clean the kitchen", "status": "pending", "dueAtUtc": "2026-11-30T13:00:00Z"}
  ],
  "nextRestAtUtc": null,
  "activeSession": null,
  "homeModeAvailable": true
}
```

`nextTask`, `nextRestAtUtc`, `activeSession` nullable; `taskRows` <= 5; active session fields `id`, `kind`, `displayLabel`, `status`, `endAtUtc` (nullable). Always validate schema version and fields; malformed/missing data yields safe empty placeholder. Keep snapshot small (<16 KB target), no image rendering needed. Native code may derive whether stored date or session end is stale from current time; do not derive current completion counts from old data. Treat timezone mismatch as stale until app regenerates. When date rolls over and no fresh data exists, show neutral prompt rather than yesterday's tasks as today's. iOS timeline can schedule a new entry at midnight for the stale/next state; Android use best-effort system updates and refresh on app resume, don't promise exact midnight updates.

### 5.4 Refresh policy

Request refresh after task create/edit/delete/complete/skip/reopen, schedule or mode changes, routine start/end, session start/pause/end, privacy changes, onboarding, app foreground, date/timezone changes, and data deletion. Coalesce writes and refresh calls; if content hash unchanged, avoid unnecessary reload. iOS WidgetKit decides reload timing; provide sensible timeline entries for meaningful boundaries and system fallback. Android trigger Glance update after persistence and optionally lightweight scheduled updates; respect battery and launcher limits. Do not use minute-by-minute alarms or network polling just to keep a widget fresh.

MVP deep link examples (scheme must match platform registration): `reclaim://today`, `reclaim://task/<occurrenceId>?action=start`, `reclaim://task/<occurrenceId>?action=tiny`, `reclaim://home-mode`, `reclaim://rest`, `reclaim://rescue`, `reclaim://session/<id>`. Normalize to internal routes, validate IDs and allowed actions; links are untrusted input and must not contain private titles. All mutations require explicit confirmation or a separately authenticated/validated action path. Duplicate launches must not start duplicate timers. On app launch, wait for database migrations before routing.

### 5.5 Widget setup screen and acceptance criteria

Settings → Home-screen widgets shows visual previews, privacy toggle, refresh button, and device-specific instructions. Android can offer pin request if launcher supports it (OS confirmation); otherwise long-press Home Screen → Widgets → Reclaim → drag. iOS instruct long-press Home Screen → Edit/Add Widget (wording depends on OS) → Reclaim → choose size → Add Widget. Provide troubleshooting for missing data, app not opened, unsupported launcher, permission/installation. No screenshots of private task data.

Acceptance: widgets available in system picker on both platforms; small/medium/large layouts legible and resize/tint-safe; correct next task/progress after edit/completion and cold start; empty/stale and dark states; task tap opens correct route once; removed task link handled safely; privacy changes wipe titles and request refresh; no sensitive information in payload; no refresh storm. Test iOS on device and Android on at least a stock launcher and another launcher if available. Verify behavior with app killed and after device reboot; document OS-managed refresh delays, not as failures of data persistence.

## 6. Architecture and dependencies

### 6.1 Layers and module ownership

Use pragmatic feature-first Clean Architecture + MVVM/unidirectional data flow. Start with `:shared` (KMP library containing shared Compose UI and core) and `:androidApp` (Android application, native services/widgets); `iosApp` is an Xcode host, not a Gradle Android module. Follow the official generated template if it calls shared `composeApp`; choose names once and document them. Prefer a separate Android host plus KMP library to avoid coupling the Android application plugin to KMP as AGP evolves. Split a UI-free `:core` later only if extension reuse or build boundaries justify it.

- **Domain/commonMain:** pure Kotlin models, recurrence, scoring, state machines, repository and gateway contracts, typed errors; no Android, UIKit, Compose, Room or DI imports in pure domain.
- **Data/commonMain:** Room entities, DAOs, mappers, repository implementations, outbox and projection service, local settings, Kotlinx serialization. `Flow` is authoritative read model. Use platform DB builders in `androidMain`/`iosMain`.
- **Presentation/commonMain:** shared Compose Material 3 UI, multiplatform ViewModel/StateFlow, navigation, design tokens and resource strings. State is immutable; user events enter view model; UI renders state and consumes one-off navigation/message effects exactly once.
- **Platform adapters:** Android host owns alarms, notifications, usage permissions, launcher widgets, workers and receivers. iosMain owns compatible Foundation/UserNotifications adapters and shared entry point; Swift host/extension targets own Swift-only APIs, system views, widgets and Screen Time. `commonMain` sees interfaces and typed capability states only.

```mermaid
flowchart TD
  UI[Shared Compose UI] --> VM[ViewModel / StateFlow]
  VM --> UC[Domain use cases]
  UC --> RP[Repository interfaces]
  RP --> DB[Room KMP / bundled SQLite]
  UC --> FX[Transactional outbox + reconciler]
  FX --> NG[NotificationGateway]
  FX --> WG[WidgetGateway]
  UC --> DG[DeviceUsageGateway]
  NG --> AN[Android AlarmManager / NotificationManager]
  NG --> IN[iOS UserNotifications]
  WG --> AW[Android Glance / atomic snapshot]
  WG --> IW[iOS WidgetKit / App Group snapshot]
  DG --> AU[Android UsageStatsManager]
  DG --> SU[Swift Screen Time host and extensions]
```

Use Koin for application graph, with explicit constructor injection in domain. Define shared module factory plus Android/iOS bindings; Android Application creates one process graph, iOS host creates graph once before `MainViewController`. Register callbacks before showing UI; do not reinitialize DI on recomposition. For Android receivers/workers use process application graph, not an Activity or a second database singleton. Lifecycle-aware Flow collection (`collectAsStateWithLifecycle` where supported by resolved multiplatform lifecycle dependency); view models scoped to navigation destinations. `viewModelScope` for UI actions, application scope for durable effect reconciliation, structured concurrency and cancellation. Never swallow `CancellationException`. Use injected dispatchers where I/O APIs require them; avoid blocking main thread. Domain errors: validation, notFound, permissionDenied, unsupported, storage, conflict, platformFailure; use sealed result types. Do not turn denied usage into zero.

### 6.2 Dependencies and build configuration

Resolve stable compatible versions at M0; the table is the selected stack, not unverified pinned versions. Check KMP target support before adding libraries. Use Gradle Kotlin DSL + version catalog; Kotlin/Compose compiler plugins must match Kotlin, KSP/Room compatible, AGP/JDK/Xcode supported by template. Use `androidTarget` or newer KMP Android library plugin DSL as documented for resolved AGP; keep application plugin in Android host. Configure `iosArm64`, `iosSimulatorArm64` (optional `iosX64` only if needed and supported). Prefer template direct Xcode integration (`embedAndSignAppleFrameworkForXcode` if generated) over adding CocoaPods without need. Choose one framework integration route. Configure framework name e.g. `ReclaimShared` consistently with Swift imports. Enable necessary iOS target linking and resources per template.

| Library/tool | Role and source set |
|---|---|
| Kotlin Multiplatform, Compose Multiplatform Gradle plugins and Kotlin Compose compiler | Build shared library and UI |
| Compose runtime/foundation/material3/resources | commonMain UI, localizable resources |
| Multiplatform lifecycle/viewmodel-compose + navigation-compose | shared ViewModel, lifecycle and typed destinations; choose stable compatible coordinates from official docs |
| `kotlinx-coroutines-core`, `kotlinx-coroutines-test` | Flow, structured concurrency, deterministic tests; Android Main dispatcher support as required |
| `kotlinx-serialization-json` + Kotlin serialization plugin | versioned payloads, recurrence, settings and export |
| `kotlinx-datetime` + Kotlin time APIs | local calendar, timezone, Instant and duration; use compatible API versions, avoid duplicate Instant types |
| Room KMP + matching compiler/KSP plugin, `androidx.sqlite:sqlite-bundled` | common DB/DAO, generated implementations per target, bundled driver; use supported stable Room generation, do not mix Room generations |
| Koin core and compatible Compose/ViewModel integration | constructor injection + platform graph |
| Kotlin UUID API if stable in selected compiler; otherwise injected native generators | stable IDs as strings |
| DataStore Preferences (optional) | non-authoritative platform preferences only; authoritative product settings in Room, no duplicated source of truth |
| AndroidX Core, Activity Compose, Glance AppWidget, WorkManager | Android host; WorkManager only when needed, not exact alarms |
| SwiftUI, WidgetKit, AppIntents, UserNotifications, optional Family Controls/Device Activity/Managed Settings | native Apple targets; no unsupported pure Swift direct calls from common code |
| Kotlin test, Compose UI testing, AndroidX instrumentation, XCTest | shared tests, native and end-to-end validation |
| Native file exporter/document picker, biometric APIs, Keychain/Keystore if needed | explicit export and optional local access lock; not automatic DB encryption |
| Charts | lightweight shared Compose Canvas with accessible table/text equivalent; adopt chart library only after both targets build |

No mandatory networking libraries, HTTP client, Firebase, analytics or AI dependency. Ktor is a future option. Prefer constructor injection to service locators in domain. Apply lint/format tool such as ktlint or Spotless consistently; pin its version and document actual tasks. Use platform-specific source sets for Android-only dependencies; commonMain must build for iOS, not just Android.

### 6.3 Repository layout

```text
reclaim/
  shared/
    build.gradle.kts
    schemas/                         # committed Room schema exports
    src/commonMain/kotlin/<namespace>/
      app/{App,Bootstrap,Navigation}.kt
      core/{clock,ids,errors,di,designsystem,platform}/
      core/database/{entities,dao,migrations,AppDatabase}/
      core/{effects,notifications,widgetprojection}/
      features/{onboarding,today,tasks,routines,homemode,focus,rest}/
      features/{rescue,pausechoose,coaching,screentime,insights,settings,privacy}/
        # significant features: domain/, data/, presentation/
    src/commonMain/composeResources/values/strings.xml
    src/androidMain/kotlin/<namespace>/{database,platform}/
    src/iosMain/kotlin/<namespace>/{database,platform,MainViewController}.kt
    src/commonTest/kotlin/            # pure rules and view model tests
    src/androidHostTest/              # or template equivalent
    src/iosTest/                      # simulator/native tests on macOS
  androidApp/
    build.gradle.kts
    src/main/AndroidManifest.xml
    src/main/kotlin/<namespace>/
      ReclaimApplication.kt
      MainActivity.kt
      di/AndroidBindings.kt
      notifications/{AlarmScheduler,ReminderReceiver,BootReceiver}.kt
      widgets/{ReclaimWidget,ReclaimWidgetReceiver,SnapshotReader}.kt
      usage/{UsageGateway,UsageQueryEngine}.kt
      workers/UsageCheckWorker.kt
    src/main/res/{xml,drawable,values}/
    src/androidTest/                  # device integration tests
  iosApp/
    iosApp.xcodeproj/                 # or template workspace
    Reclaim/{ReclaimApp,ContentView,AppDelegate,NativeServices}.swift
    Reclaim/ScreenTime/{ScreenTimeService,PickerHost,ReportHost}.swift
    ReclaimWidgets/{ReclaimWidget,TimelineProvider,WidgetSnapshot}.swift
    DeviceActivityMonitorExtension/  # M5 conditional
    DeviceActivityReportExtension/   # M5 conditional
    ShieldConfigurationExtension/    # conditional custom shield
    ShieldActionExtension/           # conditional custom action
    ReclaimTests/
  gradle/libs.versions.toml
  gradle/wrapper/
  gradlew
  gradlew.bat
  build.gradle.kts
  settings.gradle.kts
  docs/{IMPLEMENTATION_STATUS,DECISIONS,PLATFORM_SETUP}.md
  README.md
```

Xcode targets, entitlements and build phases must be configured, not just folders created. The host includes the shared framework; the MVP WidgetKit extension is small and self-contained, no shared Compose framework. Native Swift target names and test source sets may differ by template. Commit configuration/schema exports, not signing certificates, local.properties, private exports or generated build directories.

### 6.4 Application state, navigation and iOS interop

Root navigation loads only after bootstrap success. Use a typed serializable route class per destination; route parser normalizes `reclaim://` links into a sealed `AppAction`, queues until DB and navigation ready, deduplicates intent IDs, validates target and consumes once. `MainActivity` handles initial intent and `onNewIntent`; Swift app handles `onOpenURL` and UN notification response delegate; both send to the same common parser. No untrusted URI executes a mutation. Preserve tab back stacks; support system back, iOS safe areas, keyboard and touch/accessibility. UI state uses `StateFlow<ScreenState>` with Loading/Data/Empty/Error or an equivalent explicit state; pending actions disable only affected controls. Compose previews use explicit demo fixtures.

Use exported Kotlin `MainViewController(...) : UIViewController` built with `ComposeUIViewController`; SwiftUI host wraps using UIViewControllerRepresentable. For Swift-only services define an exported Kotlin interface with simple DTO/primitive JSON strings, result codes and completion callbacks, implemented by Swift and passed at bootstrap. Avoid exposing generic Flow or complex suspend signatures as a required Swift ABI; callback adapters in iosMain convert with cancellation-aware suspend wrappers. Follow the generated Objective-C-compatible framework header and verify imports. Swift invokes completion exactly once; bridge UI methods on main actor, heavy work off UI thread where appropriate. SwiftUI system screens can be presented from an injected host or embedded via UIKitViewController factory with UIHostingController. Do not attempt to call Swift-only FamilyControls APIs through unsupported Kotlin/Native bindings. Build a minimal picker/report interop spike early, entitlement gated. Use platform capability interfaces instead of scattering `expect/actual` through UI.

## 7. Domain model and database (Room KMP / SQLite)

Use UUID strings as stable IDs except numeric notification IDs and singleton settings. Store instants as UTC epoch milliseconds (`INTEGER`/Kotlin Long), date-only fields as ISO `YYYY-MM-DD`, local times as minute 0–1439, zones as IANA IDs. Duration columns explicitly use seconds or minutes. All mutable entities include created/updated timestamps; validate in Kotlin and use foreign keys/unique indexes. `@Entity`, `@Dao`, `@Database(exportSchema = true)`, supported KSP per target and Room schema export directory. Use `@ConstructedBy` + generated `RoomDatabaseConstructor` if required by selected Room generation, not manually generated actuals. Resolve stable Room docs rather than copying mismatched Room 2/3 examples.

Build DB in common via a platform-created `RoomDatabase.Builder`, `BundledSQLiteDriver`, supported coroutine context and migrations. Android app-private database path; iOS app-private Application Support path (create directory; apply privacy/backup configuration). One app-process DB instance, not created per screen or widget. Use suspend DAO writes, Flow observable queries, Room KMP-supported transaction API (e.g. writer connection + transaction APIs for selected generation); do not assume every Android-only Room method exists in common. Explicit stable string enum mappings and type converters only where justified, versioned JSON for complex configs. Export v1 schema and add migration tests for each version; never use destructive migration for user data. Implement SQL CHECK/partial index constraints only where Room schema validation permits; otherwise enforce in transactional repositories and test concurrent writes. Room generated schema must match actual DB. Use injected `Clock`, `IdGenerator`, database factory and temporary file/in-memory tests on supported target; test persistence across close/reopen and crash recovery.

### 7.1 Schema blueprint

`?` denotes nullable; PK/FK/UQ indicate constraints. Use snake_case column names. Add indexes listed below. Tables may be split into files but share one DB.

| Table | Fields / constraints |
|---|---|
| `categories` | `id PK`, `name`, `color_key?`, `sort_order`, `archived_at?`; unique active name case-insensitive via validation/index |
| `tasks` | `id PK`, `category_id FK?`, `title`, `description?`, `priority`, `is_essential`, `is_private`, `estimate_minutes`, `tiny_minutes`, `focus_preference`, `schedule_kind` (unscheduled/dateOnly/timed), `anchor_local_date?`, `local_minute?`, `time_zone_policy` (floating/fixed), `fixed_zone_id?`, `recurrence_json?`, `archived_at?`, timestamps |
| `subtask_templates` | `id PK`, `task_id FK`, `title`, `sort_order`, timestamps |
| `task_occurrences` | `id PK`, `task_id FK`, `recurrence_key`, `scheduled_local_date?`, `due_at_utc?`, `local_minute?`, `zone_id?`, `original_local_date?`, `original_due_at_utc?`, `status`, `title_snapshot`, `category_snapshot?`, `priority_snapshot`, `essential_snapshot`, `private_snapshot`, `estimate_minutes_snapshot`, `tiny_minutes_snapshot`, `first_started_at?`, `completed_at?`, `skipped_at?`, `snoozed_until?`, timestamps, UQ(`task_id`,`recurrence_key`) |
| `occurrence_subtasks` | `id PK`, `occurrence_id FK`, `template_id?`, `title`, `sort_order`, `completed_at?`, timestamps |
| `task_events` | `id PK`, `occurrence_id FK`, `kind` (created/started/snoozed/completed/reopened/skipped/rescheduled/restored), `at_utc`, `source` (app/notification/widget/routine), `command_id? UQ`, `payload_json?` (no sensitive text) |
| `reminder_rules` | `id PK`, `owner_type` (task/routine/restPlan), `owner_id`, `kind` (offset/localTime), `offset_minutes?`, `local_minute?`, `enabled`, timestamps; validate polymorphic owner in repository |
| `notification_jobs` | `id PK`, `platform_id INTEGER UQ`, `dedupe_key UQ`, `owner_type`, `owner_id`, `kind`, `fire_at_utc`, `expires_at_utc?`, `payload_version`, `state` (desired/scheduled/cancelRequested/cancelled/expired/error), `revision`, `last_error_code?`, timestamps |
| `routines` | `id PK`, `name`, `kind` (home/morning/bedtime/custom), `days_mask`, `local_minute?`, `is_enabled`, `is_private`, timestamps |
| `routine_steps` | `id PK`, `routine_id FK`, `sort_order`, `kind`, `title`, `duration_seconds?`, `task_id FK?`, `tiny_minutes?`, `is_optional`, timestamps |
| `routine_runs` | `id PK`, `routine_id FK?`, `source` (manual/scheduled/rescue), `title_snapshot`, `status` (active/paused/completed/endedEarly), `started_at`, `ended_at?`, timestamps |
| `routine_run_steps` | `id PK`, `run_id FK`, `step_id?`, `occurrence_id FK?`, `sort_order`, `title_snapshot`, `kind`, `duration_seconds?`, `status`, `started_at?`, `ended_at?`, timestamps |
| `sessions` | `id PK`, `kind` (focus/tiny/rest/pauseChoose), `occurrence_id FK?`, `run_step_id FK?`, `status`, `planned_seconds?`, `started_at`, `deadline_at?`, `remaining_seconds?`, `accumulated_active_seconds`, `last_resumed_at?`, `ended_at?`, timestamps |
| `session_events` | `id PK`, `session_id FK`, `kind`, `at_utc`, `command_id? UQ` |
| `rest_plans` | `id PK`, `name`, `days_mask`, `local_minute`, `duration_seconds?`, `enabled`, timestamps |
| `daily_checkins` | `local_date PK`, `zone_id`, `energy?`, `mood?`, `stress?`, `private_note?`, timestamps |
| `pause_reflections` | `id PK`, `session_id FK?`, `trigger?`, `before_intensity?`, `after_intensity?`, `private_note?`, `created_at`; only if opted in |
| `daily_mode_overrides` | `local_date PK`, `mode`, `updated_at` |
| `usage_daily` | `id PK`, `local_date`, `zone_id`, `source`, `scope` (device/selected/manual), `subject_key` (opaque or platform-safe ID), `seconds`, `coverage_start_utc?`, `coverage_end_utc?`, `is_partial`, `captured_at`, UQ(`local_date`,`zone_id`,`source`,`scope`,`subject_key`) |
| `app_limits` | `id PK`, `platform`, `scope`, `selection_ref?` (opaque native ref), `limit_seconds`, `days_mask`, `window_start_minute?`, `window_end_minute?`, `action` (nudge/shield), `enabled`, `last_applied_at?`, timestamps |
| `coaching_events` | `id PK`, `rule_id`, `context_key`, `shown_at`, `response?`, `responded_at?`; UQ rule/context as appropriate |
| `user_preferences` | `id PK` fixed 1, `onboarding_done`, `theme_mode`, `locale?`, `baseline_mode`, `quiet_start_minute`, `quiet_end_minute`, `quiet_enabled`, `default_snooze_minutes`, `default_tiny_minutes`, `default_focus_minutes`, `default_rest_minutes`, `notification_settings_json`, `home_schedule_json?`, `widget_show_titles`, `private_logging_enabled`, `biometric_lock_enabled`, `usage_retention_days`, `last_zone_id?`, timestamps |
| `effect_jobs` | `id PK`, `kind`, `dedupe_key UQ`, `requested_revision`, `applied_revision?`, `state`, `attempt_count`, `next_retry_at?`, `last_error_code?`, timestamps |
| `app_meta` | `key PK`, `value` (schema/projection revisions, last reconciliation, migration flags) |

Seed default categories and singleton settings only; no personal tasks unless chosen in onboarding. Add indexes on occurrences (`scheduled_local_date`, `status`, `due_at_utc`), events (`occurrence_id`, `at_utc`), jobs (`state`, `fire_at_utc`), sessions (`status`, `started_at`), routine steps (`routine_id`, `sort_order`), usage (`local_date`, `scope`), effect jobs (`state`, `next_retry_at`). Enforce at most one running/paused session and one active/paused routine with partial unique indexes or serialized DB transaction + test. Use FK restrict/archive for historical parent tasks, cascade on deliberate full deletion of child records; nullable links for deleted routine templates; explicit deletion transaction cancels side effects. Polymorphic owner references must be verified and cleaned up. If implementing recurrence edit via template revision table, document alternative while preserving history and unique occurrence identity.

### 7.2 Recurrence and time semantics

Default floating local-time tasks follow device timezone when traveling. Fixed-zone tasks remain bound to selected zone. Recurrence key identifies original logical occurrence: `YYYY-MM-DD` for scheduled recurring tasks (one occurrence per day per task in v1); `once` for non-recurring; preserve the key when individually moved. Generate at most 30 days of future occurrences plus today initially; extend horizon when app resumes or queries farther dates on demand. For missed dates, generate only relevant recent history from creation/last materialization policy, not thousands of records. Recompute future unmodified occurrences after series edit, retaining started/completed/skipped and explicitly modified exceptions; use `is_exception` or a separate override table if necessary. Never regenerate skipped occurrences. Deleting “this occurrence” records skip or tombstone. Unique key and transactions prevent duplicates after repeated reconciliation.

DST: construct dates using timezone-aware calendar arithmetic, not adding 24h to UTC instants. Nonexistent local time shifts to next valid minute; ambiguous repeated time chooses first occurrence (document/test). Date-only tasks remain date-only; if user adds reminder, use chosen local time. Quiet hours crossing midnight: for start > end, quiet if minute >= start OR minute < end; start == end means disabled unless explicit all-day silence option. Re-evaluate future floating schedules on zone change and schedule jobs using fresh device zone. Never rewrite historical event instants.

## 8. Use cases and application interfaces

Illustrative common Kotlin contracts; concrete domain types and result sealed classes belong in commonMain. Use injected clock with UTC instant, zone and local date; ID generator separate. Use typed expected errors or domain exceptions mapped at repository boundaries, never swallow coroutine cancellation. Streams observe DB; UI never calls DAOs or OS APIs directly.

```kotlin
interface TaskRepository {
    fun watchForDate(date: LocalDate): Flow<List<TaskOccurrence>>
    fun watchOverdue(): Flow<List<TaskOccurrence>>
    suspend fun getOccurrence(id: String): TaskOccurrence?
    suspend fun create(draft: TaskDraft): String
    suspend fun update(id: String, draft: TaskDraft, scope: EditScope)
    suspend fun transition(command: TaskCommand): CommandResult
    suspend fun materializeOccurrences(range: DateRange)
}
interface SessionRepository {
    fun watchActive(): Flow<Session?>
    suspend fun start(request: SessionRequest): Session
    suspend fun pause(id: String)
    suspend fun resume(id: String)
    suspend fun finish(id: String, reason: SessionEndReason)
    suspend fun reconcileExpired(nowUtcMillis: Long)
}
interface NotificationGateway {
    suspend fun capabilities(): NotificationCapabilities
    suspend fun requestPermission(): AuthorizationResult
    suspend fun pendingState(): PendingNotificationState
    suspend fun schedule(spec: NotificationSpec): ScheduleResult
    suspend fun cancel(platformId: Int)
}
interface WidgetGateway {
    suspend fun publish(snapshot: WidgetSnapshot)
    suspend fun requestRefresh()
    suspend fun clear()
}
interface DeviceUsageGateway {
    suspend fun capabilities(): UsageCapabilities
    suspend fun requestAccess(): AuthorizationResult
    suspend fun queryUsage(query: UsageQuery): UsageResult
    suspend fun selectApps(): SelectionResult
    suspend fun applyLimit(rule: LimitRule): LimitResult
    suspend fun removeLimit(id: String)
    suspend fun clearAllLimits()
    suspend fun showNativeReport(): NativePresentationResult
    suspend fun openSystemSettings()
}
```

`PendingNotificationState` distinguishes authoritative OS pending IDs from local best-effort registry/unknown; Android does not provide a general alarm enumeration API. Platform result types carry supported/denied/error rather than empty data. For UI-required permissions and pickers, a valid host is required; if none exists return `requiresForeground` rather than starting background UI.

Use cases: `CreateTask`, `EditTaskSeries`, `TransitionOccurrence`, `SnoozeOccurrence`, `ResolveNextAction`, `ReconcileCalendar`, `StartSession`, `PauseSession`, `FinishSession`, `StartRoutineRun`, `AdvanceRoutineStep`, `GenerateRescuePlan`, `EvaluateCoachingRules`, `BuildDailySummary`, `BuildWidgetProjection`, `ReconcileNotifications`, `DeleteAllData`, `ExportData`. Commands carry `commandId`, target ID, source, optional expected revision/state, and timestamp from injected clock. Validate current entity state transactionally. Repeat of same command returns existing result/no-op; stale incompatible transition returns conflict with safe UI.

### 8.1 Native bridge contract

No generic cross-language message channel is needed for Android. Android adapters implement common interfaces directly; iOS uses Kotlin/Native platform APIs when available and a thin Swift service interface for Swift-only frameworks, as in section 6.4. Proposed exported protocol methods: getCapabilities, requestAuthorization, openSettings, queryDailyUsage, pickSelection, applyLimit, removeLimit, clearAllLimits, getActiveLimits, showNativeUsageReport, reloadWidgets. Keep protocol small and versioned; use native DTO wrappers or JSON envelopes with `schemaVersion`, `requestId`, `status`, `code`, `payload`. Swift completion returns once; callbacks converted into suspend calls and late results ignored if cancelled. Don't expose arbitrary selectors or reflection. Compile a Swift implementation against generated framework header during M0. Swift-only entitlements and extension targets use separate configuration, not `expect/actual` illusions.

Capability flags: `canReadDeviceTotals`, `canReadSelectedUsage`, `canShowNativeReport`, `canReceiveThresholdEvents`, `canApplyShield`, `canBackgroundCheck`, `requiresEntitlement`, `authorizationStatus`. OS guards and error mapping on both sides. Unsupported gateway returns a typed unsupported result; no crash or fake numbers. Report presentation stays native. Sensitive identifiers and details never enter diagnostics, links or widget payload. Add contract fixture tests Kotlin/Swift for version and unknown enum handling.

## 9. Persistence, bootstrap and durable side effects

A database transaction cannot atomically update OS notifications or widgets. Use a transactional outbox-like effect system: inside each domain transaction update entities and insert/upsert effect job for `notifications.reconcile` and/or `widget.publish`, increment desired projection revision. After commit, an effect runner reads latest state and applies idempotent changes. Mark applied only if revision still current; retry with bounded backoff (e.g. 1s, 5s, 30s, then on next foreground); if permission denied, record state and retry on authorization change, not busy loop. Keep task completion even if side effects fail; inform user if notification scheduling failed, do not roll back chores. Recover pending jobs after crash. Serialize reconciliation and avoid overlapping reconcilers; share the process graph and database; coordinate any separate native process explicitly; any background handler must coordinate DB access and idempotency. In MVP use foreground route confirmation if headless mutation reliability is not proven.

Bootstrap order: initialize platform host and dependency graph → resolve timezone → open/migrate DB and seed settings → register native action callbacks and adapters → load pending deep-link/action → reconcile expired sessions/occurrences → reconcile effects and notifications → show onboarding or Today → process queued valid route. Do not block UI for long optional usage queries; show capability/loading states. On foreground, check timezone/day changes, permissions, pending effects, stale sessions and widget. On app pause persist active state; do not rely on lifecycle callbacks to save critical data that should already be committed.

## 10. Notification architecture and scheduling

Use native local notifications; `notification_jobs` is the desired schedule, not proof of OS delivery. Common use case derives specs and outbox; platform adapters project those specs. Payload: version, job ID, owner ID, logical action, command identity; no sensitive title/notes. Quiet settings, privacy copy, expiry and stable IDs are applied in common logic.

**Android:** create notification channels (tasks, focus, rest, coaching), contextual POST_NOTIFICATIONS permission on API 33+, `AlarmManager` one-shot wall-clock alarms with explicit immutable PendingIntent targeting `ReminderReceiver`. Default inexact alarms (including allowed idle behavior only when appropriate); optionally user-granted SCHEDULE_EXACT_ALARM if genuinely needed. Check `canScheduleExactAlarms`, catch revocation/security exceptions, fall back inexact and disclose. Do not declare USE_EXACT_ALARM without verified store eligibility. Use a stable ID and identity for cancellation/replacement; extras alone do not distinguish PendingIntents. Receiver validates the current persisted job, revision, expiry, privacy and permission before posting via NotificationManager. Keep receiver work bounded with goAsync or appropriate worker; don't rely on a long coroutine after receiver returns. A notification tap or action opens explicit route for MVP; safe direct snooze/complete may call shared idempotent use case if tested. Register boot/time/timezone reconciliation callbacks where permitted; after reboot reschedule from Room (credential-protected DB may not be available before unlock). Force-stop can prevent delivery until reopening. `WorkManager` is not an exact timer. AlarmManager does not expose a complete pending alarm list: maintain a local schedule registry and reconcile idempotently using stable identity, reschedule on boot/recovery, label status best effort; `getActiveNotifications` is delivered notifications, not scheduled alarms.

**iOS:** use `UNUserNotificationCenter` via iosMain native bindings or Swift adapter. Request contextual authorization, register task/rest/focus categories and actions before scheduling; use one-shot calendar triggers with correct timezone or interval trigger from the computed instant; preserve stable string identifier derived from persisted ID. Native delegate handles willPresent and response callbacks, including cold start; call completion promptly, queue validated action, foreground route fallback for unsupported headless mutation. Get pending requests via center API, cancel pending and remove delivered when appropriate. For session cancellation remove its request. Respect OS Focus/summary, permission revocation, pending budget and scheduling delays; no guarantee of exact alert timing or wake-up. Native Swift host registers delegate early; do not overwrite it during Compose recomposition.

**Both:** notification actions must never silently modify stale occurrences. If notification-only execution cannot access DB safely, open app and confirm action. Keep locks and private data out of notification preview; set platform privacy visibility as appropriate. Persist schedule state and support testing without permission. Avoid recurring OS alarms for complex recurrence; bounded rolling schedule plus foreground/reboot reconciliation is safer.

Scheduling algorithm:

1. Materialize eligible task/routine/rest occurrences for horizon. Derive desired future notification jobs (offsets, snoozes, planned rest, session end, explicit reminders); check category enablement, quiet hours, due/expiry and privacy text. For overdue reminders move only if user opted in; otherwise skip expired notifications. Coaching prompts have a daily cap and cooldown (default max 2/day; not counting explicit scheduled reminders).
2. Assign stable platform integer IDs via persisted allocation (positive 31-bit range, collision checked; never truncate UUID and assume unique). Dedupe key includes owner, occurrence, rule, job type and logical firing identity. Snooze replaces its prior active reminder. Session pause/finish cancels its end job.
3. Bound pending schedules: iOS conservative budget 60 total (verify current OS pending limits) (leave headroom for imminent session/snooze); Android use conservative cap e.g. 120. Sort by firing time, reserve a few priority slots for active session/near-term snoozes, queue nearest first. Use a 7-day initial scheduling window (extend only when safe) and deterministic reconciliation. A user who never reopens may exhaust the scheduled horizon; explain in settings; do not assume reliable background replenishment. OS repeating triggers can be considered for simple exact recurrence only if cancellation/quiet rules remain correct. Avoid generating multiple repeating triggers for dynamic tasks without occurrence mapping.
4. Compare desired IDs and revisions with iOS pending IDs or Android best-effort persisted registry. On uncertain Android state reapply idempotently with stable PendingIntent identities. Cancel stale IDs first; update changed schedules; schedule missing desired jobs; mark success/failure. Reconcile on app launch/resume, mutations, permissions and timezone change, supported reboot callbacks. Never flood notifications missed while device off. Do not label OS-pending as proof delivered. Capture last successful scheduling time and actionable error state.
5. Payload contains version, job ID, owner type/id and allowed action only, never private title/notes. Handle notification tap from cold/warm app, validate pending job and occurrence current status; stale completed job opens Today or detail without mutation. Dedupe duplicate callbacks. Completion/snooze must update DB before scheduling follow-up. Foreground notifications honor quiet settings.

Suggested notification copy: “Time for a small step.” / “Clean the kitchen — try two minutes.” / “Would you like a screen-free break?” / “Your planned rest is coming up.” Private default: “You have a personal reminder.” No shame wording. Provide notification test button, permission status, exact/inexact label if relevant, per-category sound and vibration settings, quiet hours and troubleshooting for battery restrictions without demanding broad exemptions.

## 11. Native screen-time and self-control integration

### 11.1 Android (M5)

Use Kotlin `UsageStatsManager`, user-granted usage access (`PACKAGE_USAGE_STATS` declared, navigate `Settings.ACTION_USAGE_ACCESS_SETTINGS`), check AppOps/actual availability on foreground. Usage access is a special settings grant, not ordinary runtime permission. Test on real devices and handle OEM differences, locked/unavailable data and permission revocation. Query `UsageEvents`/usage stats using calendar boundaries; define selected-app foreground duration carefully, clipping intervals to local day, reconstructing relevant preceding events where possible and avoiding overlap/double counting (multi-window, resumed activities, screen-off). If coverage incomplete, flag partial; do not infer zero when unavailable. If aggregating package durations, label aggregate foreground app time, not necessarily screen-on duration. Use only package visibility allowed by policy; no blanket `QUERY_ALL_PACKAGES` without clear necessity/eligibility. Provide selected app picker from available/launchable packages, with label/icon lookup where allowed; hide essential/system apps from blocking selection.

For best-effort thresholds, query on app resume and use WorkManager periodic work where reasonable; periodic work has minimum interval and is not guaranteed to run on time. Avoid constant polling, unjustified foreground services, overlays and AccessibilityService in M5. Do not claim detection of continuous scrolling, content, or precise threshold at the moment it happens. Local scheduled screen-free reminders work with no usage access. User can configure Android Digital Wellbeing app timers manually; guide them to Settings where supported.

Hard blocking M6+ is an optional research track. Android's general usage API does not prevent other apps from opening. If evaluating AccessibilityService or other restricted APIs, first complete platform/policy review and real-device feasibility assessment, document less intrusive alternatives, obtain informed consent and any required store declaration/approval, offer immediate disabling, and never collect accessibility content or bypass protections. Do not mark `isAccessibilityTool=true` unless genuinely eligible. If no compliant approach, ship nudges and native settings guidance. No device-owner/enterprise management or forced parental controls for this personal app.

### 11.2 iOS (M5, conditional)

Use Family Controls with individual authorization (`AuthorizationCenter` individual flow on supported versions), FamilyActivityPicker, opaque selection tokens, Managed Settings shields, Device Activity schedule/threshold callbacks and native DeviceActivityReport extension. User authorization can be revoked and is not the same as developer entitlement approval. Request Family Controls distribution capability for app and each applicable extension early. Verify provisioning profiles and signing. If entitlement denied/unavailable, keep rest of app and widgets functional; use manual timer and system Screen Time instructions, clearly mark unsupported. No private API or reading other apps' activity from shared Compose/Kotlin code directly.

Suggested design: store opaque selected tokens/native selections in an App Group shared by required entitled app targets, with appropriate protection; expose only a selection reference and status to shared Kotlin. Create bounded monitor schedules per enabled rule, with deterministic activity/event names, handle errors/OS constraints, clean up monitors on rule edits/removal and authorization loss. Device Activity Monitor extension updates named ManagedSettingsStore at interval start/end and supported threshold events; clear only Reclaim's own stores/limits, not system-wide settings. Use native shield UI with neutral message and user override route/clear mechanism where supported. Do not promise that an extension can launch the host app, freely send raw data, or always execute at exact times; verify every interaction and provide in-app disable access. Review available threshold behavior for selected OS version, including whether earlier usage is counted when starting monitoring. No raw app identifiers or website histories unless a separately approved capability and legitimate product need exist; not required here.

DeviceActivityReport extension runs in a privacy-protective sandbox. Render SwiftUI report in native view hosted/presented from Compose via SwiftUI/UIKit interop; do not assume its raw data can be exported into Room or the widget. Show in-app shared generic stats as unavailable where the OS does not expose data; use native report for usage. Device activity capabilities and data access differ across OS releases and entitlements; use capability flags and tests. If no numeric usage access for shared code, do not fabricate cross-platform chart parity. Usage results may not match built-in Screen Time totals due to scope/coverage.

### 11.3 Platform capability matrix

| Capability | Android | iOS |
|---|---|---|
| Offline tasks/routines/timers | Yes | Yes |
| Local notifications | Permission, inexact timing by default | Permission, OS-managed delivery and pending cap |
| Home-screen widgets | Glance/launcher; system-managed updates | WidgetKit/App Group; system-managed timelines |
| Tap widget action | Explicit app route | Widget URL/Link app route |
| Direct widget completion | Conditional background action | iOS 17+ App Intent, conditional implementation |
| Device usage | User grant; sampled/derived coverage | Native authorized reports; raw access restricted |
| Background threshold | Best effort periodic | Device Activity threshold callbacks where supported |
| App shielding | No general API; optional compliant research | ManagedSettings subject to entitlement/authorization |
| Manual focus/rest | Yes, no usage permission needed | Yes, no usage permission needed |

## 12. Behavioral coaching engine (deterministic, local)

Make coaching explainable and opt-out, not a black-box behavioral score. `CoachContext` contains daily task counts, recent snoozes, last check-in energy, active session, local time, preferences, optional usage coverage. Output `CoachSuggestion(ruleId, reasonCode, copyKey, actionType, targetId?, expiresAt, priority)`; never include sensitive notes or infer medical conditions. Evaluate on foreground, relevant event and weekly review; avoid background polling. Respect quiet hours, max 1 visible prominent suggestion at a time, max 2 unsolicited nudges/day, cooldown per rule and dismissal. Use configurable thresholds, not clinical cutoffs.

| Rule | Trigger (example default) | Suggested action |
|---|---|---|
| C01 tinyStart | Same occurrence snoozed >= 2 times today | Start 2 minutes or reschedule |
| C02 manageablePlan | >= 5 pending today and user reports overwhelmed/low energy | Choose 1–3 essentials / Rescue |
| C03 rest | Focus elapsed >= 25 min or planned rest due | Offer 5 min rest |
| C04 lowEnergy | Check-in energy <= 2/5 | Offer Recovery mode |
| C05 homeArrival | Scheduled home prompt or manual Home Mode | Begin editable arrival routine |
| C06 timeMismatch | Same series skipped/missed >= 3 of last 5 planned occurrences | Suggest different time; require confirmation |
| C07 screenLimit | Authorized current scoped usage >= chosen limit, sufficient coverage | Nudge or supported shield per explicit policy |
| C08 restart | No task action for >= 3 days and user returns | Neutral fresh-start prompt |
| C09 accomplishment | User completes a task after tiny start | Brief acknowledgment, no notification necessary |
| C10 bedtime | User-defined bedtime approaching | Offer screen-free wind-down |

Rule priority: active-session safety/explicit rest > user-configured scheduled prompt > immediate task assistance > weekly adjustments. No simultaneous contradictory actions. Do not infer that hours without app events are hours wasted. Always allow dismiss/disable; record minimal rule events for cooldown and analysis. Do not expose private behavior in notification copy. No automatic modification of schedules based on coaching.

## 13. Analytics definitions and insights UI

Calculate from local DB using user-selected local-day boundaries, with historical zone retained. Date range 7/30 days; show absolute values and trends only when comparable coverage. Chart data must have text equivalents, missing days gaps (not zero unless verified zero). No performance comparison between users.

| Metric | Definition |
|---|---|
| Planned | Occurrences assigned local date, including skipped for total count |
| Completed | Current completed occurrences assigned date (historical completion event can additionally power activity metrics) |
| Completion rate | Completed / (planned - skipped), denominator zero = not applicable |
| Tasks completed today (activity) | Distinct occurrences completed during local date using latest qualifying completion event; label separate from plan completion |
| Initiation delay | Median max(0, firstStartedAt - original/scheduled dueAt) for timed started occurrences, define due-time reference consistently; exclude date-only/untimed and missing start; show sample size |
| Snoozes | Count snooze events in date range |
| Tiny starts | Count sessions of kind tiny actually started |
| Focus/rest duration | Sum active session intervals clipped to range, excluding pause time, no double count; use session events, not planned duration |
| Routine completion | Completed runs / terminal runs (completed + endedEarly), also show steps completed; active runs excluded |
| Screen time | Platform/source/scope-specific measured duration, with partial flags; no iOS raw metric if unavailable |
| Check-ins | Self-reported optional ratings, not clinical scores |

Weekly screen: summary cards, task progress chart, focus/rest chart, screen time where available or native report link, routine consistency, optional reflection and one actionable suggestion. Trend vs previous comparable period; percentage change not shown for zero baseline. Do not use negative red for normal missed tasks. Avoid encouraging obsession with urge tracking; private pause data is not on main analytics by default.

## 14. Privacy, security and data lifecycle

- Local-first, no accounts, no advertising SDKs, no external analytics, no network calls by default. Use app-private storage; verify OS data protection and backup behavior. SQLite is not automatically application-level encrypted; do not describe it as such. Disable automatic cloud/device backup of sensitive databases/shared widget data by default using supported Android backup rules and iOS backup exclusion where applicable; explain tradeoff. Optional biometric app lock gates UI, not cryptographic protection. If offering encrypted database later, use a verified verified Room KMP-compatible encrypted SQLite driver/setup, hardware-backed key storage when available, migration and key-loss UX.
- Protect private notes, optional impulse logs and usage history. Generic notifications and widgets for private tasks; lock-screen visibility private; privacy settings redact titles from shared snapshot. OS notification history may retain already-delivered content; warn user when enabling detailed previews. Default screen-time retention 30 days, configurable. Store daily aggregates, not raw event stream, website content, screenshots, keystrokes or accessibility data.
- Export: user initiated JSON (versioned schema, export timestamp, timezone, tasks/occurrences/routines/preferences/session summaries), optional CSV for tasks/summary. Private data and usage history excluded by default, explicit separate include toggles and warning. Write temporary file in private cache, share through OS picker, cleanup on completion/best effort. No hidden upload. Import is future unless implemented with validation, preview and transactional rollback.
- Delete: per task/history, per reflection, clear usage history, or delete all data. Full reset cancels app-owned notification jobs, removes active app-owned shields/monitors, clears widget snapshot and requests refresh, deletes DB/personal files and secure keys, recreates default settings. If native cleanup fails, persist a non-sensitive reset intent and prompt retry/settings assistance; do not silently claim all restrictions removed. Delete pending and delivered app notifications where supported. No claim that external user-created exports are deleted. Revoke permissions via supported API or instructions to OS settings. Test deletion with widgets installed, sessions active and authorization revoked.
- Validate all inputs (deep links, widget payload, notifications, native events, import if added); limit length, schema/version, enum, allowed actions. Never log task titles/private notes/selection tokens. Use generic crash/error codes. No secrets in repository. Native extensions use least necessary entitlements. Release builds disable verbose logging; no debug/sample actions.
- Accessibility: TalkBack and VoiceOver labels, focus order, dynamic type, keyboard access where appropriate, sufficient contrast, reduced motion, no color-only state, meaningful announcements on task updates, chart text summaries. Keep countdown announcements infrequent. Private logging is always optional; user can disable prompts without losing main app functionality.

## 15. Error handling and edge-case matrix

| Scenario | Expected behavior |
|---|---|
| Notification permission denied | Tasks work, contextual enable instructions, no repeated permission nag |
| Exact alarm access denied/revoked | Fall back to inexact, reconcile scheduled jobs |
| Usage access denied/revoked | Show unavailable, stop sampling, preserve/delete old data per choice |
| Family Controls entitlement missing | Native feature disabled, manual mode and settings guidance work |
| Native monitor fails to apply shield | Return failure and explain; do not show active protection unless confirmed |
| Timer expires while app killed | End reminder if available; reconcile persisted deadline on next launch |
| Device reboot / battery optimization | DB intact, OS notifications reconciled on supported boot/next launch, widget safe stale state |
| Timezone/DST/clock change | Future floating schedules recalculated, historical instants preserved |
| Repeated widget/notification taps | Route dedupe; idempotent state transition, at most one active session |
| Widget snapshot missing/malformed/stale | Safe placeholder and open-app CTA |
| Task deleted while reminder pending | Cancel derived jobs; stale action never recreates task |
| Simultaneous task/step completion | Single occurrence transition, no duplicated metric |
| Recurring task edited after snooze | Reconcile only affected future jobs; history preserved |
| DB migration error | No destructive reset without explicit consent; actionable recovery |
| Disk full / DB write failure | Show save failed, no fake success, allow retry |
| User has no tasks or takes day off | Neutral empty state, rest available, no failure metric |
| App offline or no account | All core functions work; no login/network errors |
| Text scaling 200%, narrow display | Layout scrolls/adapts, no clipped essential actions |

## 16. Testing strategy

### 16.1 Unit and repository tests (required per milestone)

Use injected clock/zone/UUID and deterministic native fakes. Test task validation and transition table; recurrence daily/weekly/monthly including February/leap year, month-end, interval anchors, stop dates, edit exceptions and idempotent generation; DST gap/fold and timezone migration; next action ranking, recovery and empty plans; snooze and quiet-hours boundaries; session pause/resume/expiry/restart, exclusive active session; rescue plan fits time budget and doesn't mutate without accept; coach priority/cap/cooldown; analytics denominators/duration/coverage; permission and native error mapping. Room tests using supported in-memory or temporary file database for foreign keys, transactions, uniqueness, outbox recovery, history preservation and migration. Export/delete tests ensure private exclusions and cleanup.

### 16.2 Shared Compose UI tests

Test onboarding skip/denied permission; Today empty/data/loading/error; quick add/edit validation; occurrence completion and undo; task filters; focus/tiny/rest interaction; routine reordering; check-in skip; widget settings/privacy; capability denied/unavailable UI; dark theme, 200% text scaling, semantic labels, keyboard navigation where supported. Add selected golden tests for Today, task editor, focus and native widget preview at stable sizes; avoid brittle screenshot-only assertions.

### 16.3 Integration flows

| ID | Flow | Expected result |
|---|---|---|
| E01 | New install → skip permission → add chore → complete → restart | Data persists; no false reminders |
| E02 | Create recurring kitchen task → complete today's → next day → edit future series | Independent occurrences; correct future schedule; history unchanged |
| E03 | Schedule task → notification → snooze → complete → reconcile | Only intended pending reminders remain; no duplicate |
| E04 | Start tiny session → background/kill → relaunch after expiry | Correct session state; task not auto-completed |
| E05 | Home Mode → rest → skip optional step → finish kitchen | Ordered state saved; task linkage correct |
| E06 | Rescue low energy, 10 min | Small feasible plan, includes rest option; no changes until accepted |
| E07 | Pause & Choose → end → disable logging | No compulsory private records, no leakage |
| E08 | Add widget → open task → complete → widget update | Correct deep link and eventual refreshed snapshot |
| E09 | Reboot/clock/zone change → resume | Session and future schedule reconcile; no reminder storm |
| E10 | Grant/deny/revoke usage access | Capabilities accurate; fallback usable |
| E11 | iOS authorize/select/apply/remove limit (conditional) | Real native result; authorization revocation handled |
| E12 | Delete all data with active session/widget/limit | App state reset; app-owned side effects cleaned or explicit failure |

### 16.4 Native / real-device test matrix

Android: baseline API 26 (if supported by dependencies), Android 13+ notification permissions, current target/latest available; stock Pixel-like launcher and OEM device if possible; battery saver, reboot, permission grant/revoke, widget resize/refresh/cold start, timezone change. Test `UsageStatsManager` with controlled known app sessions and overlapping/missing events; compare only scoped measures, not assumed exact totals. iOS: baseline 16 if supported, 17+ interactive optional, latest available; physical signed device for Screen Time, widgets, App Groups, notifications; simulator for UI where applicable. Test light/dark/tinted appearance, pending scheduling cap, Focus/notification settings, widget reload delays and entitlement-gated builds. Document exact OS/device and results; simulator success is not proof of physical-device behavior.

## 17. Build, CI and engineering workflow

Record the actual generated modules, tasks and schemes in README. Example commands below assume `:shared` and `:androidApp`; task names vary by AGP/KMP/template. Discover tasks first rather than pretending all commands exist. JDK from template compatibility matrix. Android SDK installed via Android Studio or sdkmanager. Xcode + command-line tools and an installed iOS simulator are required on macOS. Use Gradle wrapper; no global Gradle required.

```sh
java -version
./gradlew --version
./gradlew projects
./gradlew :shared:tasks --all
./gradlew :androidApp:tasks --all
# Typical tasks; use actual equivalents if template differs:
./gradlew :androidApp:assembleDebug :androidApp:lintDebug :androidApp:testDebugUnitTest
# Run available shared host tests (discover androidHostTest/jvm test task)
# ./gradlew :shared:testAndroidHostTest
# Device instrumentation with connected emulator/device:
./gradlew :androidApp:connectedDebugAndroidTest
# macOS only:
xcodebuild -version
xcodebuild -list -project iosApp/iosApp.xcodeproj
./gradlew :shared:iosSimulatorArm64Test
# Substitute actual project/workspace, scheme and installed simulator:
xcodebuild -project iosApp/iosApp.xcodeproj -scheme Reclaim \
  -destination 'generic/platform=iOS Simulator' CODE_SIGNING_ALLOWED=NO build
# For XCTest, use an installed named simulator and `test` action.
# Release (configure real signing; do not commit secrets):
./gradlew :androidApp:bundleRelease
# Archive/export using Xcode scheme and distribution signing on macOS.
```

Use CI Linux runner for Android/host tests/lint/build, macOS runner for iOS simulator tests, Xcode widget target build and shared native tests. If shared module uses no host test target, run pure common tests through configured Android host or native test task; don't add a product desktop target solely to claim support. Run formatter configured at M0 (e.g. Spotless check/apply), static checks and test reports. Avoid relying on `allTests` if it triggers unavailable Apple targets on Linux. Commit exported Room schemas and migration fixtures, not generated KSP code; CI rebuild generates per target. Commit wrapper and version catalog, enable dependency verification/locking as appropriate. Cache safely by lock/version catalog/toolchain; no certificates, tokens or personal logs in outputs. Use separate dev/prod IDs and matching entitlements/App Groups. Release checklist: current Android target SDK and Apple SDK requirements, signing, privacy declarations/required-reason APIs, Google Play Data safety and permission policy, App Store privacy labels, capability review notes, accessibility, screenshots without private data. No store approval guaranteed.

### 17.1 Native setup checklist

Android host: namespace/applicationId, activity deep-link filter, notification permissions and channels, explicit alarm/boot receivers, widget provider metadata/preview, API guards, backup exclusions, usage access only at M5, no unnecessary exported components. Ensure task cancellation and widget refresh run even when host screen not alive. iOS host: Xcode embeds KMP framework/resources, SwiftUI bridge, URL type, notification delegate, signing team; widget extension with correct bundle ID, deployment target, shared group, target membership, embedding and provisioning. Screen Time extensions added in conditional build config/scheme only after feasibility; core app and widget remain buildable without Family Controls. Verify `Info.plist`, extension point identifiers and entitlement files against current Xcode templates. Never invent signing approvals.

## 18. Ordered implementation roadmap and milestone gates

Implement the following in sequence. Work on a vertical slice at a time; each milestone must build and have tests. Native capability spikes may happen early to de-risk widget/entitlement setup, but do not delay the offline task core.

### M0 — Project bootstrap and feasibility

- [ ] Inspect repo/toolchain, create Android/iOS KMP + Compose project if needed, configure IDs and lint/test/CI.
- [ ] Resolve packages and deployment baselines; record decisions and setup instructions.
- [ ] Theme tokens, navigation skeleton, DI, injectable clock, error model, localization scaffold.
- [ ] Native widget target spike: simple static widget install on Android/iOS, App Group setup. If no macOS/signing, implement config instructions and log blocker.
- [ ] Start Family Controls entitlement feasibility/request process if distribution intended; do not block core.

Gate: shared Compose application launches on available platform, tests/static checks pass, native widget path confirmed where toolchain permits; no sample UI claimed as full feature.

### M1 — Offline tasks and Today

- [ ] Room KMP schema/migrations, seed categories/settings, repositories/Koin bindings.
- [ ] Onboarding/settings, task CRUD/editor/quick add, recurrence, occurrence history, filters, subtasks, transitions.
- [ ] Today UI, next-action resolver, daily progress, recovery preference foundation.
- [ ] Private title policy, data deletion foundation, error/empty/loading/dark/accessibility states.
- [ ] Unit/repository/widget tests and build.

Gate: E01/E02 pass; offline persistence and recurrence deterministic; no fake dashboard data.

### M2 — Notifications and home-screen widgets (MVP release gate)

- [ ] Local notification setup, permissions, timezone, quiet hours, scheduling ledger/outbox, snooze/actions/deep link handling.
- [ ] Widget snapshot projection and revision, Android Glance receiver/layout, iOS WidgetKit extension/timeline/App Group, small/medium/large variants.
- [ ] Widget privacy and setup UI, cold-start actions, stale/empty states and event-triggered refresh.
- [ ] Test notification scheduling, cancellation, pending caps, permission denial, widget refresh/route and native setup.

Gate: E03/E08/E09 relevant flows pass; both platforms have real widget implementations; device verification or explicit release blocker recorded. No claim of cross-platform MVP release readiness until iOS and Android widget tests completed on appropriate devices.

### M3 — Guided action, routines and recovery

- [ ] Persistent focus/tiny/untimed sessions, timer lifecycle, end notifications, explicit completion.
- [ ] Routine CRUD, templates, Home Mode, linked occurrence execution, step state.
- [ ] Rest now/plans, bedtime, intensity mode, timer exclusivity, planned breaks.
- [ ] Extend widget with session/rest/routine links; tests E04/E05 and recovery flows.

Gate: user can arrive home, start one small chore, rest, continue routine and exit without losing progress, even after app restart.

### M4 — Behavioral assistance and insights

- [ ] Rescue Mode deterministic planner, accountability prompts and coaching engine.
- [ ] Pause & Choose, optional private reflection, check-ins and weekly review.
- [ ] Insights queries/charts/text summaries, privacy/export, retention, optional app lock.
- [ ] Tests E06/E07/E12 (app data), rule limits and metrics.

Gate: no shame-based coaching, no sensitive widget/notification leakage, user can disable coaching and private logging.

### M5 — Digital wellbeing native features

- [ ] Capability-aware gateway and manual fallback on both platforms.
- [ ] Android usage grant, scoped query/coverage, selected-app limits, best-effort reminders; permission and device tests.
- [ ] Conditional iOS Family Controls individual authorization, picker, monitor, native report and managed shields; sign/test each extension; clear app-owned shields on disable/reset.
- [ ] Integrate permitted usage insights; E10/E11/E12 native paths. Document unsupported capabilities accurately.

Gate: manual screen-free tools work without permissions; verified authorized native functionality only; no raw iOS data workaround. Missing entitlement can be a documented feature limitation with capability disabled, not a silent fake.

### M6 — Polish, optional widget interactivity and release

- [ ] Optional direct completion on widgets using proven idempotent command path; otherwise retain MVP deep links.
- [ ] Accessibility audit, native device matrix, performance, privacy and store policy review.
- [ ] Optional research on Android hard blocking, only if justified and compliant; separate release gate, not required.
- [ ] Release builds, signed distribution, store listing and docs, known limitations, final QA.

Gate: core end-to-end flows pass on both platforms; release checklist complete; native approvals documented; no unresolved critical data-loss/security/privacy issue. Any unsupported optional capability has a user-visible fallback.

## 19. First implementation tickets (agent can start immediately)

| Ticket | Deliverable | Depends on | Acceptance |
|---|---|---|---|
| T001 | Scaffold project, theme, five-tab shell, README/CI | — | App launches, lint/tests pass |
| T002 | Clock/ID/LocalDate/zone utilities + tests | T001 | Deterministic date and DST tests |
| T003 | Room KMP schema v1, migration, DAO + seed | T002 | In-memory persistence tests |
| T004 | Task models/repository and commands | T003 | CRUD/validation/state tests |
| T005 | Recurrence engine and history | T004 | Month-end/weekly/edit/idempotency tests |
| T006 | Task editor/list/detail + onboarding | T004,T005 | Add/edit/complete usable offline |
| T007 | Today resolver, dashboard and progress | T006 | Stable ranking and empty state |
| T008 | Durable effects + notification gateway fakes | T004 | Crash/retry/idempotency tests |
| T009 | Native notification scheduling/permissions/actions | T008 | Device schedule/snooze/cancel verified |
| T010 | Widget snapshot/route parser/privacy + tests | T007,T008 | Schema/stale/privacy/dedupe tests |
| T011 | Android Glance widget receiver/layout | T010 | Launcher add/update/tap |
| T012 | iOS WidgetKit target/App Group/timeline | T010 | Widget picker/add/update/tap |
| T013 | Widget settings, refresh and MVP E2E | T009–T012 | MVP gate reached |
| T014 | Persistent session engine and timer | T008 | Background/relaunch/expiry |
| T015 | Routine/Home Mode/Rest | T014 | Linked tasks and resume |
| T016 | Rescue/Coach/Pause & Choose | T015 | Local rules, optional reflection |
| T017 | Insights/export/privacy | T016 | Correct metrics/delete/export |
| T018 | Native screen time capability layer and Android | T017 | Permission/coverage/fallback |
| T019 | Conditional iOS Screen Time | T018 | Entitled device tests or explicit gate |
| T020 | Release QA/optional direct widget actions | T013–T019 | Device matrix, policy and release gates |

## 20. Definition of done for every feature

- User story implemented end to end, including persistence and correct navigation.
- Loading/empty/error/permission-denied and offline paths handled.
- Data/state transitions consistent with task history, scheduling and widget projection.
- No sensitive content leaks, unwanted permission requests or unsupported OS promises.
- Accessibility labels, text scaling and theme states supported.
- Unit/widget/integration tests for relevant behavior, static checks and formatter clean.
- Actual build evidence and real-device native checks or clearly documented blockers.
- Implementation status and technical decisions updated; no fake success, placeholder statistics or disabled buttons advertised as working.

## 21. Later enhancements (out of scope for core)

Optional location-triggered arrival routine (explicit background-location consent, geofence limitations, manual fallback); optional encrypted backup/sync with conflict resolution; on-device or opt-in AI coach using minimal user-approved context, no diagnostic claims; accountability partners only with explicit sharing boundaries; advanced iOS Live Activities/Lock Screen widgets, notification actions, calendar integration, import/export formats, accessibility-focused body doubling audio. No ads or dark patterns. Evaluate each against reduced screen time, safety, privacy and effort, not engagement metrics.

## 22. Suggested initial instruction to the coding agent

Copy the following together with this file if the agent needs an explicit task:

> Read `RECLAIM_KMP_IMPLEMENTATION_PLAN.md` completely. Inspect the current repository and toolchain. Implement milestones M0 and M1 in order, then M2 only after the gates pass. Use the selected KMP stack, real Room persistence and the specified theme/navigation. Do not omit the native Android/iOS home-screen widgets from MVP. Write tests, execute the commands available in the environment, record the evidence and blockers in `docs/IMPLEMENTATION_STATUS.md`, and keep the app runnable. Resolve dependency/API versions from official documentation rather than guessing. Do not attempt to fake iOS build or entitlement approval. Continue incrementally through the remaining milestones, preserving the privacy and capability-aware design. If you must change a default, record the reason and its impact before implementation. Start coding now rather than returning another plan.

## 23. Technical references and verification entry points

Recheck the resolved release versions during M0; no exact version matrix or device tests are claimed by this specification. The architecture and native capabilities are grounded in platform documentation. Use official examples for generated Gradle/Xcode wiring.

- [Kotlin Multiplatform wizard](https://kmp.jetbrains.com/), [recommended project structure](https://kotlinlang.org/docs/multiplatform/multiplatform-project-recommended-structure.html), [Compose Multiplatform](https://kotlinlang.org/docs/multiplatform/compose-multiplatform.html).
- [Compose navigation](https://kotlinlang.org/docs/multiplatform/compose-navigation.html), [ViewModel](https://kotlinlang.org/docs/multiplatform/compose-viewmodel.html), [lifecycle](https://kotlinlang.org/docs/multiplatform/compose-lifecycle.html), [SwiftUI integration](https://kotlinlang.org/docs/multiplatform/compose-swiftui-integration.html), [native entry points](https://kotlinlang.org/docs/multiplatform/compose-multiplatform-entry-points.html).
- [Room KMP setup](https://developer.android.com/kotlin/multiplatform/room), [SQLite KMP drivers](https://developer.android.com/kotlin/multiplatform/sqlite), [Koin documentation](https://insert-koin.io/docs/), [kotlinx-datetime](https://github.com/Kotlin/kotlinx-datetime).
- [Glance widget creation](https://developer.android.com/develop/ui/compose/glance/create-app-widget), [Glance actions](https://developer.android.com/develop/ui/compose/glance/user-interaction).
- [Apple WidgetKit](https://developer.apple.com/documentation/widgetkit/), [widget timelines](https://developer.apple.com/documentation/widgetkit/keeping-a-widget-up-to-date/), [interactive widgets](https://developer.apple.com/documentation/widgetkit/adding-interactivity-to-widgets-and-live-activities), [App Groups](https://developer.apple.com/documentation/xcode/configuring-app-groups).
- [Android alarm scheduling](https://developer.android.com/develop/background-work/services/alarms), [notification permission](https://developer.android.com/develop/ui/compose/notifications/notification-permission), [WorkManager](https://developer.android.com/develop/background-work/background-tasks/persistent), [Apple UserNotifications](https://developer.apple.com/documentation/usernotifications).
- [UsageStatsManager](https://developer.android.com/reference/android/app/usage/UsageStatsManager), [Google Play AccessibilityService policy](https://support.google.com/googleplay/android-developer/answer/10964491), [sensitive permissions/APIs](https://support.google.com/googleplay/android-developer/answer/16558241).
- [Family Controls](https://developer.apple.com/documentation/familycontrols), [distribution entitlement request including extensions](https://developer.apple.com/documentation/familycontrols/requesting-the-family-controls-entitlement), [Managed Settings](https://developer.apple.com/documentation/managedsettings), [Device Activity](https://developer.apple.com/documentation/deviceactivity), [DeviceActivityReport](https://developer.apple.com/documentation/deviceactivity/deviceactivityreport).

---

**End of specification.** Reclaim succeeds when a person can put their phone down, take a manageable step, and rest intentionally — not when they spend more time using Reclaim.
