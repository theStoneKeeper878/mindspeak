class EmotionResult {
  final String primaryEmotion;
  final int intensity;
  final List<String> secondaryEmotions;
  final double valence;
  final String insight;
  final String wellnessSuggestion;
  final List<String> keywords;

  const EmotionResult({
    required this.primaryEmotion,
    required this.intensity,
    required this.secondaryEmotions,
    required this.valence,
    required this.insight,
    required this.wellnessSuggestion,
    required this.keywords,
  });

  factory EmotionResult.fromJson(Map<String, dynamic> json) {
    return EmotionResult(
      primaryEmotion: (json['primary_emotion'] as String? ?? 'neutral').toLowerCase(),
      intensity: (json['emotion_intensity'] as num?)?.toInt() ?? 5,
      secondaryEmotions: (json['secondary_emotions'] as List<dynamic>?)
              ?.map((e) => e.toString().toLowerCase())
              .toList() ??
          [],
      valence: (json['valence'] as num?)?.toDouble() ?? 0.0,
      insight: json['one_line_insight'] as String? ?? '',
      wellnessSuggestion: json['wellness_suggestion'] as String? ?? '',
      keywords: (json['keywords'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
    );
  }

  factory EmotionResult.fallback() {
    return const EmotionResult(
      primaryEmotion: 'neutral',
      intensity: 5,
      secondaryEmotions: [],
      valence: 0.0,
      insight: 'You took a moment to check in with yourself — that takes courage.',
      wellnessSuggestion: 'Take 4 slow deep breaths right now.',
      keywords: [],
    );
  }

  bool get isValid =>
      primaryEmotion.isNotEmpty &&
      intensity >= 1 &&
      intensity <= 10 &&
      valence >= -1.0 &&
      valence <= 1.0 &&
      insight.isNotEmpty &&
      wellnessSuggestion.isNotEmpty;
}
