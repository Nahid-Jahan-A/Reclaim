# Reclaim — Flutter application implementation specification

**Version:** 1.0 • 30 November 2026  
**Target:** Android and iOS phones • offline-first • single-user  
**Audience:** AI coding agents, Flutter developers, native mobile developers, QA and product designers  
**Status:** implementation-ready product specification, not implemented or device-tested code  
**Working name:** Reclaim — *Take back control of your time.*

---

## 0. Instructions to the implementing AI agent

Use this document as the source of truth for the product and implementation. Build an actual, runnable Flutter project, not just static screens. Treat MUST as a release requirement for its assigned milestone, SHOULD as a recommended default and MAY as optional. Use the milestone order in section 18. The full product is the goal; do not attempt every milestone in one unverified change.

1. Inspect the repository first. If empty, initialize it with `flutter create --org com.example --platforms=android,ios reclaim` (replace the example organization with a developer-owned identifier before signing). If it exists, preserve working code and conventions unless a change is justified. Never overwrite unrelated files.
2. Check installed Flutter/Dart, Android SDK/Gradle/JDK, and Xcode versions. Resolve mutually compatible stable packages; record exact resolved versions and commit `pubspec.lock`. Do not invent dependency versions or use deprecated APIs without explanation. Use the links in section 23 and package examples to confirm platform setup.
3. Create a short `README.md`, `docs/IMPLEMENTATION_STATUS.md`, `docs/DECISIONS.md`, and `docs/PLATFORM_SETUP.md`. Keep a checklist of requirements, status, known failures and real-device verification. Document any deviation from this specification.
4. Build each milestone in small reviewable changes. Add tests with implementation, run formatter/analyzer/tests and actual builds when the platform toolchain permits. Fix failures before proceeding. Never report a test, build, native feature, permission or entitlement as successful without evidence.
5. Use production data paths and deterministic fake adapters for tests. A sample preview must be explicitly labeled; do not populate a new install with fake statistics. Do not ship TODOs or dummy buttons for features claimed to be implemented.
6. Do not require sign-in, a backend, AI API, telemetry or subscriptions for core functionality. Do not request unrelated permissions. Never implement bypasses of OS restrictions. If a native capability is unavailable, implement the documented fallback and make its status explicit.
7. If iOS signing, entitlements or a physical device are unavailable, complete code that can be verified, record the exact blocker, and keep native features gated. Do not claim Android/iOS feature parity without tests. Do not silently substitute a mock for a production capability.
8. At the end of every milestone report: changed files, implemented requirements, tests/builds actually run, unresolved issues, and next milestone. Keep the app usable at every milestone.

### Selected implementation defaults

Riverpod, Drift, GoRouter, Material 3, native WidgetKit and Glance, local notifications, no cloud in v1. Android baseline API 26 and iOS 16 are proposed deployment minimums; raise only if required by verified dependencies or platform frameworks, and document the decision. Use current store-required target SDKs at release, not an assumed fixed year-specific value. iOS 17+ interactive widgets are an optional progressive enhancement. English initially, local date/time and localization-ready strings. All defaults remain configurable where meaningful.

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

Use `StatefulShellRoute.indexedStack` or equivalent in GoRouter; preserve tab state. Five bottom destinations: Today, Tasks, Focus, Insights, Settings. On larger layouts, use a navigation rail if appropriate. FAB for adding a task on Today/Tasks only; primary CTA remains visible when keyboard is closed.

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
- Persist session immediately. Use UTC deadlines and stored remaining duration on pause; foreground ticker renders from deadline instead of decrementing counters. Timer continues when app backgrounded; completion is reconciled on return. Schedule local end notification where permitted. A force quit must not reset the session. No background Dart loop required.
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

Use `home_widget` to bridge data/update requests and optional click handlers; it does not replace native widget UI. On Android use Kotlin Jetpack Glance (`GlanceAppWidget`, `GlanceAppWidgetReceiver`, provider metadata XML and preview/initial layout), matching app ID and package. Use appropriate PendingIntent or Glance `actionStartActivity` for explicit navigation, unique identity per action, immutable intent flags when applicable, and no exported arbitrary mutation endpoint. Use native layouts/RemoteViews if Glance/plugin integration conflicts and document why. Verify Compose/Gradle/Kotlin versions.

