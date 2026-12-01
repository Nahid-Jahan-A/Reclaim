import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../app/components.dart';
import '../../app/providers.dart';
import '../../core/calendar.dart';
import '../../core/database/database.dart';
import '../reminders/reminder_field.dart';
import 'plan.dart';
import 'task.dart';

class TaskEditor extends ConsumerStatefulWidget {
  const TaskEditor({
    this.row,
    this.future = false,
    this.duplicate = false,
    this.initialTitle = '',
    this.initialReminder,
    super.key,
  });
  final Occurrence? row;
  final bool future, duplicate;
  final String initialTitle;
  final int? initialReminder;
  @override
  ConsumerState<TaskEditor> createState() => _TaskEditorState();
}

class _TaskEditorState extends ConsumerState<TaskEditor> {
  late TaskDraft initial;
  late String title, description, category, estimate, tiny, interval;
  late bool essential, private;
  late Priority priority;
  late Repeat repeat;
  LocalDate? date, end;
  int? minute;
  int? reminderMinute;
  String? fixedZoneId;
  late Set<int> weekdays;
  late List<String> steps;
  late Future<List<String>> categories;
  String? error;
  bool saving = false;
  bool get single =>
      widget.row != null &&
      !widget.future &&
      !widget.duplicate &&
      initial.repeat != Repeat.none;
  @override
  void initState() {
    super.initState();
    final repo = ref.read(repositoryProvider);
    categories = repo.categoryNames();
    initial =
        widget.row?.draft ??
        TaskDraft(
          title: widget.initialTitle,
          date: repo.clock.today,
          reminderMinute: widget.initialReminder,
        );
    title = initial.title;
    description = initial.description;
    category = initial.category;
    estimate = initial.estimate.toString();
    tiny = initial.tiny.toString();
    interval = initial.interval.toString();
    priority = initial.priority;
    essential = initial.essential;
    private = initial.private;
    final row = widget.row;
    date = row == null
        ? initial.date
        : row.localDate == null
        ? null
        : LocalDate.parse(row.localDate!);
    minute = initial.minute;
    reminderMinute = initial.reminderMinute;
    fixedZoneId = initial.fixedZoneId;
    repeat = initial.repeat;
    end = initial.end;
    weekdays = {...initial.weekdays};
    steps = [...initial.steps];
  }

  Future<void> pickDay(bool finish) async {
    final today = ref.read(repositoryProvider).clock.today.value;
    final start = (finish ? end ?? date : date)?.value ?? today;
    final selection = await showDatePicker(
      context: context,
      initialDate: start,
      firstDate: DateTime(1900),
      lastDate: DateTime(2200),
    );
    if (selection != null && mounted) {
      setState(() {
        if (finish) {
          end = LocalDate.fromFields(selection);
        } else {
          date = LocalDate.fromFields(selection);
        }
      });
    }
  }

