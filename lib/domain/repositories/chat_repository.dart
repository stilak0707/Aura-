import '../../data/models/chat_model.dart';

abstract class ChatRepository {
  Stream<List<ChatModel>> watchChats(String uid);
  Stream<List<MessageModel>> watchMessages(String uid, String chatId);
  Future<String> createChat(String uid, {String title = 'New Chat'});
  Future<void> renameChat(String uid, String chatId, String title);
  Future<void> deleteChat(String uid, String chatId);
  Future<void> togglePinChat(String uid, String chatId, bool pinned);
  Future<void> addMessage(String uid, String chatId, MessageModel message);
  Future<void> updateMessageText(String uid, String chatId, String messageId, String text);
}