On iOS add a Widget Extension target in Xcode, SwiftUI + WidgetKit timeline provider, matching App Group capability in Runner and extension. Proposed group ID `group.<owned.bundle.id>.shared` (replace placeholder). Use `HomeWidget.setAppGroupId` or equivalent verified API; use shared UserDefaults/App Group storage, not uncoordinated concurrent writes to the Drift SQLite database. Register widget kind `ReclaimTodayWidget`. Add a URL scheme / supported deep links to Runner; ensure GoRouter and plugin launch callbacks do not both process the same action. Small widget uses one widgetURL; medium/large use Links as supported. Confirm widget extensions build and sign under the same development team.

MVP interactions open a specific route and confirm meaningful actions in Flutter. Direct native check-off is M6: iOS 17+ App Intents and Android Glance action callbacks/background Dart when verified; both must pass through the same idempotent task mutation pipeline. Do not implement direct completion by editing only a displayed widget snapshot. If safe headless database access and notification cancellation cannot be demonstrated, retain deep-link completion. Explicit stale action handling is mandatory. On unsupported iOS, tapping opens the app.

### 5.3 Snapshot contract and single source of truth

Drift is authoritative for all app task state. `WidgetProjectionService` produces a small read-only JSON value written atomically under `reclaim.widget.snapshot.v1` to shared preferences / App Group. Do not put sensitive records or database paths in the snapshot. Use camelCase field names, UTC ISO 8601 times and an explicit local date and timezone. `revision` increases monotonically in local DB; prevent older writers from overwriting newer snapshots by serializing projection effects.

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

### 6.1 Layers

Feature-first modular architecture with pragmatic Clean Architecture/MVVM: presentation (Flutter widgets + Riverpod notifiers/view state), domain (immutable models, business rules, use cases, repository interfaces), data (Drift DAOs, mappers, repositories), and platform adapter layer for notifications, widgets and device usage. No dependency from domain on Flutter, Riverpod, SQLite, plugin SDK or platform channel. Small trivial features need not create empty files/layers. Keep repository boundaries explicit and share domain concepts only when necessary.

```mermaid
flowchart TD
  UI[Flutter screens and view models] --> UC[Domain use cases / pure rules]
  UC --> RP[Repository interfaces]
  RP --> DB[Drift repositories / SQLite]
  UC --> FX[Durable effects / reconciler]
  FX --> NP[Local notification adapter]
  FX --> WP[Widget projection adapter]
  UC --> DP[Device usage / restriction interface]
  DP --> AND[Kotlin Android adapters]
  DP --> IOS[Swift iOS adapters / extensions]
  WP --> NG[Android Glance]
  WP --> WK[iOS WidgetKit]
  DB --> FX
```

Dependency injection via Riverpod providers; pure constructor injection inside domain. Use `AsyncNotifier`/`Notifier` for view models, streams for reactive query results, immutable UI state, explicit errors; avoid global mutable singletons. Provider scopes allow fake clock, UUID factory, notification scheduler, widget gateway, device usage gateway and DB for tests. Repository methods return typed errors (`validation`, `notFound`, `permissionDenied`, `unsupported`, `storage`, `conflict`, `platformFailure`) or domain results; never hide failures behind empty arrays. Async event handlers disable duplicate actions only while pending, and show a useful retry.

### 6.2 Suggested packages

Resolve current stable compatible versions before writing code. Use package managers rather than guessed pinning. Prefer minimal dependencies; use native adapters for functionality no suitable audited plugin supports.