  Future<void> save() async {
    if (saving) return;
    setState(() {
      saving = true;
      error = null;
    });
    try {
      final draft = TaskDraft(
        title: title,
        description: description,
        category: category,
        priority: priority,
        essential: essential,
        private: private,
        estimate: int.tryParse(estimate) ?? 0,
        tiny: int.tryParse(tiny) ?? 0,
        date:
            widget.future &&
                repeat == initial.repeat &&
                date?.toString() == widget.row?.localDate &&
                !widget.row!.isException
            ? initial.date
            : date,
        minute: minute,
        reminderMinute: reminderMinute,
        fixedZoneId: minute == null ? null : fixedZoneId,
        repeat: repeat,
        interval: int.tryParse(interval) ?? 0,
        weekdays: weekdays,
        end: single ? null : end,
        steps: steps,
      );
      final repo = ref.read(repositoryProvider);
      if (widget.row == null || widget.duplicate) {
        await repo.create(draft);
      } else {
        await repo.edit(widget.row!.id, draft, future: widget.future);
      }
      if (mounted) {
        if (context.canPop()) {
          context.pop();
        } else {
          context.go('/tasks');
        }
      }
    } catch (e) {
      if (mounted) setState(() => error = failureText(e));
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  Widget field(
    String label,
    String value,
    ValueChanged<String> changed, {
    int? limit,
    bool numeric = false,
    int lines = 1,
    Key? key,
  }) => TextFormField(
    key: key,
    initialValue: value,
    maxLength: limit,
    maxLines: lines,
    onChanged: changed,
    keyboardType: numeric ? TextInputType.number : null,
    decoration: InputDecoration(labelText: label),
  );
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(
        widget.duplicate
            ? 'Duplicate task'
            : widget.row == null
            ? 'New task'
            : widget.future
            ? 'Edit this and future'
            : 'Edit task',
      ),
    ),
    body: ListView(
      padding: const EdgeInsets.all(20),
      children: [
        field('Task title', title, (v) => title = v, limit: 120),
        field(
          'Description',
          description,
          (v) => description = v,
          lines: 2,
          limit: 2000,
        ),
        FutureBuilder(
          future: categories,
          builder: (context, data) => Autocomplete<String>(
            initialValue: TextEditingValue(text: category),
            optionsBuilder: (value) => (data.data ?? []).where(
              (s) => s.toLowerCase().contains(value.text.toLowerCase()),
            ),
            onSelected: (v) => category = v,
            fieldViewBuilder: (context, controller, node, submit) => TextField(
              controller: controller,
              focusNode: node,
              decoration: const InputDecoration(labelText: 'Category'),
              onChanged: (v) => category = v,
            ),
          ),
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField(
          initialValue: priority,
          decoration: const InputDecoration(labelText: 'Priority'),
          items: [
            for (final p in Priority.values)
              DropdownMenuItem(value: p, child: Text(p.name)),
          ],
          onChanged: (p) => setState(() => priority = p!),
        ),
        SwitchListTile(
          title: const Text('Essential task'),
          value: essential,
          onChanged: (v) => setState(() => essential = v),
        ),
        SwitchListTile(
          title: const Text('Private title'),
          subtitle: const Text('Use a generic title on shared surfaces.'),
          value: private,
          onChanged: (v) => setState(() => private = v),
        ),
        field(
          'Estimate in minutes',
          estimate,
          (v) => estimate = v,
          numeric: true,
        ),
        const SizedBox(height: 12),
        field('Tiny start in minutes', tiny, (v) => tiny = v, numeric: true),
        const SectionTitle('Schedule'),
        ListTile(
          title: Text(date?.toString() ?? 'Anytime'),
          leading: const Icon(Icons.event),
          onTap: () => pickDay(false),
          trailing: date != null && !single
              ? IconButton(
                  tooltip: 'Remove date',
                  icon: const Icon(Icons.close),
                  onPressed: () => setState(() {
                    date = null;
                    reminderMinute = null;
                    minute = null;
                    fixedZoneId = null;
                    repeat = Repeat.none;
                    end = null;
                  }),
                )
              : null,
        ),
        if (date != null)
          ListTile(
            title: Text(
              minute == null
                  ? 'No set time'
                  : TimeOfDay(
                      hour: minute! ~/ 60,
                      minute: minute! % 60,
                    ).format(context),
            ),
            leading: const Icon(Icons.schedule),
            onTap: () async {
              final time = await showTimePicker(
                context: context,
                initialTime: TimeOfDay(
                  hour: (minute ?? 1080) ~/ 60,
                  minute: (minute ?? 1080) % 60,
                ),
              );
              if (time != null && mounted) {
                setState(() => minute = time.hour * 60 + time.minute);
              }
            },
            trailing: minute == null
                ? null
                : IconButton(
                    tooltip: 'Clear time',
                    icon: const Icon(Icons.close),
                    onPressed: () => setState(() {
                      minute = null;
                      fixedZoneId = null;
                    }),
                  ),
          ),
        if (date != null)
          ReminderField(
            minute: reminderMinute,
            suggestedMinute: minute,
            onChanged: (v) => setState(() => reminderMinute = v),
          ),
        if (minute != null)
          ListTile(
            leading: const Icon(Icons.public),
            title: const Text('Timezone'),
            subtitle: Text(fixedZoneId ?? 'Follow device timezone'),
            onTap: () async {
              final zone = await showSearch<String>(
                context: context,
                delegate: _ZoneSearch(),
              );
              if (mounted && zone != null) {
                setState(() => fixedZoneId = zone.isEmpty ? null : zone);
              }
            },
          ),
        if (!single && date != null) ...[
          DropdownButtonFormField(
            initialValue: repeat,
            decoration: const InputDecoration(labelText: 'Repeat'),
            items: [
              for (final r in Repeat.values)
                DropdownMenuItem(
                  value: r,
                  child: Text(
                    r == Repeat.weekdays ? 'Selected weekdays' : r.name,
                  ),
                ),
            ],
            onChanged: (r) => setState(() {
              repeat = r!;
              if (r == Repeat.none) end = null;
            }),
          ),
          if (repeat != Repeat.none) ...[
            const SizedBox(height: 12),
            field(
              'Every N ${switch (repeat) {
                Repeat.daily => 'days',
                Repeat.monthly => 'months',
                _ => 'weeks',
              }}',
              interval,
              (v) => interval = v,
              numeric: true,
            ),
            if (repeat == Repeat.weekdays)
              Wrap(
                spacing: 4,
                children: [
                  for (var i = 1; i <= 7; i++)
                    FilterChip(
                      label: Text(
                        ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'][i -
                            1],
                      ),
                      selected: weekdays.contains(i),
                      onSelected: (v) => setState(() {
                        if (v) {
                          weekdays.add(i);
                        } else {
                          weekdays.remove(i);
                        }
                      }),
                    ),
                ],
              ),
            ListTile(
              title: Text(
                end == null ? 'No end date' : 'Ends ${end.toString()}',
              ),
              onTap: () => pickDay(true),
              trailing: end == null
                  ? null
                  : IconButton(
                      tooltip: 'Clear end date',
                      icon: const Icon(Icons.close),
                      onPressed: () => setState(() => end = null),
                    ),
            ),
          ],
        ],
        const SectionTitle('Steps'),
        for (var i = 0; i < steps.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              children: [
                Expanded(
                  child: field(
                    'Step ${i + 1}',
                    steps[i],
                    (v) => steps[i] = v,
                    key: ValueKey('$revision-$i'),
                  ),
                ),
                IconButton(
                  tooltip: 'Move step up',
                  onPressed: i == 0
                      ? null
                      : () => setState(() {
                          steps.insert(i - 1, steps.removeAt(i));
                          revision++;
                        }),
                  icon: const Icon(Icons.arrow_upward),
                ),
                IconButton(
                  tooltip: 'Remove step',
                  onPressed: () => setState(() {
                    steps.removeAt(i);
                    revision++;
                  }),
                  icon: const Icon(Icons.remove_circle_outline),
                ),
              ],
            ),
          ),
        TextButton.icon(
          onPressed: () => setState(() => steps.add('')),
          icon: const Icon(Icons.add),
          label: const Text('Add step'),
        ),
        if (error != null)
          Text(
            error!,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        const SizedBox(height: 12),
        FilledButton(
          onPressed: saving ? null : save,
          child: const Text('Save task'),
        ),
      ],
    ),
  );
  int revision = 0;
}

