import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/components.dart';
import '../../app/providers.dart';
import '../tasks/plan.dart';
import '../tasks/task.dart';
import 'reminders.dart';

class ReminderActionScreen extends ConsumerStatefulWidget {
  const ReminderActionScreen(this.tap, {super.key});
  final ReminderTap tap;
  @override
  ConsumerState<ReminderActionScreen> createState() => _ReminderActionState();
}

class _ReminderActionState extends ConsumerState<ReminderActionScreen> {
  bool saving = false;
  int minutes = 10;
  Future<void> confirmAction() async {
    if (saving) return;
    setState(() => saving = true);
    try {
      final applied = await ref
          .read(repositoryProvider)
          .applyReminderAction(widget.tap, minutes: minutes);
      if (!mounted) return;
      final text = !applied
          ? 'This reminder has changed.'
          : switch (widget.tap.action!) {
              ReminderAction.start => 'Task started.',
              ReminderAction.complete => 'Task completed.',
              ReminderAction.snooze => 'Reminder snoozed for $minutes minutes.',
            };
      message(context, text);
      context.go('/occurrences/${widget.tap.occurrenceId}');
    } catch (e) {
      if (mounted) message(context, failureText(e));
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final action = widget.tap.action!;
    return Scaffold(
      appBar: AppBar(title: const Text('Task reminder')),
      body: ref
          .watch(occurrencesProvider)
          .when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (_, _) =>
                FailureView(() => ref.invalidate(occurrencesProvider)),
            data: (rows) {
              final row = rows
                  .where((r) => r.id == widget.tap.occurrenceId)
                  .firstOrNull;
              if (row == null ||
                  !row.open ||
                  row.draft.reminderMinute == null) {
                return Center(
                  child: TextButton(
                    onPressed: () => context.go('/today'),
                    child: const Text('Reminder unavailable · Open Today'),
                  ),
                );
              }
              return ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  Text(
                    row.draft.title,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 16),
                  if (action == ReminderAction.snooze)
                    Wrap(
                      spacing: 8,
                      children: [
                        for (final delay in reminderSnoozeMinutes)
                          ChoiceChip(
                            label: Text('$delay min'),
                            selected: delay == minutes,
                            onSelected: saving
                                ? null
                                : (_) => setState(() => minutes = delay),
                          ),
                      ],
                    ),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: saving ? null : confirmAction,
                    child: Text(switch (action) {
                      ReminderAction.start => 'Start without timer',
                      ReminderAction.complete => 'Mark done',
                      ReminderAction.snooze => 'Snooze for $minutes min',
                    }),
                  ),
                ],
              );
            },
          ),
    );
  }
}