| Package / tool | Purpose | Required phase |
|---|---|---|
| `flutter_riverpod` | DI and reactive state | M1 |
| `go_router` | Navigation / deep links | M1 |
| `drift`, compatible SQLite runtime (verify current Drift setup), `drift_dev` | Database and generated queries | M1 |
| `build_runner` | Code generation | M1 |
| `uuid` | Stable IDs | M1 |
| `intl`, `flutter_localizations` | Locale and formatting | M1 |
| `timezone`, `flutter_timezone` | IANA zones and device timezone | M1/M2 |
| `flutter_local_notifications` | Local notification scheduling/actions | M2 |
| `home_widget` | Native widget shared data and reload bridge | M2 |
| `fl_chart` | Accessible charts + textual equivalents | M4 |
| `local_auth`, `flutter_secure_storage` | Optional app access lock / keys, not DB encryption by themselves | M4+ |
| `path_provider`, `path` | File locations and export | As needed |
| `share_plus` or system document picker | Explicit local export | M4/M6 |
| `flutter_test`, `integration_test`, `flutter_lints` | Tests and lint | M1 |
| `mocktail` or hand-written fakes | Optional mocks | M1 |
| Native Kotlin + AndroidX / Glance, optional WorkManager | Usage, widgets, periodic work | M2/M5 |
| SwiftUI + WidgetKit + App Intents + optional Screen Time frameworks | Native iOS capabilities | M2/M5/M6 |

Avoid redundant packages for permissions that have specialized native flows. A generic permission plugin cannot grant Android usage access or Apple Family Controls entitlement. Optional Freezed/json_serializable if repeated model boilerplate warrants it. No external analytics/AI SDK in core.

### 6.3 Repository structure

```text
reclaim/
  android/app/src/main/kotlin/<package>/
    MainActivity.kt
    platform/UsageBridge.kt
    platform/UsageQueryEngine.kt
    widgets/ReclaimWidget.kt
    widgets/ReclaimWidgetReceiver.kt
    widgets/WidgetSnapshot.kt
  android/app/src/main/res/xml/               # Widget metadata
  ios/Runner/
    AppDelegate.swift
    Platform/ScreenTimeBridge.swift
  ios/ReclaimWidgets/                        # Widget extension target
  ios/DeviceActivityMonitorExtension/         # M5 conditional
  ios/DeviceActivityReportExtension/          # M5 conditional
  ios/ShieldConfigurationExtension/          # M5 optional custom shield
  ios/ShieldActionExtension/                 # M5 optional
  lib/
    main.dart
    app/{app,bootstrap,router,theme}.dart
    core/
      clock/  errors/  ids/  localization/  platform/  widgets/
      database/{app_database,tables,migrations,daos}/
      effects/  notifications/  widget_projection/
    features/
      onboarding/  today/  tasks/  routines/  home_mode/
      focus/  rest/  rescue/  pause_choose/  coaching/
      screen_time/  insights/  settings/  privacy/
        # Each significant feature: data/, domain/, presentation/
    l10n/app_en.arb
  test/                                      # unit + widget tests
  integration_test/                          # full user flows
  docs/{IMPLEMENTATION_STATUS,DECISIONS,PLATFORM_SETUP}.md
  README.md
  analysis_options.yaml
  pubspec.yaml
  pubspec.lock
```

Native target paths are illustrative; Xcode target/group configuration is authoritative. Commit source and build configuration, not secrets, generated build directories, signing certificates or real usage exports.

## 7. Domain model and database (Drift/SQLite)

Use UUID strings as stable IDs except numeric notification IDs and singleton settings. Store instants as UTC epoch milliseconds (`INTEGER`), date-only fields as ISO `YYYY-MM-DD` text, local times as minutes since midnight (0–1439), zones as IANA identifiers. Durations are integer seconds internally or explicitly named `...Minutes` for task estimates. Avoid ambiguous date arithmetic. All mutable entities include `created_at`, `updated_at` unless purely append-only; foreign keys enabled. Use SQL CHECK constraints for bounded values/enums where practical and Dart validation. Generate Drift code and migration tests. Start schema version 1; never drop user DB silently on upgrade.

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

Illustrative Dart contracts; implement concrete classes with domain types and typed results. Streams observe database, not native state blindly. Provide `Clock` abstraction with `nowUtc`, `localDate`, `zoneId` and an injected ID generator. Keep UI code from calling notification plugins or Drift directly.

