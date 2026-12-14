import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/models/reminder_model.dart';
import '../../providers/core_providers.dart';
import '../../providers/notes_reminders_provider.dart';
import '../../widgets/glass_card.dart';

class RemindersScreen extends ConsumerWidget {
  const RemindersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    if (user == null) return const SizedBox.shrink();
    final remindersAsync = ref.watch(remindersStreamProvider(user.uid));

    return Scaffold(
      appBar: AppBar(title: const Text('Reminders', style: TextStyle(fontWeight: FontWeight.bold))),
      body: remindersAsync.when(
        data: (reminders) {
          if (reminders.isEmpty) return const Center(child: Text('No reminders yet. Tap + to add one.'));
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: reminders.length,
            itemBuilder: (context, i) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _ReminderTile(uid: user.uid, reminder: reminders[i]),
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showReminderSheet(context, ref, user.uid),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _showReminderSheet(BuildContext context, WidgetRef ref, String uid, {ReminderModel? existing}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => _ReminderForm(uid: uid, existing: existing),
    );
  }
}

class _ReminderTile extends ConsumerWidget {
  final String uid;
  final ReminderModel reminder;
  const _ReminderTile({required this.uid, required this.reminder});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return GlassCard(
      child: Row(
        children: [
          Checkbox(
            value: reminder.isCompleted,
            onChanged: (v) => ref
                .read(remindersControllerProvider.notifier)
                .updateReminder(uid, reminder.copyWith(isCompleted: v ?? false)),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  reminder.title,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    decoration: reminder.isCompleted ? TextDecoration.lineThrough : null,
                  ),
                ),
                Text(
                  '${DateFormat('MMM d, h:mm a').format(reminder.dateTime)} · ${reminder.repeat.name}',
                  style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline, size: 20),
            onPressed: () => ref.read(remindersControllerProvider.notifier).deleteReminder(uid, reminder.id),
          ),
        ],
      ),
    );
  }
}

class _ReminderForm extends ConsumerStatefulWidget {
  final String uid;
  final ReminderModel? existing;
  const _ReminderForm({required this.uid, this.existing});

  @override
  ConsumerState<_ReminderForm> createState() => _ReminderFormState();
}

class _ReminderFormState extends ConsumerState<_ReminderForm> {
  late final TextEditingController _titleController;
  late final TextEditingController _descController;
  late DateTime _dateTime;
  late RepeatType _repeat;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.existing?.title ?? '');
    _descController = TextEditingController(text: widget.existing?.description ?? '');
    _dateTime = widget.existing?.dateTime ?? DateTime.now().add(const Duration(hours: 1));
    _repeat = widget.existing?.repeat ?? RepeatType.none;
  }

  Future<void> _pickDateTime() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _dateTime,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365 * 2)),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(_dateTime));
    if (time == null) return;
    setState(() => _dateTime = DateTime(date.year, date.month, date.day, time.hour, time.minute));
  }

  Future<void> _save() async {
    if (_titleController.text.trim().isEmpty) return;
    final controller = ref.read(remindersControllerProvider.notifier);
    if (widget.existing == null) {
      await controller.createReminder(
        widget.uid,
        ReminderModel(
          id: '',
          title: _titleController.text.trim(),
          description: _descController.text.trim(),
          dateTime: _dateTime,
          repeat: _repeat,
          createdAt: DateTime.now(),
        ),
      );
    } else {
      await controller.updateReminder(
        widget.uid,
        widget.existing!.copyWith(
          title: _titleController.text.trim(),
          description: _descController.text.trim(),
          dateTime: _dateTime,
          repeat: _repeat,
        ),
      );
    }
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 20, right: 20, top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(widget.existing == null ? 'New Reminder' : 'Edit Reminder',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          TextField(controller: _titleController, decoration: const InputDecoration(labelText: 'Title')),
          const SizedBox(height: 12),
          TextField(controller: _descController, decoration: const InputDecoration(labelText: 'Description'), maxLines: 2),
          const SizedBox(height: 12),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(DateFormat('MMM d, yyyy · h:mm a').format(_dateTime)),
            trailing: const Icon(Icons.calendar_today),
            onTap: _pickDateTime,
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: RepeatType.values
                .map((r) => ChoiceChip(
                      label: Text(r.name),
                      selected: _repeat == r,
                      onSelected: (_) => setState(() => _repeat = r),
                    ))
                .toList(),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(onPressed: _save, child: const Text('Save Reminder')),
          ),
        ],
      ),
    );
  }
}
