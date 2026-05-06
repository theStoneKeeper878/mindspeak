import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utils/emotion_utils.dart';
import '../../data/models/journal_entry.dart';
import '../../domain/entities/weekly_stats.dart';
import 'repository_providers.dart';

// ── Journal list provider ─────────────────────────────────────────────────────

final journalEntriesProvider =
    FutureProvider<List<JournalEntry>>((ref) async {
  return ref.watch(journalRepositoryProvider).getAll();
});

final journalFilterProvider = StateProvider<String>((ref) => 'all');

final filteredJournalProvider =
    FutureProvider<List<JournalEntry>>((ref) async {
  final filter = ref.watch(journalFilterProvider);
  return ref.watch(journalRepositoryProvider).filterByEmotion(filter);
});

// ── Weekly stats provider ─────────────────────────────────────────────────────

final weeklyStatsProvider = FutureProvider<WeeklyStats>((ref) async {
  ref.watch(journalEntriesProvider); // invalidate when entries change
  final repo = ref.read(journalRepositoryProvider);
  final all = await repo.getAll();

  if (all.isEmpty) return WeeklyStats.empty();

  final now = DateTime.now();
  final sevenDaysAgo = now.subtract(const Duration(days: 7));
  final weekEntries =
      all.where((e) => e.createdAt.isAfter(sevenDaysAgo)).toList();

  // Daily valence: last 7 days
  final dailyValence = List.filled(7, 0.0);
  final dayCounts = List.filled(7, 0);
  for (final entry in weekEntries) {
    final daysAgo = now.difference(entry.createdAt).inDays;
    if (daysAgo < 7) {
      dailyValence[6 - daysAgo] += entry.valence;
      dayCounts[6 - daysAgo]++;
    }
  }
  for (int i = 0; i < 7; i++) {
    if (dayCounts[i] > 0) dailyValence[i] /= dayCounts[i];
  }

  // Emotion frequency
  final freq = <String, int>{};
  for (final e in weekEntries) {
    freq[e.primaryEmotion] = (freq[e.primaryEmotion] ?? 0) + 1;
  }

  final dominant = freq.isEmpty
      ? 'neutral'
      : freq.entries.reduce((a, b) => a.value > b.value ? a : b).key;

  // Streak
  int streak = 0;
  DateTime day = DateTime(now.year, now.month, now.day);
  while (true) {
    final hasEntry = all.any((e) {
      final d = DateTime(e.createdAt.year, e.createdAt.month, e.createdAt.day);
      return d == day;
    });
    if (!hasEntry) break;
    streak++;
    day = day.subtract(const Duration(days: 1));
  }

  final avgValence = dailyValence.where((v) => v != 0).isEmpty
      ? 0.0
      : dailyValence.where((v) => v != 0).reduce((a, b) => a + b) /
          dailyValence.where((v) => v != 0).length;

  return WeeklyStats(
    emotionFrequency: freq,
    dailyValence: dailyValence,
    currentStreak: streak,
    dominantEmotion: dominant,
    weeklyMessage: EmotionUtils.weeklyMessage(dominant, avgValence),
    totalEntries: all.length,
  );
});