```dart
abstract interface class TaskRepository {
  Stream<List<TaskOccurrence>> watchForDate(LocalDate date);
  Stream<List<TaskOccurrence>> watchOverdue();
  Future<TaskOccurrence?> getOccurrence(String id);
  Future<String> create(TaskDraft draft);
  Future<void> update(String id, TaskDraft draft, EditScope scope);
  Future<void> transition(TaskCommand command);
  Future<void> materializeOccurrences(DateRange range);
}
abstract interface class SessionRepository {
  Stream<Session?> watchActive();
  Future<Session> start(SessionRequest request);
  Future<void> pause(String id);
  Future<void> resume(String id);
  Future<void> finish(String id, SessionEndReason reason);
  Future<void> reconcileExpired(DateTime nowUtc);
}
abstract interface class NotificationGateway {
  Future<NotificationCapabilities> capabilities();
  Future<bool> requestPermission();
  Future<Set<int>> pendingIds();
  Future<void> schedule(NotificationSpec spec);
  Future<void> cancel(int platformId);
}
abstract interface class WidgetGateway {
  Future<void> publish(WidgetSnapshot snapshot);
  Future<void> requestRefresh();
  Future<void> clear();
}
abstract interface class DeviceUsageGateway {
  Future<UsageCapabilities> capabilities();
  Future<AuthorizationResult> requestAccess();
  Future<UsageResult> queryUsage(UsageQuery query);
  Future<SelectionResult> selectApps();
  Future<LimitResult> applyLimit(LimitRule rule);
  Future<void> removeLimit(String id);
  Future<void> openSystemSettings();
}
```

Use cases: `CreateTask`, `EditTaskSeries`, `TransitionOccurrence`, `SnoozeOccurrence`, `ResolveNextAction`, `ReconcileCalendar`, `StartSession`, `PauseSession`, `FinishSession`, `StartRoutineRun`, `AdvanceRoutineStep`, `GenerateRescuePlan`, `EvaluateCoachingRules`, `BuildDailySummary`, `BuildWidgetProjection`, `ReconcileNotifications`, `DeleteAllData`, `ExportData`. Commands carry `commandId`, target ID, source, optional expected revision/state, and timestamp from injected clock. Validate current entity state transactionally. Repeat of same command returns existing result/no-op; stale incompatible transition returns conflict with safe UI.

### 8.1 Native bridge contract

Use a typed Pigeon interface if practical or MethodChannel with explicit versioned DTOs. Proposed channel `com.reclaim.app/device_usage/v1` (align with real ID). Methods: `getCapabilities`, `requestAuthorization`, `openSettings`, `queryDailyUsage`, `pickSelection`, `applyLimit`, `removeLimit`, `clearAllLimits`, `getActiveLimits`, `showNativeUsageReport`. Use platform view/native SwiftUI presentation for iOS report, not an unsupported raw data extraction path. Return success/unsupported/denied/restricted/error with stable code and display-safe details; capability flags `canReadDeviceTotals`, `canReadSelectedUsage`, `canShowNativeReport`, `canReceiveThresholdEvents`, `canApplyShield`, `canBackgroundCheck`, `requiresEntitlement`, `authorizationStatus`. Native methods must validate arguments and handle OS version checks; no sensitive data in logs or channel errors. On unsupported platform use `UnsupportedDeviceUsageGateway` rather than throwing missing-plugin exceptions.

## 9. Persistence, bootstrap and durable side effects

A database transaction cannot atomically update OS notifications or widgets. Use a transactional outbox-like effect system: inside each domain transaction update entities and insert/upsert effect job for `notifications.reconcile` and/or `widget.publish`, increment desired projection revision. After commit, an effect runner reads latest state and applies idempotent changes. Mark applied only if revision still current; retry with bounded backoff (e.g. 1s, 5s, 30s, then on next foreground); if permission denied, record state and retry on authorization change, not busy loop. Keep task completion even if side effects fail; inform user if notification scheduling failed, do not roll back chores. Recover pending jobs after crash. Serialize reconciliation and avoid overlapping background isolates writing the same DB; any background handler must coordinate DB access and idempotency. In MVP use foreground route confirmation if headless mutation reliability is not proven.

