import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../app/components.dart';
import '../../app/providers.dart';
import '../../core/database/database.dart';
import '../../l10n/strings.dart';
import 'plan.dart';
import '../reminders/reminder_field.dart';
import 'task.dart';

class TaskBoard extends ConsumerStatefulWidget {
  const TaskBoard({this.today = false, super.key});
  final bool today;
  @override
  ConsumerState<TaskBoard> createState() => _TaskBoardState();
}

class _TaskBoardState extends ConsumerState<TaskBoard> {
  String search = '', filter = 'Today';
  @override
  Widget build(BuildContext context) {
    final repo = ref.watch(repositoryProvider);
    ref.watch(clockTickProvider);
    final clock = repo.clock;
    final day = clock.today;
    final mode = ref.watch(preferenceProvider).value?.baselineMode;
    final data = ref.watch(occurrencesProvider);
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: Text(widget.today ? 'Today' : 'Tasks')),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Add task',
        onPressed: () => quickAdd(context, ref),
        child: const Icon(Icons.add),
      ),
      body: data.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => FailureView(() => ref.invalidate(occurrencesProvider)),
        data: (rows) {
          final plan = DayPlan(
            rows,
            day.toString(),
            clock.nowUtc.millisecondsSinceEpoch,
            recovery: mode == 'recovery',
            deviceZone: clock.zone,
          );
          final filtered =
              rows.where((r) {
                if (!r.draft.title.toLowerCase().contains(
                  search.toLowerCase(),
                )) {
                  return false;
                }
                return switch (filter) {
                  'Today' => r.calendarDate(clock.zone) == day.toString(),
                  'Upcoming' =>
                    r.localDate != null &&
                        r.calendarDate(clock.zone)!.compareTo(day.toString()) >
                            0,
                  'Overdue' => plan.overdue.any((o) => o.id == r.id),
                  'Completed' => r.status == 'completed',
                  _ => true,
                };
              }).toList()..sort(
                (a, b) => (a.calendarDate(clock.zone) ?? '9999').compareTo(
                  b.calendarDate(clock.zone) ?? '9999',
                ),
              );
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 96),
            children: widget.today
                ? [
                    Text(
                      DateFormat.yMMMMEEEEd().format(day.value),
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 16),
                    Card(
                      color: colors.surfaceContainer,
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              Icons.eco_outlined,
                              size: 32,
                              color: colors.primary,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              plan.next != null
                                  ? 'Up next'
                                  : plan.planned == 0
                                  ? 'No tasks planned'
                                  : 'Your next step',
                              style: Theme.of(context).textTheme.titleSmall,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              plan.next?.draft.title ??
                                  (plan.planned > 0 &&
                                          plan.completed == plan.planned
                                      ? 'All planned tasks done.'
                                      : mode == 'recovery'
                                      ? 'Take a break or choose a small task.'
                                      : Strings.of(context).emptyPlan),
                              style: Theme.of(context).textTheme.headlineSmall,
                            ),
                            if (plan.next case final next?) ...[
                              const SizedBox(height: 6),
                              Text(
                                '${next.draft.estimate} min · ${next.draft.category}',
                              ),
                              const SizedBox(height: 12),
                              FilledButton(
                                onPressed: () =>
                                    context.push('/occurrences/${next.id}'),
                                child: const Text('View task'),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                    if (plan.planned > 0 || plan.skipped > 0) ...[
                      const SectionTitle('Daily progress'),
                      Text(
                        '${plan.completed} of ${plan.planned} tasks completed${plan.skipped == 0 ? '' : ' · ${plan.skipped} skipped'}',
                      ),
                      if (plan.planned > 0)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: LinearProgressIndicator(
                            value: plan.completed / plan.planned,
                          ),
                        ),
                    ],
                    if (plan.overdue.isNotEmpty)
                      ExpansionTile(
                        title: Text('Overdue (${plan.overdue.length})'),
                        children: [for (final r in plan.overdue) TaskTile(r)],
                      ),
                    if (plan.today.isNotEmpty) ...[
                      const SectionTitle('Today’s tasks'),
                      for (final r in plan.today) TaskTile(r),
                    ],
                  ]
                : [
                    TextField(
                      decoration: const InputDecoration(
                        labelText: 'Search tasks',
                        prefixIcon: Icon(Icons.search),
                      ),
                      onChanged: (v) => setState(() => search = v),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      children: [
                        for (final item in [
                          'Today',
                          'Upcoming',
                          'All',
                          'Overdue',
                          'Completed',
                        ])
                          ChoiceChip(
                            label: Text(item),
                            selected: filter == item,
                            onSelected: (_) => setState(() => filter = item),
                          ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    if (filtered.isEmpty) const Text('No tasks in this view.'),
                    for (final r in filtered) TaskTile(r, showDate: true),
                  ],
          );
        },
      ),
    );
  }
}

