class AppConstants {
  AppConstants._();

  static const String appName = 'AURA';
  static const String appTagline = 'Your Intelligent Personal Assistant';

  // Firestore collection names
  static const String usersCollection = 'users';
  static const String chatsCollection = 'chats';
  static const String messagesSubcollection = 'messages';
  static const String notesCollection = 'notes';
  static const String remindersCollection = 'reminders';

  // Hive box names (local cache / offline support)
  static const String chatCacheBox = 'chat_cache_box';
  static const String notesCacheBox = 'notes_cache_box';
  static const String remindersCacheBox = 'reminders_cache_box';
  static const String settingsBox = 'settings_box';

  // Shared padding/radius
  static const double screenPadding = 20.0;
  static const double cardRadius = 20.0;
  static const double buttonRadius = 16.0;
}