Bootstrap order: initialize Flutter bindings → resolve timezone → open/migrate DB and seed settings → register plugin callbacks and native bridges → load pending deep-link/action → reconcile expired sessions/occurrences → reconcile effects and notifications → show onboarding or Today → process queued valid route. Do not block UI for long optional usage queries; show capability/loading states. On foreground, check timezone/day changes, permissions, pending effects, stale sessions and widget. On app pause persist active state; do not rely on lifecycle callbacks to save critical data that should already be committed.

## 10. Notification architecture and scheduling

Use local notifications only for initial release. Store desired notifications in `notification_jobs`; OS scheduling is a derived projection, not authoritative task data. Initialize plugin per platform, timezone DB and current zone; use timezone-aware scheduled API, configure Android notification channels and action categories, iOS categories and launch handling. Verify Android manifest receiver/boot setup per resolved plugin docs. Request `POST_NOTIFICATIONS` where needed and iOS alert/sound authorization in context. Use inexact Android scheduling by default; optionally request user-granted `SCHEDULE_EXACT_ALARM` only if precision is important and applicable. Do not declare `USE_EXACT_ALARM` without confirmed store eligibility. On denied exact alarm, fall back to inexact and disclose delays. On iOS system Focus, notification summary and OS rules can delay/suppress delivery; no guarantee of exact delivery.

Scheduling algorithm:

1. Materialize eligible task/routine/rest occurrences for horizon. Derive desired future notification jobs (offsets, snoozes, planned rest, session end, explicit reminders); check category enablement, quiet hours, due/expiry and privacy text. For overdue reminders move only if user opted in; otherwise skip expired notifications. Coaching prompts have a daily cap and cooldown (default max 2/day; not counting explicit scheduled reminders).
2. Assign stable platform integer IDs via persisted allocation (positive 31-bit range, collision checked; never truncate UUID and assume unique). Dedupe key includes owner, occurrence, rule, job type and logical firing identity. Snooze replaces its prior active reminder. Session pause/finish cancels its end job.
3. Bound pending schedules: iOS budget 60 total reserved under package-documented 64 limit (leave headroom for imminent session/snooze); Android use conservative cap e.g. 120. Sort by firing time, reserve a few priority slots for active session/near-term snoozes, queue nearest first. Use a 7-day initial scheduling window (extend only when safe) and deterministic reconciliation. A user who never reopens may exhaust the scheduled horizon; explain in settings; do not assume reliable background replenishment. OS repeating triggers can be considered for simple exact recurrence only if cancellation/quiet rules remain correct. Avoid generating multiple repeating triggers for dynamic tasks without occurrence mapping.
4. Compare desired IDs, revisions and OS pending IDs. Cancel stale IDs first; update changed schedules; schedule missing desired jobs; mark success/failure. Reconcile on app launch/resume, mutations, permissions and timezone change, supported reboot callbacks. Never flood notifications missed while device off. Do not label OS-pending as proof delivered. Capture last successful scheduling time and actionable error state.
5. Payload contains version, job ID, owner type/id and allowed action only, never private title/notes. Handle notification tap from cold/warm app, validate pending job and occurrence current status; stale completed job opens Today or detail without mutation. Dedupe duplicate callbacks. Completion/snooze must update DB before scheduling follow-up. Foreground notifications honor quiet settings.

Suggested notification copy: “Time for a small step.” / “Clean the kitchen — try two minutes.” / “Would you like a screen-free break?” / “Your planned rest is coming up.” Private default: “You have a personal reminder.” No shame wording. Provide notification test button, permission status, exact/inexact label if relevant, per-category sound and vibration settings, quiet hours and troubleshooting for battery restrictions without demanding broad exemptions.

## 11. Native screen-time and self-control integration

### 11.1 Android (M5)

