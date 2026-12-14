import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_constants.dart';
import '../../providers/auth_provider.dart';
import '../../providers/core_providers.dart';
import '../../widgets/glass_card.dart';

/// Simple settings persisted locally via Hive (no need for Firestore round
/// trips for local device preferences like theme or voice speed).
final themeModeProvider = StateProvider<ThemeMode>((ref) => ThemeMode.dark);
final voiceSpeedProvider = StateProvider<double>((ref) => 0.5);
final notificationsEnabledProvider = StateProvider<bool>((ref) => true);

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    final voiceSpeed = ref.watch(voiceSpeedProvider);
    final notificationsEnabled = ref.watch(notificationsEnabledProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings', style: TextStyle(fontWeight: FontWeight.bold))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          GlassCard(
            child: SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Dark Mode'),
              value: themeMode == ThemeMode.dark,
              onChanged: (v) => ref.read(themeModeProvider.notifier).state = v ? ThemeMode.dark : ThemeMode.light,
            ),
          ),
          const SizedBox(height: 12),
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Voice Speed'),
                Slider(
                  value: voiceSpeed,
                  min: 0.1,
                  max: 1.0,
                  onChanged: (v) {
                    ref.read(voiceSpeedProvider.notifier).state = v;
                    ref.read(ttsServiceProvider).configure(rate: v);
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          GlassCard(
            child: SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Push Notifications'),
              value: notificationsEnabled,
              onChanged: (v) => ref.read(notificationsEnabledProvider.notifier).state = v,
            ),
          ),
          const SizedBox(height: 12),
          GlassCard(
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.cleaning_services_outlined),
              title: const Text('Clear Cache'),
              onTap: () async {
                await Hive.box(AppConstants.chatCacheBox).clear();
                await Hive.box(AppConstants.notesCacheBox).clear();
                await Hive.box(AppConstants.remindersCacheBox).clear();
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Cache cleared')));
                }
              },
            ),
          ),
          const SizedBox(height: 12),
          GlassCard(
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.logout, color: Colors.redAccent),
              title: const Text('Logout', style: TextStyle(color: Colors.redAccent)),
              onTap: () async {
                await ref.read(authControllerProvider.notifier).signOut();
                if (context.mounted) context.go('/login');
              },
            ),
          ),
        ],
      ),
    );
  }
}
