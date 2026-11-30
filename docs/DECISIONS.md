# Implementation decisions

- Generate the Flutter project in the workspace root to keep the plan, app, CI and documentation together.
- Use com.example.reclaim only for development. Select developer-owned identifiers before signing or requesting App Groups.
- Keep the template Gradle wrapper and use the spec's Android API 26 and iOS 16 minimums. The lockfile records the dependency resolution against Flutter 3.47.9.
- Use an Android Glance widget that only opens the app for the M0 feasibility check. The dynamic Today snapshot and action links belong to M2.
- Store date labels independently of instants. Floating scheduled times use the device IANA zone. DST gaps advance to the first valid minute and folds choose the earlier instant.
- Keep generated Drift and Flutter localization sources under version control. CI regenerates and checks them.
- Store the editable task fields and ordered step titles in version-one JSON snapshots in Drift. Template IDs, recurrence keys, scheduling, transitions and events remain in indexed relational tables. Completed step indices belong to one occurrence; changing its step list clears that occurrence's checklist. This differs from the blueprint's separate subtask tables.
- Keep a coalesced desired revision per effect in the same transaction as task changes. A later schema migration will add delivery attempts and acknowledgments when M2 introduces native dispatch.
- Generate occurrences from today through thirty days ahead. For a series starting beyond that window, consider its first week so a selected weekday can appear in Upcoming.
- Use Kotlin non-incremental compilation because the Flutter plugin sources in the Windows pub cache and the Gradle project reside on different drives.
