import '../../data/models/note_model.dart';

abstract class NotesRepository {
  Stream<List<NoteModel>> watchNotes(String uid);
  Future<String> createNote(String uid, NoteModel note);
  Future<void> updateNote(String uid, NoteModel note);
  Future<void> deleteNote(String uid, String noteId);
  Future<void> togglePin(String uid, String noteId, bool pinned);
}
