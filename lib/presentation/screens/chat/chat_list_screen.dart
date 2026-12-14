import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/models/chat_model.dart';
import '../../providers/chat_provider.dart';
import '../../providers/core_providers.dart';

class ChatListScreen extends ConsumerStatefulWidget {
  const ChatListScreen({super.key});

  @override
  ConsumerState<ChatListScreen> createState() => _ChatListScreenState();
}

class _ChatListScreenState extends ConsumerState<ChatListScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider);
    if (user == null) return const SizedBox.shrink();
    final chatsAsync = ref.watch(chatsStreamProvider(user.uid));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Chats', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: TextField(
              onChanged: (v) => setState(() => _query = v.toLowerCase()),
              decoration: const InputDecoration(hintText: 'Search chats...', prefixIcon: Icon(Icons.search)),
            ),
          ),
          Expanded(
            child: chatsAsync.when(
              data: (chats) {
                final filtered = chats.where((c) => c.title.toLowerCase().contains(_query)).toList()
                  ..sort((a, b) => b.isPinned == a.isPinned ? 0 : (b.isPinned ? 1 : -1));
                if (filtered.isEmpty) {
                  return const Center(child: Text('No conversations yet. Tap + to start chatting with AURA.'));
                }
                return ListView.builder(
                  itemCount: filtered.length,
                  itemBuilder: (context, i) => _ChatTile(uid: user.uid, chat: filtered[i]),
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('Error loading chats: $e')),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/chat/new'),
        icon: const Icon(Icons.add),
        label: const Text('New Chat'),
      ),
    );
  }
}

class _ChatTile extends ConsumerWidget {
  final String uid;
  final ChatModel chat;
  const _ChatTile({required this.uid, required this.chat});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Dismissible(
      key: ValueKey(chat.id),
      direction: DismissDirection.endToStart,
      background: Container(
        color: AppColors.error,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      onDismissed: (_) => ref.read(chatRepositoryProvider).deleteChat(uid, chat.id),
      child: ListTile(
        onTap: () => context.push('/chat/${chat.id}'),
        leading: CircleAvatar(
          backgroundColor: AppColors.surfaceElevated,
          child: Icon(chat.isPinned ? Icons.push_pin : Icons.chat_bubble_outline, size: 18),
        ),
        title: Text(chat.title, maxLines: 1, overflow: TextOverflow.ellipsis),
        subtitle: Text(
          chat.lastMessagePreview.isEmpty ? 'No messages yet' : chat.lastMessagePreview,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: PopupMenuButton<String>(
          onSelected: (value) async {
            final repo = ref.read(chatRepositoryProvider);
            if (value == 'pin') {
              await repo.togglePinChat(uid, chat.id, !chat.isPinned);
            } else if (value == 'rename') {
              final controller = TextEditingController(text: chat.title);
              final newTitle = await showDialog<String>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text('Rename Chat'),
                  content: TextField(controller: controller, autofocus: true),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
                    TextButton(onPressed: () => Navigator.pop(ctx, controller.text), child: const Text('Save')),
                  ],
                ),
              );
              if (newTitle != null && newTitle.trim().isNotEmpty) {
                await repo.renameChat(uid, chat.id, newTitle.trim());
              }
            } else if (value == 'delete') {
              await repo.deleteChat(uid, chat.id);
            }
          },
          itemBuilder: (context) => [
            PopupMenuItem(value: 'pin', child: Text(chat.isPinned ? 'Unpin' : 'Pin')),
            const PopupMenuItem(value: 'rename', child: Text('Rename')),
            const PopupMenuItem(value: 'delete', child: Text('Delete')),
          ],
        ),
      ),
    );
  }
}
