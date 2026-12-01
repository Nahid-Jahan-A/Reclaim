import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/components.dart';
import '../../app/providers.dart';
import '../../core/database/database.dart';
import '../reminders/local_notifications.dart';
import '../reminders/reminders.dart';
import '../reminders/reminder_field.dart';

const goalsList = [
  'Household routines',
  'Intentional phone use',
  'Starting tasks',
  'Rest',
  'Impulse management',
];

class SetupScreen extends ConsumerStatefulWidget {
  const SetupScreen({this.edit = false, super.key});
  final bool edit;
  @override
  ConsumerState<SetupScreen> createState() => _SetupState();
}

class _SetupState extends ConsumerState<SetupScreen> {
  int page = 0;
  late Set<String> goals;
  late Set<int> days;
  late int arrival, start, end;
  late String mode;
  bool saving = false;
  String firstTask = '';
  int? reminderMinute;
  @override
  void initState() {
    super.initState();
    final p = ref.read(preferenceProvider).requireValue;
    goals = (jsonDecode(p.goals) as List).cast<String>().toSet();
    days = (jsonDecode(p.workdays) as List).cast<int>().toSet();
    arrival = p.arrivalMinute;
    start = p.quietStart;
    end = p.quietEnd;
    mode = p.baselineMode;
    if (widget.edit) page = 1;
  }

  Future<void> finish({bool skip = false}) async {
    if (saving) return;
    setState(() => saving = true);
    await perform(context, () async {
      await ref
          .read(repositoryProvider)
          .saveSetup(
            PreferencesCompanion(
              onboardingDone: const Value(true),
              goals: Value(jsonEncode(goals.toList())),
              workdays: Value(jsonEncode(days.toList()..sort())),
              arrivalMinute: Value(arrival),
              quietStart: Value(start),
              quietEnd: Value(end),
              baselineMode: Value(mode),
            ),
            skip || widget.edit ? '' : firstTask,
            reminderMinute: reminderMinute,
          );
      if (mounted && widget.edit) context.pop();
    });
    if (mounted) setState(() => saving = false);
  }

