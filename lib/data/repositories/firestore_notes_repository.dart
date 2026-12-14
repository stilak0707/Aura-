import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/constants/app_constants.dart';
import '../../domain/repositories/notes_repository.dart';
import '../models/note_model.dart';

class FirestoreNotesRepository implements NotesRepository {
  final FirebaseFirestore _firestore;
  FirestoreNotesRepository({FirebaseFirestore? firestore}) : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _notes(String uid) => _firestore
      .collection(AppConstants.usersCollection)
      .doc(uid)
      .collection(AppConstants.notesCollection);

  @override
  Stream<List<NoteModel>> watchNotes(String uid) {
    return _notes(uid).orderBy('updatedAt', descending: true).snapshots().map(
          (snap) => snap.docs.map((d) => NoteModel.fromMap(d.data(), d.id)).toList(),
        );
  }

  @override
  Future<String> createNote(String uid, NoteModel note) async {
    final ref = await _notes(uid).add(note.toMap());
    return ref.id;
  }

  @override
  Future<void> updateNote(String uid, NoteModel note) async {
    await _notes(uid).doc(note.id).update(note.toMap());
  }

  @override
  Future<void> deleteNote(String uid, String noteId) async {
    await _notes(uid).doc(noteId).delete();
  }

  @override
  Future<void> togglePin(String uid, String noteId, bool pinned) async {
    await _notes(uid).doc(noteId).update({'isPinned': pinned});
  }
}
