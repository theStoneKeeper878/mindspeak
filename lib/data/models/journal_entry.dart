import 'package:hive/hive.dart';

part 'journal_entry.g.dart';

@HiveType(typeId: 0)
class JournalEntry extends HiveObject {
  @HiveField(0)
  late String id;

  @HiveField(1)
  late DateTime createdAt;

  @HiveField(2)
  late String transcript;

  @HiveField(3)
  late String primaryEmotion;

  @HiveField(4)
  late int emotionIntensity;

  @HiveField(5)
  late List<String> secondaryEmotions;

  @HiveField(6)
  late double valence;

  @HiveField(7)
  late String insight;

  @HiveField(8)
  late String wellnessSuggestion;

  @HiveField(9)
  late List<String> keywords;

  @HiveField(10)
  late int durationSeconds;

  JournalEntry({
    required this.id,
    required this.createdAt,
    required this.transcript,
    required this.primaryEmotion,
    required this.emotionIntensity,
    required this.secondaryEmotions,
    required this.valence,
    required this.insight,
    required this.wellnessSuggestion,
    required this.keywords,
    required this.durationSeconds,
  });

  String get transcriptPreview {
    if (transcript.length <= 120) return transcript;
    return '${transcript.substring(0, 120)}…';
  }
}
