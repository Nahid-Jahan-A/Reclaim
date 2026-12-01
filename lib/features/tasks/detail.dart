import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../app/components.dart';
import '../../app/providers.dart';
import 'board.dart';
import 'plan.dart';
import 'task.dart';

class OccurrenceScreen extends ConsumerWidget {
  const OccurrenceScreen(this.id, {super.key});
  final String id;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(occurrencesProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Task details')),
      body: data.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => FailureView(() => ref.invalidate(occurrencesProvider)),
        data: (rows) {
          final row = rows.where((r) => r.id == id).firstOrNull;
          if (row == null) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (context.mounted &&
                  ModalRoute.of(context)?.isCurrent == true) {
                context.go('/today');
                message(context, 'This task is no longer available.');
              }
            });
            return const SizedBox.shrink();
          }
          final d = row.draft;
          final snoozed = d.reminderMinute == null
              ? null
              : ref.watch(snoozeProvider(row.id)).value;
          final archived =
              ref.watch(archivedProvider).value?.contains(row.taskId) ?? false;
          final repo = ref.read(repositoryProvider);
          final done = (jsonDecode(row.completedSteps) as List).cast<int>();
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text(d.title, style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 8),
              Text(
                [
                  d.category,
                  '${d.estimate} min',
                  row.status,
                  if (d.private) 'Private title',
                ].join(' · '),
              ),
              const SizedBox(height: 8),
              Text(
                [
                  row.localDate ?? 'Anytime',
                  if (d.minute != null)
                    TimeOfDay(
                      hour: d.minute! ~/ 60,
                      minute: d.minute! % 60,
                    ).format(context),
                  if (d.fixedZoneId != null) d.fixedZoneId!,
                ].join(' · '),
              ),
              if (d.reminderMinute case final minute?)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.notifications_outlined),
                  title: Text(
                    'Reminder at ${TimeOfDay(hour: minute ~/ 60, minute: minute % 60).format(context)}',
                  ),
                  subtitle: snoozed == null
                      ? null
                      : Text(
                          'Snoozed until ${DateFormat.MMMd().add_jm().format(DateTime.fromMillisecondsSinceEpoch(snoozed))}',
                        ),
                  trailing: !archived && row.open
                      ? PopupMenuButton<int>(
                          tooltip: 'Snooze reminder',
                          child: const Padding(
                            padding: EdgeInsets.all(12),
                            child: Text('Snooze'),
                          ),
                          itemBuilder: (_) => [
                            for (final minutes in reminderSnoozeMinutes)
                              PopupMenuItem(
                                value: minutes,
                                child: Text('$minutes min'),
                              ),
                          ],
                          onSelected: (minutes) => perform(context, () async {
                            await repo.snoozeReminder(row.id, minutes: minutes);
                            if (context.mounted) {
                              message(
                                context,
                                'Reminder moved to $minutes minutes from now.',
                              );
                            }
                          }),
                        )
                      : null,
                ),
              if (d.description.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Text(d.description),
                ),
              if (d.steps.isNotEmpty) const SectionTitle('Steps'),
              for (var i = 0; i < d.steps.length; i++)
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(d.steps[i]),
                  value: done.contains(i),
                  onChanged: row.open
                      ? (v) =>
                            perform(context, () => repo.toggleStep(id, i, v!))
                      : null,
                ),
              const SizedBox(height: 20),
              if (archived)
                const Text('Archived series')
              else
                FilledButton(
                  onPressed: () => changeStatus(
                    context,
                    ref,
                    row,
                    row.open ? TaskState.completed : TaskState.pending,
                  ),
                  child: Text(row.open ? 'Mark done' : 'Reopen'),
                ),
              if (row.open) ...[
                if (row.localDate != null &&
                    row
                            .calendarDate(repo.clock.zone)!
                            .compareTo(repo.clock.today.toString()) <
                        0)
                  TextButton(
                    onPressed: () =>
                        perform(context, () => repo.moveToToday(id)),
                    child: const Text('Move to today'),
                  ),
                TextButton(
                  onPressed: () => changeStatus(
                    context,
                    ref,
                    row,
                    row.state == TaskState.pending
                        ? TaskState.inProgress
                        : TaskState.pending,
                  ),
                  child: Text(
                    row.state == TaskState.pending
                        ? 'Start without timer'
                        : 'Return to pending',
                  ),
                ),
                TextButton(
                  onPressed: () =>
                      changeStatus(context, ref, row, TaskState.skipped),
                  child: const Text('Skip occurrence'),
                ),
              ],
              const Divider(),
              if (row.state == TaskState.pending)
                ListTile(
                  leading: const Icon(Icons.edit_outlined),
                  title: const Text('Edit task'),
                  onTap: () async {
                    var future = false;
                    if (d.repeat != Repeat.none) {
                      final choice = await showModalBottomSheet<bool>(
                        context: context,
                        builder: (c) => SafeArea(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              ListTile(
                                title: const Text('This occurrence'),
                                onTap: () => Navigator.pop(c, false),
                              ),
                              ListTile(
                                title: const Text('This and future'),
                                onTap: () => Navigator.pop(c, true),
                              ),
                            ],
                          ),
                        ),
                      );
                      if (choice == null) return;
                      future = choice;
                    }
                    if (context.mounted) {
                      context.push(
                        '/tasks/${row.taskId}/edit?occurrence=$id&future=$future',
                      );
                    }
                  },
                ),
              ListTile(
                leading: const Icon(Icons.copy_outlined),
                title: const Text('Duplicate task'),
                onTap: () => context.push('/tasks/new?copy=$id'),
              ),
              if (!archived)
                ListTile(
                  leading: const Icon(Icons.archive_outlined),
                  title: const Text('Archive task series'),
                  onTap: () async {
                    final accepted = await confirm(
                      context,
                      'Archive this series?',
                      'Remove upcoming pending tasks and keep your occurrence history.',
                      'Archive',
                    );
                    if (accepted && context.mounted) {
                      await perform(context, () async {
                        await repo.archive(row.taskId);
                        if (context.mounted) context.go('/tasks');
                      });
                    }
                  },
                ),
              ListTile(
                leading: const Icon(Icons.delete_outline),
                title: const Text('Delete series'),
                onTap: () async {
                  final choice = await showDialog<bool>(
                    context: context,
                    builder: (c) => AlertDialog(
                      title: const Text('Delete this series?'),
                      content: const Text(
                        'Keep the occurrence history, or permanently erase every occurrence and event for this task.',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(c),
                          child: const Text('Cancel'),
                        ),
                        TextButton(
                          onPressed: () => Navigator.pop(c, true),
                          child: const Text('Erase series and history'),
                        ),
                        FilledButton(
                          onPressed: () => Navigator.pop(c, false),
                          child: const Text('Keep history'),
                        ),
                      ],
                    ),
                  );
                  if (choice == null || !context.mounted) return;
                  await perform(context, () async {
                    if (choice) {
                      await repo.deleteIncludingHistory(row.taskId);
                    } else {
                      await repo.archive(row.taskId);
                    }
                    if (context.mounted) context.go('/tasks');
                  });
                },
              ),
              ExpansionTile(
                title: const Text('Occurrence history'),
                children: [
                  ref
                      .watch(historyProvider(id))
                      .when(
                        loading: () => const LinearProgressIndicator(),
                        error: (_, _) => FailureView(
                          () => ref.invalidate(historyProvider(id)),
                        ),
                        data: (events) => Column(
                          children: [
                            for (final event in events)
                              ListTile(
                                title: Text(event.kind),
                                subtitle: Text(
                                  DateFormat.yMMMd().add_jm().format(
                                    DateTime.fromMillisecondsSinceEpoch(
                                      event.atUtc,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}
