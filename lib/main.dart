import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'core/constants/app_constants.dart';
import 'core/theme/app_theme.dart';
import 'presentation/app_router.dart';
import 'presentation/providers/core_providers.dart';
import 'presentation/screens/settings/settings_screen.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Load secrets from .env (never hardcode API keys).
  await dotenv.load(fileName: '.env');

  // Firebase must be initialized before any Firebase service is touched.
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Local offline cache (notes/reminders/chat) for offline support.
  await Hive.initFlutter();
  await Hive.openBox(AppConstants.chatCacheBox);
  await Hive.openBox(AppConstants.notesCacheBox);
  await Hive.openBox(AppConstants.remindersCacheBox);
  await Hive.openBox(AppConstants.settingsBox);

  runApp(const ProviderScope(child: AuraApp()));
}

class AuraApp extends ConsumerWidget {
  const AuraApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    final themeMode = ref.watch(themeModeProvider);

    // Kick off push-notification registration once, at app start.
    ref.listen(currentUserProvider, (previous, next) {
      if (previous == null && next != null) {
        ref.read(notificationServiceProvider).initialize();
      }
    });

    return MaterialApp.router(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      themeMode: themeMode,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      routerConfig: router,
    );
  }
}
