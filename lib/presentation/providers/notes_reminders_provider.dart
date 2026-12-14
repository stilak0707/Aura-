import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/note_model.dart';
import '../../data/models/reminder_model.dart';
import 'core_providers.dart';

final notesStreamProvider =
    StreamProvider.family<List<NoteModel>, String>((ref, uid) {
  return ref.watch(notesRepositoryProvider).watchNotes(uid);
});

class NotesController extends StateNotifier<AsyncValue<void>> {
  final Ref ref;

  NotesController(this.ref) : super(const AsyncValue.data(null));

  Future<void> createNote(String uid, NoteModel note) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(
      () => ref.read(notesRepositoryProvider).createNote(uid, note),
    );
  }

  Future<void> updateNote(String uid, NoteModel note) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(
      () => ref.read(notesRepositoryProvider).updateNote(uid, note),
    );
  }

  Future<void> deleteNote(String uid, String noteId) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(
      () => ref.read(notesRepositoryProvider).deleteNote(uid, noteId),
    );
  }

  Future<void> togglePin(
    String uid,
    String noteId,
    bool pinned,
  ) async {
    await ref
        .read(notesRepositoryProvider)
        .togglePin(uid, noteId, pinned);
  }
}

final notesControllerProvider =
    StateNotifierProvider<NotesController, AsyncValue<void>>(
  (ref) => NotesController(ref),
);

final remindersStreamProvider =
    StreamProvider.family<List<ReminderModel>, String>((ref, uid) {
  return ref.watch(remindersRepositoryProvider).watchReminders(uid);
});

class RemindersController extends StateNotifier<AsyncValue<void>> {
  final Ref ref;

  RemindersController(this.ref) : super(const AsyncValue.data(null));

  Future<void> createReminder(
    String uid,
    ReminderModel reminder,
  ) async {
    state = const AsyncValue.loading();

    state = await AsyncValue.guard(() async {
      await ref
          .read(remindersRepositoryProvider)
          .createReminder(uid, reminder);

      await ref
          .read(notificationServiceProvider)
          .showNotification(
            reminder.title,
            reminder.description,
          );
    });
  }

  Future<void> updateReminder(
    String uid,
    ReminderModel reminder,
  ) async {
    state = const AsyncValue.loading();

    state = await AsyncValue.guard(
      () => ref
          .read(remindersRepositoryProvider)
          .updateReminder(uid, reminder),
    );
  }

  Future<void> deleteReminder(
    String uid,
    String reminderId,
  ) async {
    state = const AsyncValue.loading();

    state = await AsyncValue.guard(() async {
      await ref
          .read(remindersRepositoryProvider)
          .deleteReminder(uid, reminderId);
    });
  }
}

final remindersControllerProvider =
    StateNotifierProvider<RemindersController, AsyncValue<void>>(
  (ref) => RemindersController(ref),
);