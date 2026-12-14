/// Base exception used across repositories/services so the UI layer can
/// always show a friendly, human-readable message regardless of the
/// underlying cause (Firebase error, network error, OpenAI error, etc).
class AppException implements Exception {
  final String message;
  final String? code;

  const AppException(this.message, {this.code});

  factory AppException.network() =>
      const AppException('No internet connection. Please check your network and try again.', code: 'network');

  factory AppException.auth(String reason) => AppException(reason, code: 'auth');

  factory AppException.ai(String reason) => AppException(reason, code: 'ai');

  factory AppException.unknown([Object? error]) =>
      AppException('Something went wrong. Please try again.\n${error ?? ''}', code: 'unknown');

  @override
  String toString() => message;
}
