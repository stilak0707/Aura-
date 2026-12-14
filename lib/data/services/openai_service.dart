import 'dart:async';
import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import '../../core/errors/app_exception.dart';

/// Wraps OpenAI's Chat Completions API, including streaming (SSE) support
/// used by the AI Chat screen for token-by-token responses.
///
/// The API key is NEVER hardcoded — it is loaded from the .env file via
/// flutter_dotenv at runtime (see main.dart bootstrap).
class OpenAIService {
  final http.Client _client;
  static const _baseUrl = 'https://api.openai.com/v1/chat/completions';

  OpenAIService({http.Client? client}) : _client = client ?? http.Client();

  String get _apiKey => dotenv.env['OPENAI_API_KEY'] ?? '';
  String get _model => dotenv.env['OPENAI_MODEL'] ?? 'gpt-4o-mini';

  Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $_apiKey',
      };

  /// Streams response tokens as they arrive from OpenAI, so the UI can
  /// render a typing/streaming animation exactly like the spec requires.
  Stream<String> streamChatCompletion({
    required List<Map<String, String>> messages,
    String? systemPrompt,
  }) async* {
    if (_apiKey.isEmpty) {
      throw AppException.ai('OpenAI API key is missing. Add OPENAI_API_KEY to your .env file.');
    }

    final body = jsonEncode({
      'model': _model,
      'stream': true,
      'messages': [
        if (systemPrompt != null) {'role': 'system', 'content': systemPrompt},
        ...messages,
      ],
    });

    final request = http.Request('POST', Uri.parse(_baseUrl))
      ..headers.addAll(_headers)
      ..body = body;

    late http.StreamedResponse response;
    try {
      response = await _client.send(request).timeout(const Duration(seconds: 30));
    } catch (e) {
      throw AppException.network();
    }

    if (response.statusCode != 200) {
      final errBody = await response.stream.bytesToString();
      throw AppException.ai('OpenAI request failed (${response.statusCode}): $errBody');
    }

    final stream = response.stream.transform(utf8.decoder).transform(const LineSplitter());
    await for (final line in stream) {
      if (line.isEmpty || !line.startsWith('data: ')) continue;
      final payload = line.substring(6).trim();
      if (payload == '[DONE]') break;
      try {
        final json = jsonDecode(payload) as Map<String, dynamic>;
        final delta = json['choices']?[0]?['delta']?['content'] as String?;
        if (delta != null && delta.isNotEmpty) {
          yield delta;
        }
      } catch (_) {
        // Skip malformed SSE chunks rather than crashing the stream.
        continue;
      }
    }
  }

  /// Non-streaming helper used by the AI Tools (summarize, translate, etc.)
  /// where we want the full text at once rather than a live stream.
  Future<String> complete({required String prompt, String? systemPrompt}) async {
    if (_apiKey.isEmpty) {
      throw AppException.ai('OpenAI API key is missing. Add OPENAI_API_KEY to your .env file.');
    }
    final body = jsonEncode({
      'model': _model,
      'messages': [
        if (systemPrompt != null) {'role': 'system', 'content': systemPrompt},
        {'role': 'user', 'content': prompt},
      ],
    });

    http.Response response;
    try {
      response = await _client
          .post(Uri.parse(_baseUrl), headers: _headers, body: body)
          .timeout(const Duration(seconds: 30));
    } catch (e) {
      throw AppException.network();
    }

    if (response.statusCode != 200) {
      throw AppException.ai('OpenAI request failed (${response.statusCode}).');
    }

    final json = jsonDecode(response.body) as Map<String, dynamic>;
    return (json['choices']?[0]?['message']?['content'] as String?)?.trim() ?? '';
  }
}
