# Reclaim remaining features

Status as of 1 December 2026. The OnePlus 8T has the build with offline tasks, recurring schedules, the live Android Today widget, and local task reminders. The Focus and Insights tabs are still placeholders.

## First priority: verify reminder delivery on the OnePlus

The automated tests passed, and the installed app launches. Delivery of a scheduled notification and the result of tapping it still need a physical-device check.

- [ ] Create a task with a reminder a few minutes ahead and allow notifications.
- [ ] Return to the home screen, leave Reclaim in the background, and confirm the alert arrives. Record the scheduled and actual delivery times and whether precise reminders were enabled.
- [ ] Tap the notification and confirm it opens the same task. Use the existing 10-minute snooze and confirm the follow-up alert arrives.

## Features left to implement

| Area | Remaining work |
| --- | --- |
| Notifications | Add Start, Tiny Start, Snooze, and Complete actions on notifications. Add 5, 15, 30, and 60-minute snoozes alongside the 10-minute option in task details. Add alerts and separate controls for routines, rest, bedtime, and focus sessions. |
| Home-screen widgets | Add previews, setup instructions, a hide-all-titles switch, and manual refresh in Settings. Build the iPhone widget. Direct task completion from the widget is an optional later feature. |
| Focus timers | Let users start a full session or a two-minute tiny start, pause and resume, and receive an alert when time is up. Preserve the timer in the background and through an app restart. Starting a task without a timer already works. |
| Routines and Home Mode | Create reusable morning, arrival-home, and bedtime routines. Let users reorder steps, link them to tasks, skip a step, and resume an interrupted routine. |
| Rest and Recovery | Add immediate and scheduled breaks, break prompts after focus, and an intensity override that expires at the end of the day. The baseline recovery preference already exists. |
| Rescue Mode and Pause & Choose | Suggest a short plan based on available time and energy. Add optional accountability prompts, a delay timer, and private reflection. |
| Insights and privacy | Add daily check-ins, weekly reviews, task and focus trends, data export, and retention controls. App lock is optional. |
| Screen Time | Add manual screen-free timers, Android app-usage reports, and reminders for selected app limits. The planned iOS Screen Time controls require Apple's Family Controls entitlement and signed-device testing. |

After reminder verification, the next major roadmap feature is **Focus timers**. Routines and breaks will reuse the same timer.

## Release work

- [ ] Check narrow screens at 200% text size, accessibility labels, and navigation.
- [ ] Localize the remaining hard-coded English copy.
- [ ] Build and sign the iOS app on macOS, then verify notifications and the widget on a physical device.

See the [implementation roadmap](RECLAIM_IMPLEMENTATION_PLAN.md) and [implementation status](docs/IMPLEMENTATION_STATUS.md) for requirements and verification history.
