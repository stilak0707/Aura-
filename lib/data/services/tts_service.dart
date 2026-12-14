import 'package:flutter_tts/flutter_tts.dart';

/// Wraps flutter_tts to give AURA a natural voice for AI responses.
/// Supports stop/continue/interrupt semantics required by the spec.
class TtsService {
  final FlutterTts _tts = FlutterTts();
  bool _isSpeaking = false;

  TtsService() {
    _tts.setStartHandler(() => _isSpeaking = true);
    _tts.setCompletionHandler(() => _isSpeaking = false);
    _tts.setCancelHandler(() => _isSpeaking = false);
  }

  bool get isSpeaking => _isSpeaking;

  Future<void> configure({double rate = 0.5, double pitch = 1.0, String? voiceName}) async {
    await _tts.setSpeechRate(rate);
    await _tts.setPitch(pitch);
    await _tts.setLanguage('en-US');
    if (voiceName != null) {
      await _tts.setVoice({'name': voiceName, 'locale': 'en-US'});
    }
  }

  Future<List<dynamic>> getAvailableVoices() async => await _tts.getVoices ?? [];

  Future<void> speak(String text) async {
    if (text.trim().isEmpty) return;
    await _tts.stop(); // Interrupt any current speech before starting new
    await _tts.speak(text);
  }

  Future<void> stop() async => _tts.stop();

  Future<void> pause() async => _tts.pause();
}
