class WeeklyStats {
  final Map<String, int> emotionFrequency;
  final List<double> dailyValence; // 7 values, index 0 = oldest
  final int currentStreak;
  final String dominantEmotion;
  final String weeklyMessage;
  final int totalEntries;

  const WeeklyStats({
    required this.emotionFrequency,
    required this.dailyValence,
    required this.currentStreak,
    required this.dominantEmotion,
    required this.weeklyMessage,
    required this.totalEntries,
  });

  factory WeeklyStats.empty() {
    return const WeeklyStats(
      emotionFrequency: {},
      dailyValence: [0, 0, 0, 0, 0, 0, 0],
      currentStreak: 0,
      dominantEmotion: 'neutral',
      weeklyMessage: 'Start speaking to see your mood trends here.',
      totalEntries: 0,
    );
  }

  double get avgValence {
    final nonZero = dailyValence.where((v) => v != 0).toList();
    if (nonZero.isEmpty) return 0;
    return nonZero.reduce((a, b) => a + b) / nonZero.length;
  }
}
