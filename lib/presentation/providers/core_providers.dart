import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repositories/firebase_auth_repository.dart';
import '../../data/repositories/firestore_chat_repository.dart';
import '../../data/repositories/firestore_notes_repository.dart';
import '../../data/repositories/firestore_reminders_repository.dart';
import '../../data/services/openai_service.dart';
import '../../data/services/speech_service.dart';
import '../../data/services/tts_service.dart';
import '../../data/services/notification_service.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/repositories/chat_repository.dart';
import '../../domain/repositories/notes_repository.dart';
import '../../domain/repositories/reminders_repository.dart';
import '../../data/models/user_model.dart';

/// This file is the app's dependency-injection root. Every repository and
/// service is provided as an abstraction so screens/providers depend on
/// interfaces (testable, swappable) rather than concrete Firebase classes.

final authRepositoryProvider = Provider<AuthRepository>((ref) => FirebaseAuthRepository());
final chatRepositoryProvider = Provider<ChatRepository>((ref) => FirestoreChatRepository());
final notesRepositoryProvider = Provider<NotesRepository>((ref) => FirestoreNotesRepository());
final remindersRepositoryProvider = Provider<RemindersRepository>((ref) => FirestoreRemindersRepository());

final openAIServiceProvider = Provider<OpenAIService>((ref) => OpenAIService());
final speechServiceProvider = Provider<SpeechService>((ref) => SpeechService());
final ttsServiceProvider = Provider<TtsService>((ref) => TtsService());
final notificationServiceProvider = Provider<NotificationService>((ref) => NotificationService());

/// Streams the current auth state across the whole app; screens react to
/// this to decide whether to show Auth flow or the main app shell.
final authStateProvider = StreamProvider<UserModel?>((ref) {
  return ref.watch(authRepositoryProvider).authStateChanges;
});

/// Convenience provider for "who is logged in right now" without needing
/// to unwrap AsyncValue everywhere.
final currentUserProvider = Provider<UserModel?>((ref) {
  return ref.watch(authStateProvider).value;
});