class _ZoneSearch extends SearchDelegate<String> {
  _ZoneSearch() : super(searchFieldLabel: 'Search city or timezone');
  final zones = tz.timeZoneDatabase.locations.keys.toList()..sort();
  @override
  List<Widget> buildActions(BuildContext context) => [
    if (query.isNotEmpty)
      IconButton(
        tooltip: 'Clear',
        onPressed: () => query = '',
        icon: const Icon(Icons.clear),
      ),
  ];
  @override
  Widget buildLeading(BuildContext context) =>
      BackButton(onPressed: () => Navigator.pop(context));
  @override
  Widget buildResults(BuildContext context) => buildSuggestions(context);
  @override
  Widget buildSuggestions(BuildContext context) {
    final search = query.trim().toLowerCase().replaceAll(' ', '_');
    final matches = zones
        .where((id) => id.toLowerCase().contains(search))
        .toList();
    return ListView.builder(
      itemCount: matches.length + 1,
      itemBuilder: (context, index) {
        if (index == 0) {
          return ListTile(
            title: const Text('Follow device timezone'),
            onTap: () => close(context, ''),
          );
        }
        final id = matches[index - 1];
        return ListTile(
          title: Text(id.replaceAll('_', ' ')),
          onTap: () => close(context, id),
        );
      },
    );
  }
}
