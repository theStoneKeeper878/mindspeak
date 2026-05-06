import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants/app_constants.dart';
import '../../domain/entities/emotion_result.dart';
import '../../domain/repositories/nlp_repository.dart';

class ClaudeNlpRepository implements NlpRepository {
  final Dio _dio;

  ClaudeNlpRepository({Dio? dio})
      : _dio = dio ??
            Dio(BaseOptions(
              connectTimeout: const Duration(seconds: 10),
              receiveTimeout: const Duration(seconds: 20),
            ));

  static const _systemPrompt =
      'You are an empathetic emotional wellness assistant. Analyze the '
      'following spoken journal entry and return ONLY valid JSON. '
      'Never include explanation, markdown, or extra text.';

  String _buildUserPrompt(String transcript) => '''
Analyze this journal entry transcript and return JSON with:
- primary_emotion: one of [joy, calm, sadness, anxiety, anger, frustration, gratitude, loneliness, hope, neutral]
- emotion_intensity: integer 1-10
- secondary_emotions: array of up to 3 emotion strings
- valence: float -1.0 to 1.0 (negative to positive)
- one_line_insight: 1 sentence, warm and non-clinical
- wellness_suggestion: specific actionable nudge (15 words or fewer)
- keywords: top 3 meaningful words or phrases from the entry

Transcript: $transcript''';

  @override
  Future<EmotionResult> analyze(String transcript) async {
    final prefs = await SharedPreferences.getInstance();
    final apiKey = prefs.getString(AppConstants.prefApiKey) ?? '';

    if (apiKey.isEmpty) {
      return _fallbackAnalysis(transcript);
    }

    Exception? lastError;
    for (int attempt = 0; attempt < AppConstants.maxRetryAttempts; attempt++) {
      try {
        if (attempt > 0) {
          await Future.delayed(
            Duration(milliseconds: AppConstants.retryBaseDelayMs * (1 << attempt)),
          );
        }

        final response = await _dio.post(
          AppConstants.claudeApiUrl,
          options: Options(headers: {
            'x-api-key': apiKey,
            'anthropic-version': AppConstants.claudeApiVersion,
            'content-type': 'application/json',
          }),
          data: jsonEncode({
            'model': AppConstants.claudeModel,
            'max_tokens': 512,
            'system': _systemPrompt,
            'messages': [
              {'role': 'user', 'content': _buildUserPrompt(transcript)},
            ],
          }),
        );

        final content = response.data['content'] as List<dynamic>;
        final text = (content.first as Map<String, dynamic>)['text'] as String;
        final cleaned = _extractJson(text);
        final json = jsonDecode(cleaned) as Map<String, dynamic>;
        final result = EmotionResult.fromJson(json);

        if (result.isValid) return result;
        return EmotionResult.fallback();
      } on DioException catch (e) {
        lastError = e;
      } catch (e) {
        lastError = Exception(e.toString());
      }
    }

    // All retries failed — return local fallback
    return _fallbackAnalysis(transcript);
  }

  String _extractJson(String text) {
    // Strip any accidental markdown fences
    final cleaned = text.replaceAll(RegExp(r'```json|```'), '').trim();
    final start = cleaned.indexOf('{');
    final end = cleaned.lastIndexOf('}');
    if (start != -1 && end != -1 && end > start) {
      return cleaned.substring(start, end + 1);
    }
    return cleaned;
  }

  EmotionResult _fallbackAnalysis(String transcript) {
    // Very simple keyword-based local fallback
    final lower = transcript.toLowerCase();
    String emotion = 'neutral';
    double valence = 0.0;

    if (_contains(lower, ['happy', 'great', 'wonderful', 'joy', 'excited', 'love'])) {
      emotion = 'joy'; valence = 0.7;
    } else if (_contains(lower, ['calm', 'peaceful', 'relax', 'serene', 'quiet'])) {
      emotion = 'calm'; valence = 0.4;
    } else if (_contains(lower, ['sad', 'unhappy', 'cry', 'miss', 'hurt', 'lonely'])) {
      emotion = 'sadness'; valence = -0.6;
    } else if (_contains(lower, ['anxious', 'worry', 'stress', 'nervous', 'scared', 'afraid'])) {
      emotion = 'anxiety'; valence = -0.5;
    } else if (_contains(lower, ['angry', 'furious', 'rage', 'mad', 'hate'])) {
      emotion = 'anger'; valence = -0.7;
    } else if (_contains(lower, ['grateful', 'thankful', 'appreciate', 'blessed'])) {
      emotion = 'gratitude'; valence = 0.8;
    } else if (_contains(lower, ['hope', 'better', 'improve', 'looking forward'])) {
      emotion = 'hope'; valence = 0.5;
    }

    final suggestion = AppConstants.fallbackSuggestions[
        transcript.length % AppConstants.fallbackSuggestions.length];

    return EmotionResult(
      primaryEmotion: emotion,
      intensity: 5,
      secondaryEmotions: [],
      valence: valence,
      insight: 'You took a moment to check in with yourself — that takes courage.',
      wellnessSuggestion: suggestion,
      keywords: [],
    );
  }

  bool _contains(String text, List<String> words) =>
      words.any((w) => text.contains(w));
}
