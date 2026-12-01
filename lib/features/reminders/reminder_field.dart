import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/components.dart';
import '../../app/providers.dart';
import 'local_notifications.dart';

class ReminderField extends ConsumerWidget {
  const ReminderField({
    super.key,
    required this.minute,
    required this.onChanged,
    this.suggestedMinute,
  });
  final int? minute, suggestedMinute;
  final ValueChanged<int?> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final value = minute;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: const Icon(Icons.notifications_outlined),
      title: const Text('Reminder time'),
      subtitle: Text(
        value == null
            ? 'Off'
            : TimeOfDay(hour: value ~/ 60, minute: value % 60).format(context),
      ),
      trailing: value == null
          ? null
          : IconButton(
              tooltip: 'Remove reminder',
              icon: const Icon(Icons.close),
              onPressed: () => onChanged(null),
            ),
      onTap: () async {
        final initial = value ?? suggestedMinute;
        final time = await showTimePicker(
          context: context,
          helpText: 'Choose reminder time',
          initialTime: initial == null
              ? TimeOfDay.fromDateTime(
                  DateTime.now().add(const Duration(minutes: 10)),
                )
              : TimeOfDay(hour: initial ~/ 60, minute: initial % 60),
        );
        if (time == null || !context.mounted) return;
        onChanged(time.hour * 60 + time.minute);
        if (LocalReminders.supported) {
          final service = ref.read(localRemindersProvider);
          try {
            final allowed = await service.request();
            if (!context.mounted) return;
            ref.invalidate(reminderStatusProvider);
            if (!allowed) {
              message(
                context,
                'Allow notifications to receive this reminder.',
                action: SnackBarAction(
                  label: 'Settings',
                  onPressed: service.openSettings,
                ),
              );
            }
          } catch (_) {
            if (context.mounted) {
              message(
                context,
                'Could not enable reminders. Check Notifications in Settings.',
              );
            }
          }
        }
      },
    );
  }
}
