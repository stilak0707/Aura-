import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../providers/core_providers.dart';
import '../../providers/chat_provider.dart';
import '../../../data/models/chat_model.dart';

/// Hands-free Voice Assistant experience: listens continuously, sends the
/// transcript to AURA once the user pauses, then speaks the reply and
/// automatically starts listening again (conversation mode), until the
/// user taps Stop. Interrupting mid-speech cancels playback immediately.
class VoiceAssistantScreen extends ConsumerStatefulWidget {
  const VoiceAssistantScreen({super.key});

  @override
  ConsumerState<VoiceAssistantScreen> createState() => _VoiceAssistantScreenState();
}

class _VoiceAssistantScreenState extends ConsumerState<VoiceAssistantScreen> {
  bool _isActive = false;
  bool _isListening = false;
  bool _isThinking = false;
  String _transcript = '';
  String? _chatId;

  Future<void> _toggleConversationMode() async {
    if (_isActive) {
      await ref.read(speechServiceProvider).stopListening();
      await ref.read(ttsServiceProvider).stop();
      setState(() {
        _isActive = false;
        _isListening = false;
      });
      return;
    }
    setState(() => _isActive = true);
    await _listenOnce();
  }

  Future<void> _listenOnce() async {
    final speech = ref.read(speechServiceProvider);
    final available = await speech.initialize();
    if (!available || !mounted) return;
    setState(() {
      _isListening = true;
      _transcript = '';
    });
    await speech.startListening(
      onResult: (text, isFinal) {
        setState(() => _transcript = text);
        if (isFinal && text.trim().isNotEmpty) _handleFinalTranscript(text);
      },
    );
  }

  Future<void> _handleFinalTranscript(String text) async {
    if (!mounted) return;
    setState(() {
      _isListening = false;
      _isThinking = true;
    });

    final user = ref.read(currentUserProvider);
    if (user == null) return;
    _chatId ??= await ref.read(chatRepositoryProvider).createChat(user.uid, title: 'Voice Session');

    await ref.read(chatControllerProvider.notifier).sendMessage(
          uid: user.uid,
          chatId: _chatId!,
          text: text,
          history: const <MessageModel>[],
          speakReply: true,
        );

    if (!mounted) return;
    setState(() => _isThinking = false);

    // Continue the hands-free loop if still active.
    if (_isActive) await _listenOnce();
  }

  @override
  void dispose() {
    ref.read(speechServiceProvider).cancel();
    ref.read(ttsServiceProvider).stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Voice Assistant')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            GestureDetector(
              onTap: _toggleConversationMode,
              child: Container(
                height: 160,
                width: 160,
                decoration: const BoxDecoration(gradient: AppColors.primaryGradient, shape: BoxShape.circle),
                child: Icon(_isActive ? Icons.mic : Icons.mic_none, color: Colors.white, size: 64),
              ).animate(target: _isListening ? 1 : 0).scale(
                    begin: const Offset(1, 1),
                    end: const Offset(1.12, 1.12),
                    duration: 500.ms,
                    curve: Curves.easeInOut,
                  ),
            ),
            const SizedBox(height: 32),
            Text(
              _isThinking
                  ? 'Thinking...'
                  : _isListening
                      ? 'Listening...'
                      : _isActive
                          ? 'Tap to stop'
                          : 'Tap to start hands-free mode',
              style: const TextStyle(color: AppColors.textSecondary, fontSize: 16),
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Text(
                _transcript,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
