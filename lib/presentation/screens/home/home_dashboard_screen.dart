import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_colors.dart';
import '../../providers/core_providers.dart';
import '../../providers/chat_provider.dart';
import '../../providers/notes_reminders_provider.dart';
import '../../widgets/glass_card.dart';

class HomeDashboardScreen extends ConsumerWidget {
  const HomeDashboardScreen({super.key});

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good Morning';
    if (hour < 17) return 'Good Afternoon';
    return 'Good Evening';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final now = DateTime.now();

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.all(20),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('${_greeting()},',
                                style: const TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 15)),
                            Text(
                              user?.name.split(' ').first ?? 'there',
                              style: const TextStyle(
                                  fontSize: 24, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ),
                      CircleAvatar(
                        radius: 24,
                        backgroundColor: AppColors.surfaceElevated,
                        backgroundImage: user?.photoUrl != null
                            ? NetworkImage(user!.photoUrl!)
                            : null,
                        child: user?.photoUrl == null
                            ? const Icon(Icons.person)
                            : null,
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${DateFormat('EEEE, MMM d').format(now)} · ${DateFormat('h:mm a').format(now)}',
                    style: const TextStyle(
                        color: AppColors.textMuted, fontSize: 13),
                  ),
                  const SizedBox(height: 20),
                  const TextField(
                    decoration: InputDecoration(
                      hintText: 'Search chats, notes, reminders...',
                      prefixIcon: Icon(Icons.search),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: _QuickActionCard(
                          icon: Icons.auto_awesome,
                          label: 'Ask AURA',
                          gradient: AppColors.primaryGradient,
                          onTap: () => context.push('/chats'),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: _QuickActionCard(
                          icon: Icons.mic_rounded,
                          label: 'Voice Assistant',
                          gradient: const LinearGradient(
                              colors: [AppColors.info, AppColors.primaryStart]),
                          onTap: () => context.push('/voice-assistant'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 28),
                  _SectionHeader(
                      title: 'Recent Chats',
                      onSeeAll: () => context.push('/chats')),
                  const SizedBox(height: 12),
                  if (user != null) _RecentChatsPreview(uid: user.uid),
                  const SizedBox(height: 28),
                  _SectionHeader(
                      title: 'Notes', onSeeAll: () => context.push('/notes')),
                  const SizedBox(height: 12),
                  if (user != null) _NotesPreview(uid: user.uid),
                  const SizedBox(height: 28),
                  _SectionHeader(
                      title: 'Upcoming Reminders',
                      onSeeAll: () => context.push('/reminders')),
                  const SizedBox(height: 12),
                  if (user != null) _RemindersPreview(uid: user.uid),
                  const SizedBox(height: 80),
                ]),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/voice-assistant'),
        backgroundColor: AppColors.primaryStart,
        child: const Icon(Icons.mic_rounded, color: Colors.white),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final VoidCallback onSeeAll;
  const _SectionHeader({required this.title, required this.onSeeAll});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
        TextButton(onPressed: onSeeAll, child: const Text('See all')),
      ],
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final Gradient gradient;
  final VoidCallback onTap;
  const _QuickActionCard(
      {required this.icon,
      required this.label,
      required this.gradient,
      required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 22),
        decoration: BoxDecoration(
            gradient: gradient, borderRadius: BorderRadius.circular(20)),
        child: Column(
          children: [
            Icon(icon, color: Colors.white, size: 28),
            const SizedBox(height: 8),
            Text(label,
                style: const TextStyle(
                    color: Colors.white, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}

class _RecentChatsPreview extends ConsumerWidget {
  final String uid;
  const _RecentChatsPreview({required this.uid});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final chatsAsync = ref.watch(chatsStreamProvider(uid));
    return chatsAsync.when(
      data: (chats) {
        if (chats.isEmpty) {
          return _emptyState(context, 'No chats yet. Ask AURA anything!');
        }
        final recent = chats.take(3).toList();
        return Column(
          children: recent
              .map((c) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: GlassCard(
                      onTap: () => context.push('/chat/${c.id}'),
                      child: Row(
                        children: [
                          const Icon(Icons.chat_bubble_outline, size: 20),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(c.title,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w600)),
                                if (c.lastMessagePreview.isNotEmpty)
                                  Text(c.lastMessagePreview,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                          color: AppColors.textMuted,
                                          fontSize: 12)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ))
              .toList(),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => const Text('Could not load chats',
          style: TextStyle(color: AppColors.error)),
    );
  }
}

class _NotesPreview extends ConsumerWidget {
  final String uid;
  const _NotesPreview({required this.uid});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notesAsync = ref.watch(notesStreamProvider(uid));
    return notesAsync.when(
      data: (notes) {
        if (notes.isEmpty) return _emptyState(context, 'No notes yet.');
        return SizedBox(
          height: 100,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: notes.take(5).length,
            separatorBuilder: (context, index) => const SizedBox(width: 10),
            itemBuilder: (context, i) {
              final note = notes[i];
              return SizedBox(
                width: 160,
                child: GlassCard(
                  onTap: () => context.push('/notes/${note.id}'),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(note.title.isEmpty ? 'Untitled' : note.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.w600)),
                      const SizedBox(height: 6),
                      Text(note.content,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              color: AppColors.textMuted, fontSize: 12)),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => const Text('Could not load notes',
          style: TextStyle(color: AppColors.error)),
    );
  }
}

class _RemindersPreview extends ConsumerWidget {
  final String uid;
  const _RemindersPreview({required this.uid});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final remindersAsync = ref.watch(remindersStreamProvider(uid));
    return remindersAsync.when(
      data: (reminders) {
        final upcoming =
            reminders.where((r) => !r.isCompleted).take(3).toList();
        if (upcoming.isEmpty) {
          return _emptyState(context, 'No upcoming reminders.');
        }
        return Column(
          children: upcoming
              .map((r) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: GlassCard(
                      child: Row(
                        children: [
                          const Icon(Icons.alarm,
                              size: 20, color: AppColors.warning),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(r.title,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w600)),
                          ),
                          Text(DateFormat('MMM d, h:mm a').format(r.dateTime),
                              style: const TextStyle(
                                  color: AppColors.textMuted, fontSize: 12)),
                        ],
                      ),
                    ),
                  ))
              .toList(),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => const Text('Could not load reminders',
          style: TextStyle(color: AppColors.error)),
    );
  }
}

Widget _emptyState(BuildContext context, String message) {
  return GlassCard(
    child: Center(
      child: Text(message, style: const TextStyle(color: AppColors.textMuted)),
    ),
  );
}
