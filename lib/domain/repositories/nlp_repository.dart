import '../entities/emotion_result.dart';

abstract class NlpRepository {
  /// Analyzes a transcript and returns an [EmotionResult].
  Future<EmotionResult> analyze(String transcript);
}
