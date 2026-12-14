import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/chat_model.dart';
import 'core_providers.dart';

/// Streams the list of chats for the current user (used by Chat History /
/// search / pinned chats UI).
final chatsStreamProvider = StreamProvider.family<List<ChatModel>, String>((ref, uid) {
  return ref.watch(chatRepositoryProvider).watchChats(uid);
});

/// Streams messages for a specific chat.
final messagesStreamProvider =
    StreamProvider.family<List<MessageModel>, ({String uid, String chatId})>((ref, args) {
  return ref.watch(chatRepositoryProvider).watchMessages(args.uid, args.chatId);
});

class ChatSendState {
  final bool isSending;
  final String? error;
  const ChatSendState({this.isSending = false, this.error});
}

/// Handles sending a user message, streaming the AI reply token-by-token
/// into Firestore (so it's persisted + visible live), and speaking it
/// aloud via TTS when voice mode is enabled.
class ChatController extends StateNotifier<ChatSendState> {
  final Ref ref;
  ChatController(this.ref) : super(const ChatSendState());

  Future<void> sendMessage({
    required String uid,
    required String chatId,
    required String text,
    required List<MessageModel> history,
    bool speakReply = false,
  }) async {
    if (text.trim().isEmpty) return;
    state = const ChatSendState(isSending: true);
    final chatRepo = ref.read(chatRepositoryProvider);
    final openAI = ref.read(openAIServiceProvider);
    final tts = ref.read(ttsServiceProvider);

    final userMessage = MessageModel(
      id: '',
      text: text.trim(),
      sender: MessageSender.user,
      timestamp: DateTime.now(),
    );
    await chatRepo.addMessage(uid, chatId, userMessage);

    // Placeholder AI message that we update as tokens stream in, giving the
    // "typing animation" / streaming response UX required by the spec.
    var aiMessage = MessageModel(
      id: '',
      text: '',
      sender: MessageSender.ai,
      timestamp: DateTime.now(),
      isStreaming: true,
    );
    await chatRepo.addMessage(uid, chatId, aiMessage);

    // Fetch the id Firestore just assigned by re-reading the latest message.
    // In production this could instead use a doc().set() pattern to know
    // the id upfront; kept simple here for clarity.
    final latest = await chatRepo.watchMessages(uid, chatId).first;
    final aiDocId = latest.isNotEmpty ? latest.last.id : '';

    final conversation = [
      ...history.map((m) => {
            'role': m.sender == MessageSender.user ? 'user' : 'assistant',
            'content': m.text,
          }),
      {'role': 'user', 'content': text.trim()},
    ];

    try {
      final buffer = StringBuffer();
      await for (final token in openAI.streamChatCompletion(
        messages: conversation,
        systemPrompt:
            'You are AURA, a warm, sharp, and concise personal AI assistant. Keep answers helpful and well-formatted with Markdown when useful.',
      )) {
        buffer.write(token);
        if (aiDocId.isNotEmpty) {
          await chatRepo.updateMessageText(uid, chatId, aiDocId, buffer.toString());
        }
      }
      if (speakReply && buffer.isNotEmpty) {
        await tts.speak(buffer.toString());
      }
      state = const ChatSendState(isSending: false);
    } catch (e) {
      state = ChatSendState(isSending: false, error: e.toString());
      if (aiDocId.isNotEmpty) {
        await chatRepo.updateMessageText(
          uid,
          chatId,
          aiDocId,
          "Sorry, I couldn't reach the AI service. ${e.toString()}",
        );
      }
    }
  }
}

final chatControllerProvider = StateNotifierProvider<ChatController, ChatSendState>(
  (ref) => ChatController(ref),
);
