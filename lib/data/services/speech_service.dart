import 'package:speech_to_text/speech_to_text.dart' as stt;

/// Wraps `speech_to_text` for voice input across the app (chat mic button,
/// Voice Assistant screen, and voice notes).
class SpeechService {
  final stt.SpeechToText _speech = stt.SpeechToText();
  bool _isInitialized = false;

  Future<bool> initialize() async {
    if (_isInitialized) return true;
    _isInitialized = await _speech.initialize(
      onError: (error) => print('Speech recognition error: $error'),
      onStatus: (status) => print('Speech recognition status: $status'),
    );
    return _isInitialized;
  }

  bool get isListening => _speech.isListening;
  bool get isAvailable => _speech.isAvailable;

  /// Starts listening; `onResult` fires continuously with partial and final
  /// transcriptions so the UI can show live captions ("wake word ready"
  /// architecture: a wake-word detector can call this same entry point).
  Future<void> startListening({
    required void Function(String text, bool isFinal) onResult,
    Duration listenFor = const Duration(seconds: 30),
    Duration pauseFor = const Duration(seconds: 4),
  }) async {
    if (!_isInitialized) await initialize();
    await _speech.listen(
      onResult: (result) => onResult(result.recognizedWords, result.finalResult),
      listenFor: listenFor,
      pauseFor: pauseFor,
      partialResults: true,
      cancelOnError: true,
    );
  }

  Future<void> stopListening() async => _speech.stop();
  Future<void> cancel() async => _speech.cancel();
}