Use Kotlin `UsageStatsManager`, user-granted usage access (`PACKAGE_USAGE_STATS` declared, navigate `Settings.ACTION_USAGE_ACCESS_SETTINGS`), check AppOps/actual availability on foreground. Usage access is a special settings grant, not ordinary runtime permission. Test on real devices and handle OEM differences, locked/unavailable data and permission revocation. Query `UsageEvents`/usage stats using calendar boundaries; define selected-app foreground duration carefully, clipping intervals to local day, reconstructing relevant preceding events where possible and avoiding overlap/double counting (multi-window, resumed activities, screen-off). If coverage incomplete, flag partial; do not infer zero when unavailable. If aggregating package durations, label aggregate foreground app time, not necessarily screen-on duration. Use only package visibility allowed by policy; no blanket `QUERY_ALL_PACKAGES` without clear necessity/eligibility. Provide selected app picker from available/launchable packages, with label/icon lookup where allowed; hide essential/system apps from blocking selection.

For best-effort thresholds, query on app resume and use WorkManager periodic work where reasonable; periodic work has minimum interval and is not guaranteed to run on time. Avoid constant polling, unjustified foreground services, overlays and AccessibilityService in M5. Do not claim detection of continuous scrolling, content, or precise threshold at the moment it happens. Local scheduled screen-free reminders work with no usage access. User can configure Android Digital Wellbeing app timers manually; guide them to Settings where supported.

Hard blocking M6+ is an optional research track. Android's general usage API does not prevent other apps from opening. If evaluating AccessibilityService or other restricted APIs, first complete platform/policy review and real-device feasibility assessment, document less intrusive alternatives, obtain informed consent and any required store declaration/approval, offer immediate disabling, and never collect accessibility content or bypass protections. Do not mark `isAccessibilityTool=true` unless genuinely eligible. If no compliant approach, ship nudges and native settings guidance. No device-owner/enterprise management or forced parental controls for this personal app.

### 11.2 iOS (M5, conditional)

Use Family Controls with individual authorization (`AuthorizationCenter` individual flow on supported versions), FamilyActivityPicker, opaque selection tokens, Managed Settings shields, Device Activity schedule/threshold callbacks and native DeviceActivityReport extension. User authorization can be revoked and is not the same as developer entitlement approval. Request Family Controls distribution capability for app and each applicable extension early. Verify provisioning profiles and signing. If entitlement denied/unavailable, keep rest of app and widgets functional; use manual timer and system Screen Time instructions, clearly mark unsupported. No private API or reading other apps' activity from Flutter directly.

Suggested design: store opaque selected tokens/native selections in an App Group shared by required entitled app targets, with appropriate protection; expose only a selection reference and status to Flutter. Create bounded monitor schedules per enabled rule, with deterministic activity/event names, handle errors/OS constraints, clean up monitors on rule edits/removal and authorization loss. Device Activity Monitor extension updates named ManagedSettingsStore at interval start/end and supported threshold events; clear only Reclaim's own stores/limits, not system-wide settings. Use native shield UI with neutral message and user override route/clear mechanism where supported. Do not promise that an extension can launch Flutter, freely send raw data, or always execute at exact times; verify every interaction and provide in-app disable access. Review available threshold behavior for selected OS version, including whether earlier usage is counted when starting monitoring. No raw app identifiers or website histories unless a separately approved capability and legitimate product need exist; not required here.

DeviceActivityReport extension runs in a privacy-protective sandbox. Render SwiftUI report in native view hosted/presented from Flutter; do not assume its raw data can be exported into Drift or the widget. Show in-app Flutter generic stats as unavailable where the OS does not expose data; use native report for usage. Device activity capabilities and data access differ across OS releases and entitlements; use capability flags and tests. If no numeric usage access for Flutter, do not fabricate cross-platform chart parity. Usage results may not match built-in Screen Time totals due to scope/coverage.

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