class TaskTile extends ConsumerWidget {
  const TaskTile(this.row, {this.showDate = false, super.key});
  final Occurrence row;
  final bool showDate;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final draft = row.draft;
    final archived =
        ref.watch(archivedProvider).value?.contains(row.taskId) ?? false;
    final time = draft.minute;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: IconButton(
        tooltip: archived
            ? 'Archived task'
            : row.open
            ? 'Mark done'
            : 'Reopen task',
        icon: Icon(switch (row.state) {
          TaskState.completed => Icons.check_circle,
          TaskState.skipped => Icons.skip_next,
          TaskState.inProgress => Icons.play_circle_outline,
          _ => Icons.radio_button_unchecked,
        }),
        onPressed: archived
            ? null
            : () => changeStatus(
                context,
                ref,
                row,
                row.open ? TaskState.completed : TaskState.pending,
              ),
      ),
      title: Text(draft.title),
      subtitle: Text(
        [
          if (showDate) row.localDate ?? 'Anytime',
          if (time != null)
            TimeOfDay(hour: time ~/ 60, minute: time % 60).format(context),
          if (draft.fixedZoneId != null) draft.fixedZoneId!,
          draft.category,
          '${draft.estimate} min',
          if (!row.open) row.status,
        ].join(' · '),
      ),
      onTap: () => context.push('/occurrences/${row.id}'),
    );
  }
}

Future<void> changeStatus(
  BuildContext context,
  WidgetRef ref,
  Occurrence row,
  TaskState state,
) async {
  final repo = ref.read(repositoryProvider);
  await perform(context, () async {
    await repo.transition(row.id, row.state, state, commandId: repo.newId());
    if (!context.mounted) return;
    message(
      context,
      switch (state) {
        TaskState.completed => 'Task completed',
        TaskState.pending => 'Task reopened',
        TaskState.inProgress => 'Task started',
        TaskState.skipped => 'Occurrence skipped',
      },
      action: canTransition(state, row.state)
          ? SnackBarAction(
              label: 'Undo',
              onPressed: () => perform(
                context,
                () => repo.transition(
                  row.id,
                  state,
                  row.state,
                  commandId: repo.newId(),
                ),
              ),
            )
          : null,
    );
  });
}

Future<void> quickAdd(BuildContext context, WidgetRef ref) async {
  final full = await showModalBottomSheet<({String title, int? reminder})>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => const _QuickAdd(),
  );
  if (full != null && context.mounted) {
    context.push(
      Uri(
        path: '/tasks/new',
        queryParameters: {
          if (full.reminder != null) 'reminder': full.reminder.toString(),
        },
      ).toString(),
      extra: full.title,
    );
  }
}

class _QuickAdd extends ConsumerStatefulWidget {
  const _QuickAdd();
  @override
  ConsumerState<_QuickAdd> createState() => _QuickAddState();
}

class _QuickAddState extends ConsumerState<_QuickAdd> {
  String title = '';
  int? reminderMinute;
  String? error;
  bool saving = false;
  Future<void> save() async {
    if (saving) return;
    setState(() => saving = true);
    try {
      final repo = ref.read(repositoryProvider);
      await repo.create(
        TaskDraft(
          title: title,
          date: repo.clock.today,
          reminderMinute: reminderMinute,
        ),
      );
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) setState(() => error = failureText(e));
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: EdgeInsets.fromLTRB(
      20,
      24,
      20,
      MediaQuery.viewInsetsOf(context).bottom + 24,
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Add a task for today',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 16),
        TextField(
          autofocus: true,
          maxLength: 120,
          onChanged: (v) => title = v,
          onSubmitted: (_) => save(),
          decoration: InputDecoration(
            labelText: 'Task title',
            errorText: error,
          ),
        ),
        ReminderField(
          minute: reminderMinute,
          onChanged: (v) => setState(() => reminderMinute = v),
        ),
        FilledButton(
          onPressed: saving ? null : save,
          child: const Text('Save task'),
        ),
        TextButton(
          onPressed: saving
              ? null
              : () => Navigator.pop(context, (
                  title: title,
                  reminder: reminderMinute,
                )),
          child: const Text('Open detailed editor'),
        ),
      ],
    ),
  );
}