  Widget time(String label, int min, ValueChanged<int> set) {
    final value = TimeOfDay(hour: min ~/ 60, minute: min % 60);
    return ListTile(
      title: Text(label),
      subtitle: Text(value.format(context)),
      leading: const Icon(Icons.schedule),
      onTap: () async {
        final r = await showTimePicker(context: context, initialTime: value);
        if (r != null && mounted) setState(() => set(r.hour * 60 + r.minute));
      },
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(widget.edit ? 'Planning preferences' : 'Reclaim'),
      actions: [
        if (!widget.edit)
          TextButton(
            onPressed: saving ? null : () => finish(skip: true),
            child: const Text('Skip'),
          ),
      ],
    ),
    body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text(
            [
              'Make room for a small step',
              'What would you like help with?',
              'Your usual day',
              'Your first task',
            ][page],
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 16),
          if (page == 0)
            const Text(
              'Plan a manageable day and make space for rest. Your tasks and preferences stay on this device.',
            ),
          if (page == 1)
            for (final goal in goalsList)
              CheckboxListTile(
                title: Text(goal),
                value: goals.contains(goal),
                onChanged: (v) => setState(() {
                  if (v!) {
                    goals.add(goal);
                  } else {
                    goals.remove(goal);
                  }
                }),
              ),
          if (page == 2) ...[
            const Text('Typical workdays'),
            Wrap(
              spacing: 6,
              children: [
                for (var i = 1; i <= 7; i++)
                  FilterChip(
                    label: Text(
                      ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'][i - 1],
                    ),
                    selected: days.contains(i),
                    onSelected: (v) => setState(() {
                      if (v) {
                        days.add(i);
                      } else {
                        days.remove(i);
                      }
                    }),
                  ),
              ],
            ),
            time('Arrive home', arrival, (v) => arrival = v),
            time('Quiet hours start', start, (v) => start = v),
            time('Quiet hours end', end, (v) => end = v),
            DropdownButtonFormField(
              initialValue: mode,
              decoration: const InputDecoration(
                labelText: 'Preferred intensity',
              ),
              items: [
                for (final m in ['recovery', 'balanced', 'productive'])
                  DropdownMenuItem(value: m, child: Text(m)),
              ],
              onChanged: (v) => setState(() => mode = v!),
            ),
          ],
          if (page == 3) ...[
            TextFormField(
              initialValue: firstTask,
              maxLength: 120,
              onChanged: (v) => firstTask = v,
              decoration: const InputDecoration(
                labelText: 'First task (optional)',
              ),
            ),
            ReminderField(
              minute: reminderMinute,
              onChanged: (v) => setState(() => reminderMinute = v),
            ),
          ],
          const SizedBox(height: 28),
          FilledButton(
            onPressed: saving
                ? null
                : page == 3 || widget.edit && page == 2
                ? finish
                : () => setState(() => page++),
            child: Text(
              page == 3
                  ? 'Open Today'
                  : widget.edit && page == 2
                  ? 'Save preferences'
                  : 'Continue',
            ),
          ),
          if (page > (widget.edit ? 1 : 0))
            TextButton(
              onPressed: () => setState(() => page--),
              child: const Text('Back'),
            ),
        ],
      ),
    ),
  );
}

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = ref.watch(preferenceProvider).requireValue;
    final repo = ref.read(repositoryProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          DropdownButtonFormField(
            initialValue: p.themeMode,
            decoration: const InputDecoration(labelText: 'Appearance'),
            items: [
              for (final mode in ThemeMode.values)
                DropdownMenuItem(
                  value: mode.name,
                  child: Text(switch (mode) {
                    ThemeMode.system => 'Use device appearance',
                    ThemeMode.dark => 'Dark',
                    ThemeMode.light => 'Light',
                  }),
                ),
            ],
            onChanged: (v) => perform(
              context,
              () => repo.savePreferences(
                PreferencesCompanion(themeMode: Value(v!)),
              ),
            ),
          ),
          ListTile(
            title: const Text('Planning preferences'),
            subtitle: Text('Goals, workdays, quiet hours · ${p.baselineMode}'),
            onTap: () => context.push('/settings/planning'),
          ),
          if (LocalReminders.supported) ...[
            const SectionTitle('Notifications'),
            ref
                .watch(reminderStatusProvider)
                .when(
                  loading: () => const LinearProgressIndicator(),
                  error: (_, _) => ListTile(
                    title: const Text('Could not sync reminders'),
                    trailing: TextButton(
                      onPressed: () => ref.invalidate(reminderStatusProvider),
                      child: const Text('Retry'),
                    ),
                  ),
                  data: (status) => Column(
                    children: [
                      ListTile(
                        leading: const Icon(Icons.notifications_outlined),
                        title: Text(
                          status.enabled
                              ? 'Task notifications are on'
                              : 'Enable task notifications',
                        ),
                        subtitle: Text(
                          status.enabled
                              ? '${status.scheduled} upcoming reminders queued. Open Reclaim periodically to refresh repeating reminders. Alerts are silent during quiet hours.'
                              : 'Allow Reclaim to show your saved reminders.',
                        ),
                        onTap: () => perform(context, () async {
                          final service = ref.read(localRemindersProvider);
                          if (status.enabled || !await service.request()) {
                            await service.openSettings();
                          }
                          if (context.mounted) {
                            ref.invalidate(reminderStatusProvider);
                          }
                        }),
                      ),
                      if (Platform.isAndroid && status.enabled && !status.exact)
                        ListTile(
                          title: const Text('Allow precise reminders'),
                          subtitle: const Text(
                            'Android may delay alerts while exact alarms are off.',
                          ),
                          onTap: () => perform(context, () async {
                            await ref
                                .read(localRemindersProvider)
                                .android!
                                .requestExactAlarmsPermission();
                            if (context.mounted) {
                              ref.invalidate(reminderStatusProvider);
                            }
                          }),
                        ),
                      if (status.enabled)
                        ListTile(
                          title: const Text('Send a test notification'),
                          onTap: () => perform(context, () async {
                            final now = TimeOfDay.now();
                            await ref
                                .read(localRemindersProvider)
                                .plugin
                                .show(
                                  id: 0,
                                  title: 'Reclaim reminders',
                                  body: 'Your test notification is ready.',
                                  notificationDetails: reminderDetails(
                                    isQuietMinute(
                                      now.hour * 60 + now.minute,
                                      p.quietStart,
                                      p.quietEnd,
                                    ),
                                  ),
                                );
                          }),
                        ),
                    ],
                  ),
                ),
          ],
          const SectionTitle('Privacy'),
          const Text(
            'Tasks are stored locally. Reclaim works without an account.',
          ),
          ListTile(
            leading: const Icon(Icons.delete_outline),
            title: const Text('Delete all Reclaim data'),
            onTap: () async {
              if (await confirm(
                    context,
                    'Delete all Reclaim data?',
                    'This permanently deletes tasks, history and preferences on this device.',
                    'Delete all data',
                  ) &&
                  context.mounted) {
                await perform(context, repo.reset);
              }
            },
          ),
        ],
      ),
    );
  }
}