- Local-first, no accounts, no advertising SDKs, no external analytics, no network calls by default. Use app-private storage; verify OS data protection and backup behavior. SQLite is not automatically application-level encrypted; do not describe it as such. Disable automatic cloud/device backup of sensitive databases/shared widget data by default using supported Android backup rules and iOS backup exclusion where applicable; explain tradeoff. Optional biometric app lock gates UI, not cryptographic protection. If offering encrypted database later, use a verified SQLCipher-compatible Drift setup, hardware-backed key storage when available, migration and key-loss UX.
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

Use injected clock/zone/UUID and deterministic native fakes. Test task validation and transition table; recurrence daily/weekly/monthly including February/leap year, month-end, interval anchors, stop dates, edit exceptions and idempotent generation; DST gap/fold and timezone migration; next action ranking, recovery and empty plans; snooze and quiet-hours boundaries; session pause/resume/expiry/restart, exclusive active session; rescue plan fits time budget and doesn't mutate without accept; coach priority/cap/cooldown; analytics denominators/duration/coverage; permission and native error mapping. Drift in-memory database tests for foreign keys, transactions, uniqueness, outbox recovery, history preservation and migration. Export/delete tests ensure private exclusions and cleanup.

### 16.2 Flutter widget tests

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

Baseline commands (adapt to repository/installed versions):

```sh
flutter --version
flutter doctor -v
flutter pub get
dart run build_runner build --delete-conflicting-outputs
dart format --output=none --set-exit-if-changed lib test integration_test
flutter analyze
flutter test
flutter build apk --debug
# on a macOS runner with Xcode:
flutter build ios --simulator --debug
# on supported connected devices:
flutter test integration_test -d <device-id>
# release after signing/configuration:
flutter build appbundle --release
flutter build ipa --release
```

CI: Linux Android lint/unit/widget/build; macOS iOS simulator build; optional native unit tests. Cache packages safely keyed on lockfile/toolchain; no signing secrets in logs. For generated Drift code choose consistent commit policy, verify regeneration in CI. Use `flutter_lints`, analyzer warnings as errors where reasonable; document deliberate ignores. No requirement to run iOS commands on Linux. Use separate development and production IDs where necessary (App Group/entitlements aligned). Request distribution entitlement early without blocking MVP. Release checklist includes current store SDK/OS target rules, signing, privacy declarations, iOS privacy manifest/required-reason APIs per dependency, Google Play Data safety and permissions, App Store privacy labels and review notes, user-facing permission explanations, screenshots without private data, app name/brand availability check, accessibility, no hidden data collection. Store approvals not guaranteed.

## 18. Ordered implementation roadmap and milestone gates

Implement the following in sequence. Work on a vertical slice at a time; each milestone must build and have tests. Native capability spikes may happen early to de-risk widget/entitlement setup, but do not delay the offline task core.

### M0 — Project bootstrap and feasibility

- [ ] Inspect repo/toolchain, create Android/iOS Flutter project if needed, configure IDs and lint/test/CI.
- [ ] Resolve packages and deployment baselines; record decisions and setup instructions.
- [ ] Theme tokens, navigation skeleton, DI, injectable clock, error model, localization scaffold.
- [ ] Native widget target spike: simple static widget install on Android/iOS, App Group setup. If no macOS/signing, implement config instructions and log blocker.
- [ ] Start Family Controls entitlement feasibility/request process if distribution intended; do not block core.

Gate: Flutter application launches on available platform, tests/analyzer pass, native widget path confirmed where toolchain permits; no sample UI claimed as full feature.

### M1 — Offline tasks and Today

- [ ] Drift schema/migrations, seed categories/settings, repositories/providers.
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
| T001 | Scaffold project, theme, five-tab shell, README/CI | — | App launches, analyzer/test pass |
| T002 | Clock/ID/LocalDate/zone utilities + tests | T001 | Deterministic date and DST tests |
| T003 | Drift schema v1, migration, DAO + seed | T002 | In-memory persistence tests |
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
- Unit/widget/integration tests for relevant behavior, analyzer and formatter clean.
- Actual build evidence and real-device native checks or clearly documented blockers.
- Implementation status and technical decisions updated; no fake success, placeholder statistics or disabled buttons advertised as working.

## 21. Later enhancements (out of scope for core)

