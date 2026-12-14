import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/models/note_model.dart';
import '../../providers/core_providers.dart';
import '../../providers/notes_reminders_provider.dart';
import '../../widgets/glass_card.dart';
import 'note_editor_screen.dart';

class NotesScreen extends ConsumerStatefulWidget {
  const NotesScreen({super.key});

  @override
  ConsumerState<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends ConsumerState<NotesScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider);
    if (user == null) return const SizedBox.shrink();
    final notesAsync = ref.watch(notesStreamProvider(user.uid));

    return Scaffold(
      appBar: AppBar(title: const Text('Notes', style: TextStyle(fontWeight: FontWeight.bold))),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: TextField(
              onChanged: (v) => setState(() => _query = v.toLowerCase()),
              decoration: const InputDecoration(hintText: 'Search notes...', prefixIcon: Icon(Icons.search)),
            ),
          ),
          Expanded(
            child: notesAsync.when(
              data: (notes) {
                final filtered = notes
                    .where((n) => n.title.toLowerCase().contains(_query) || n.content.toLowerCase().contains(_query))
                    .toList()
                  ..sort((a, b) => b.isPinned == a.isPinned ? 0 : (b.isPinned ? 1 : -1));
                if (filtered.isEmpty) {
                  return const Center(child: Text('No notes yet. Tap + to create one.'));
                }
                return GridView.builder(
                  padding: const EdgeInsets.all(16),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 0.85,
                  ),
                  itemCount: filtered.length,
                  itemBuilder: (context, i) => _NoteCard(uid: user.uid, note: filtered[i]),
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('Error: $e')),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const NoteEditorScreen()),
        ),
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _NoteCard extends ConsumerWidget {
  final String uid;
  final NoteModel note;
  const _NoteCard({required this.uid, required this.note});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return GlassCard(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => NoteEditorScreen(note: note)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(width: 12, height: 12, decoration: BoxDecoration(color: Color(note.colorValue), shape: BoxShape.circle)),
              InkWell(
                onTap: () => ref.read(notesControllerProvider.notifier).togglePin(uid, note.id, !note.isPinned),
                child: Icon(note.isPinned ? Icons.push_pin : Icons.push_pin_outlined, size: 16),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(note.title.isEmpty ? 'Untitled' : note.title,
              maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          Expanded(
            child: Text(note.content, maxLines: 5, overflow: TextOverflow.ellipsis, style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
          ),
          Text(note.folder, style: const TextStyle(color: AppColors.textMuted, fontSize: 10)),
        ],
      ),
    );
  }
}
