import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/models/chat_model.dart';
import '../../providers/chat_provider.dart';
import '../../providers/core_providers.dart';

/// The core AI Chat screen. `chatId == 'new'` means "create a fresh chat
/// lazily on first message send" so the chat list isn't cluttered with
/// empty conversations.
class ChatDetailScreen extends ConsumerStatefulWidget {
  final String chatId;
  const ChatDetailScreen({super.key, required this.chatId});

  @override
  ConsumerState<ChatDetailScreen> createState() => _ChatDetailScreenState();
}

class _ChatDetailScreenState extends ConsumerState<ChatDetailScreen> {
  final _textController = TextEditingController();
  final _scrollController = ScrollController();
  String? _resolvedChatId;
  bool _voiceOutput = false;
  bool _isListening = false;

  @override
  void initState() {
    super.initState();
    _resolvedChatId = widget.chatId == 'new' ? null : widget.chatId;
  }

  Future<String> _ensureChat(String uid) async {
    if (_resolvedChatId != null) return _resolvedChatId!;
    final id = await ref.read(chatRepositoryProvider).createChat(uid);
    setState(() => _resolvedChatId = id);
    return id;
  }

  Future<void> _send(String uid, List<MessageModel> history) async {
    final text = _textController.text;
    if (text.trim().isEmpty) return;
    _textController.clear();
    final chatId = await _ensureChat(uid);
    await ref.read(chatControllerProvider.notifier).sendMessage(
          uid: uid,
          chatId: chatId,
          text: text,
          history: history,
          speakReply: _voiceOutput,
        );
    _scrollToBottom();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _toggleVoiceInput() async {
    final speech = ref.read(speechServiceProvider);
    if (_isListening) {
      await speech.stopListening();
      setState(() => _isListening = false);
      return;
    }
    final available = await speech.initialize();
    if (!available) return;
    setState(() => _isListening = true);
    await speech.startListening(
      onResult: (text, isFinal) {
        setState(() => _textController.text = text);
        if (isFinal) setState(() => _isListening = false);
      },
    );
  }

  @override
  void dispose() {
    _textController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider);
    if (user == null) return const SizedBox.shrink();
    final sendState = ref.watch(chatControllerProvider);

    final messagesAsync = _resolvedChatId == null
        ? const AsyncValue<List<MessageModel>>.data(<MessageModel>[])
        : ref.watch(messagesStreamProvider((uid: user.uid, chatId: _resolvedChatId!)));

    return Scaffold(
      appBar: AppBar(
        title: const Text('AURA'),
        actions: [
          IconButton(
            icon: Icon(_voiceOutput ? Icons.volume_up : Icons.volume_off),
            tooltip: 'Toggle voice replies',
            onPressed: () => setState(() => _voiceOutput = !_voiceOutput),
          ),
          IconButton(
            icon: const Icon(Icons.stop_circle_outlined),
            tooltip: 'Stop speaking',
            onPressed: () => ref.read(ttsServiceProvider).stop(),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: messagesAsync.when(
              data: (messages) {
                if (messages.isEmpty) {
                  return const Center(
                    child: Text('Ask AURA anything to get started ✨', style: TextStyle(color: AppColors.textMuted)),
                  );
                }
                WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
                return ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.all(16),
                  itemCount: messages.length,
                  itemBuilder: (context, i) => _MessageBubble(message: messages[i]),
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('Error: $e', style: const TextStyle(color: AppColors.error))),
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  IconButton(
                    icon: Icon(_isListening ? Icons.mic : Icons.mic_none, color: _isListening ? AppColors.error : null),
                    onPressed: _toggleVoiceInput,
                  ),
                  Expanded(
                    child: TextField(
                      controller: _textController,
                      minLines: 1,
                      maxLines: 5,
                      decoration: InputDecoration(
                        hintText: 'Message AURA...',
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide.none),
                        filled: true,
                        fillColor: AppColors.surfaceElevated,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    decoration: const BoxDecoration(gradient: AppColors.primaryGradient, shape: BoxShape.circle),
                    child: IconButton(
                      icon: sendState.isSending
                          ? const SizedBox(
                              height: 18, width: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                          : const Icon(Icons.send, color: Colors.white),
                      onPressed: sendState.isSending
                          ? null
                          : () => _send(user.uid, messagesAsync.value ?? const []),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  final MessageModel message;
  const _MessageBubble({required this.message});

  @override
  Widget build(BuildContext context) {
    final isUser = message.sender == MessageSender.user;
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 6),
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.78),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: isUser ? AppColors.userBubble : AppColors.aiBubble,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(18),
            topRight: const Radius.circular(18),
            bottomLeft: Radius.circular(isUser ? 18 : 4),
            bottomRight: Radius.circular(isUser ? 4 : 18),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            message.text.isEmpty
                ? const _TypingDots()
                : MarkdownBody(
                    data: message.text,
                    styleSheet: MarkdownStyleSheet(p: const TextStyle(color: AppColors.textPrimary, fontSize: 15)),
                  ),
            if (!isUser && message.text.isNotEmpty)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.copy, size: 16),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    onPressed: () => Clipboard.setData(ClipboardData(text: message.text)),
                  ),
                  const SizedBox(width: 12),
                  IconButton(
                    icon: const Icon(Icons.share, size: 16),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    onPressed: () => Share.share(message.text),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _TypingDots extends StatelessWidget {
  const _TypingDots();
  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      height: 20,
      width: 40,
      child: Center(
        child: SizedBox(height: 14, width: 14, child: CircularProgressIndicator(strokeWidth: 2)),
      ),
    );
  }
}
