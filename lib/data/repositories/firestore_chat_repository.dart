import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/constants/app_constants.dart';
import '../../core/errors/app_exception.dart';
import '../../domain/repositories/chat_repository.dart';
import '../models/chat_model.dart';

/// Firestore-backed chat storage.
/// Structure: users/{uid}/chats/{chatId}/messages/{messageId}
class FirestoreChatRepository implements ChatRepository {
  final FirebaseFirestore _firestore;
  FirestoreChatRepository({FirebaseFirestore? firestore}) : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _chats(String uid) => _firestore
      .collection(AppConstants.usersCollection)
      .doc(uid)
      .collection(AppConstants.chatsCollection);

  @override
  Stream<List<ChatModel>> watchChats(String uid) {
    return _chats(uid).orderBy('updatedAt', descending: true).snapshots().map(
          (snap) => snap.docs.map((d) => ChatModel.fromMap(d.data(), d.id)).toList(),
        );
  }

  @override
  Stream<List<MessageModel>> watchMessages(String uid, String chatId) {
    return _chats(uid)
        .doc(chatId)
        .collection(AppConstants.messagesSubcollection)
        .orderBy('timestamp')
        .snapshots()
        .map((snap) => snap.docs.map((d) => MessageModel.fromMap(d.data(), d.id)).toList());
  }

  @override
  Future<String> createChat(String uid, {String title = 'New Chat'}) async {
    try {
      final now = DateTime.now();
      final ref = await _chats(uid).add(
        ChatModel(id: '', title: title, createdAt: now, updatedAt: now).toMap(),
      );
      return ref.id;
    } catch (e) {
      throw AppException.unknown(e);
    }
  }

  @override
  Future<void> renameChat(String uid, String chatId, String title) async {
    await _chats(uid).doc(chatId).update({'title': title});
  }

  @override
  Future<void> deleteChat(String uid, String chatId) async {
    final chatRef = _chats(uid).doc(chatId);
    final messages = await chatRef.collection(AppConstants.messagesSubcollection).get();
    final batch = _firestore.batch();
    for (final doc in messages.docs) {
      batch.delete(doc.reference);
    }
    batch.delete(chatRef);
    await batch.commit();
  }

  @override
  Future<void> togglePinChat(String uid, String chatId, bool pinned) async {
    await _chats(uid).doc(chatId).update({'isPinned': pinned});
  }

  @override
  Future<void> addMessage(String uid, String chatId, MessageModel message) async {
    final chatRef = _chats(uid).doc(chatId);
    await chatRef.collection(AppConstants.messagesSubcollection).add(message.toMap());
    await chatRef.update({
      'updatedAt': DateTime.now().toIso8601String(),
      'lastMessagePreview': message.text.length > 80 ? '${message.text.substring(0, 80)}...' : message.text,
    });
  }

  @override
  Future<void> updateMessageText(String uid, String chatId, String messageId, String text) async {
    await _chats(uid)
        .doc(chatId)
        .collection(AppConstants.messagesSubcollection)
        .doc(messageId)
        .update({'text': text});
  }
}