Optional location-triggered arrival routine (explicit background-location consent, geofence limitations, manual fallback); optional encrypted backup/sync with conflict resolution; on-device or opt-in AI coach using minimal user-approved context, no diagnostic claims; accountability partners only with explicit sharing boundaries; advanced iOS Live Activities/Lock Screen widgets, notification actions, calendar integration, import/export formats, accessibility-focused body doubling audio. No ads or dark patterns. Evaluate each against reduced screen time, safety, privacy and effort, not engagement metrics.

## 22. Suggested initial instruction to the coding agent

Copy the following together with this file if the agent needs an explicit task:

> Read `RECLAIM_IMPLEMENTATION_PLAN.md` completely. Inspect the current repository and toolchain. Implement milestones M0 and M1 in order, then M2 only after the gates pass. Use the selected Flutter stack, real Drift persistence and the specified theme/navigation. Do not omit the native Android/iOS home-screen widgets from MVP. Write tests, execute the commands available in the environment, record the evidence and blockers in `docs/IMPLEMENTATION_STATUS.md`, and keep the app runnable. Resolve dependency/API versions from official documentation rather than guessing. Do not attempt to fake iOS build or entitlement approval. Continue incrementally through the remaining milestones, preserving the privacy and capability-aware design. If you must change a default, record the reason and its impact before implementation. Start coding now rather than returning another plan.

## 23. Technical references (verified documentation entry points)

Check again when implementation begins; package APIs, OS behavior and store policies can change. These sources support the native constraints and architecture choices, not a guarantee of approval or tested implementation.

- [Flutter architecture recommendations](https://docs.flutter.dev/app-architecture/recommendations) and [offline-first pattern](https://docs.flutter.dev/app-architecture/design-patterns/offline-first).
- [Flutter architecture guide](https://docs.flutter.dev/app-architecture/guide).
- [Flutter home-screen widget codelab](https://codelabs.developers.google.com/flutter-home-screen-widgets) and [`home_widget` package](https://pub.dev/packages/home_widget).
- [Android Jetpack Glance](https://developer.android.com/develop/ui/compose/glance) and [create an app widget](https://developer.android.com/develop/ui/compose/glance/create-app-widget).
- [Apple WidgetKit](https://developer.apple.com/documentation/widgetkit/), [widget refresh/timelines](https://developer.apple.com/documentation/widgetkit/keeping-a-widget-up-to-date/) and [widget interactivity / App Intents](https://developer.apple.com/documentation/widgetkit/adding-interactivity-to-widgets-and-live-activities).
- [`flutter_local_notifications`](https://pub.dev/packages/flutter_local_notifications) — check version-specific installation, pending limits, actions and timezone integration.
- [Android alarms and background scheduling](https://developer.android.com/develop/background-work/services/alarms) and [notification runtime permission](https://developer.android.com/develop/ui/compose/notifications/notification-permission).
- [Android UsageStatsManager](https://developer.android.com/reference/android/app/usage/UsageStatsManager).
- [Google Play AccessibilityService policy](https://support.google.com/googleplay/android-developer/answer/10964491) and [sensitive permissions/APIs policy](https://support.google.com/googleplay/android-developer/answer/16558241).
- [Apple Screen Time frameworks](https://developer.apple.com/documentation/screentimeapidocumentation/), [Family Controls](https://developer.apple.com/documentation/familycontrols), [entitlement distribution request](https://developer.apple.com/documentation/familycontrols/requesting-the-family-controls-entitlement), [Managed Settings integration](https://developer.apple.com/documentation/managedsettings/connectionwithframeworks) and [DeviceActivityReport privacy restrictions](https://developer.apple.com/documentation/deviceactivity/deviceactivityreport).
- [Drift documentation](https://drift.simonbinder.eu/), [Riverpod documentation](https://riverpod.dev/), [GoRouter](https://pub.dev/packages/go_router) — consult for resolved package versions.

---

**End of specification.** Reclaim succeeds when a person can put their phone down, take a manageable step, and rest intentionally — not when they spend more time using Reclaim.
