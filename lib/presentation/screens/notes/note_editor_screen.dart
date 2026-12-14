import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/models/note_model.dart';
import '../../providers/core_providers.dart';
import '../../providers/notes_reminders_provider.dart';

const _noteColors = [0xFF7C4DFF, 0xFF00E5FF, 0xFF35D28A, 0xFFFFB020, 0xFFFF5C7A];

class NoteEditorScreen extends ConsumerStatefulWidget {
  final NoteModel? note;
  const NoteEditorScreen({super.key, this.note});

  @override
  ConsumerState<NoteEditorScreen> createState() => _NoteEditorScreenState();
}

class _NoteEditorScreenState extends ConsumerState<NoteEditorScreen> {
  late final TextEditingController _titleController;
  late final TextEditingController _contentController;
  late final TextEditingController _folderController;
  late int _color;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.note?.title ?? '');
    _contentController = TextEditingController(text: widget.note?.content ?? '');
    _folderController = TextEditingController(text: widget.note?.folder ?? 'General');
    _color = widget.note?.colorValue ?? _noteColors.first;
  }

  Future<void> _save(String uid) async {
    final controller = ref.read(notesControllerProvider.notifier);
    if (widget.note == null) {
      final note = NoteModel(
        id: '',
        title: _titleController.text.trim(),
        content: _contentController.text.trim(),
        folder: _folderController.text.trim().isEmpty ? 'General' : _folderController.text.trim(),
        colorValue: _color,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
      await controller.createNote(uid, note);
    } else {
      final updated = widget.note!.copyWith(
        title: _titleController.text.trim(),
        content: _contentController.text.trim(),
        folder: _folderController.text.trim(),
        colorValue: _color,
      );
      await controller.updateNote(uid, updated);
    }
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.note == null ? 'New Note' : 'Edit Note'),
        actions: [
          if (widget.note != null)
            IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: () async {
                await ref.read(notesControllerProvider.notifier).deleteNote(user!.uid, widget.note!.id);
                if (mounted) Navigator.of(context).pop();
              },
            ),
          IconButton(
            icon: const Icon(Icons.check),
            onPressed: user == null ? null : () => _save(user.uid),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _titleController,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              decoration: const InputDecoration(hintText: 'Title', border: InputBorder.none, filled: false),
            ),
            TextField(
              controller: _folderController,
              style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
              decoration: const InputDecoration(hintText: 'Folder', border: InputBorder.none, filled: false),
            ),
            const SizedBox(height: 8),
            Row(
              children: _noteColors
                  .map((c) => Padding(
                        padding: const EdgeInsets.only(right: 10),
                        child: InkWell(
                          onTap: () => setState(() => _color = c),
                          child: CircleAvatar(
                            radius: 14,
                            backgroundColor: Color(c),
                            child: _color == c ? const Icon(Icons.check, size: 14, color: Colors.white) : null,
                          ),
                        ),
                      ))
                  .toList(),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: TextField(
                controller: _contentController,
                maxLines: null,
                expands: true,
                textAlignVertical: TextAlignVertical.top,
                decoration: const InputDecoration(hintText: 'Start typing...', border: InputBorder.none, filled: false),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
