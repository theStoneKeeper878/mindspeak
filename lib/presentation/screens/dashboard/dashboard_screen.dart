import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';

import '../../../application/providers/journal_provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/emotion_utils.dart';
import '../../../domain/entities/weekly_stats.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statsAsync = ref.watch(weeklyStatsProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: SafeArea(
        child: statsAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('Error: $e')),
          data: (stats) => _DashboardContent(stats: stats, isDark: isDark),
        ),
      ),
    );
  }
}

class _DashboardContent extends StatelessWidget {
  final WeeklyStats stats;
  final bool isDark;
  const _DashboardContent({required this.stats, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Insights', style: Theme.of(context).textTheme.headlineMedium),
                const SizedBox(height: 4),
                Text('Your 7-day mood overview',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.textSecondary)),
                const SizedBox(height: 24),

                Row(children: [
                  Expanded(child: _StatCard(
                    emoji: '🔥', label: 'Streak',
                    value: '${stats.currentStreak}d',
                    color: AppColors.joy, isDark: isDark)),
                  const SizedBox(width: 12),
                  Expanded(child: _StatCard(
                    emoji: EmotionUtils.emoji(stats.dominantEmotion),
                    label: 'Top Mood',
                    value: EmotionUtils.label(stats.dominantEmotion),
                    color: EmotionUtils.color(stats.dominantEmotion),
                    isDark: isDark)),
                  const SizedBox(width: 12),
                  Expanded(child: _StatCard(
                    emoji: '📝', label: 'Entries',
                    value: '${stats.totalEntries}',
                    color: AppColors.hope, isDark: isDark)),
                ]),
                const SizedBox(height: 20),

                _WeeklyMessageCard(message: stats.weeklyMessage),
                const SizedBox(height: 24),

                _SectionHeader(title: 'Mood This Week', icon: Icons.show_chart_rounded),
                const SizedBox(height: 12),
                _MoodLineChart(dailyValence: stats.dailyValence, isDark: isDark),
                const SizedBox(height: 24),

                if (stats.emotionFrequency.isNotEmpty) ...[
                  _SectionHeader(title: 'Emotion Frequency', icon: Icons.bar_chart_rounded),
                  const SizedBox(height: 12),
                  _EmotionBarChart(frequency: stats.emotionFrequency, isDark: isDark),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final IconData icon;
  const _SectionHeader({required this.title, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      Icon(icon, color: AppColors.primary, size: 20),
      const SizedBox(width: 8),
      Text(title, style: Theme.of(context).textTheme.titleMedium),
    ]);
  }
}

class _StatCard extends StatelessWidget {
  final String emoji, label, value;
  final Color color;
  final bool isDark;
  const _StatCard({required this.emoji, required this.label,
      required this.value, required this.color, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: isDark ? AppColors.darkOutline : AppColors.outline),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(emoji, style: const TextStyle(fontSize: 22)),
        const SizedBox(height: 6),
        Text(value, style: Theme.of(context).textTheme.titleLarge
            ?.copyWith(color: color, fontSize: 20)),
        Text(label, style: Theme.of(context).textTheme.bodySmall
            ?.copyWith(color: AppColors.textSecondary)),
      ]),
    );
  }
}

class _WeeklyMessageCard extends StatelessWidget {
  final String message;
  const _WeeklyMessageCard({required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primary, AppColors.primaryLight],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(
          color: AppColors.primary.withOpacity(0.3),
          blurRadius: 16, offset: const Offset(0, 6))],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('✨ Weekly Reflection',
            style: TextStyle(color: Colors.white70, fontSize: 12,
                fontWeight: FontWeight.w600)),
        const SizedBox(height: 6),
        Text(message, style: const TextStyle(color: Colors.white,
            fontSize: 15, fontWeight: FontWeight.w600, height: 1.4)),
      ]),
    );
  }
}

class _MoodLineChart extends StatelessWidget {
  final List<double> dailyValence;
  final bool isDark;
  const _MoodLineChart({required this.dailyValence, required this.isDark});

  List<String> get _dayLabels {
    final now = DateTime.now();
    return List.generate(7, (i) {
      final d = now.subtract(Duration(days: 6 - i));
      return DateFormat('EEE').format(d);
    });
  }

  @override
  Widget build(BuildContext context) {
    final spots = dailyValence.asMap().entries
        .map((e) => FlSpot(e.key.toDouble(), EmotionUtils.valenceToY(e.value)))
        .toList();
    final gridColor = isDark ? AppColors.darkOutline : AppColors.outline;

    return Container(
      height: 200,
      padding: const EdgeInsets.fromLTRB(8, 16, 16, 8),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: isDark ? AppColors.darkOutline : AppColors.outline),
      ),
      child: LineChart(LineChartData(
        minY: 0, maxY: 10,
        gridData: FlGridData(
          show: true, drawVerticalLine: false, horizontalInterval: 2.5,
          getDrawingHorizontalLine: (_) => FlLine(color: gridColor, strokeWidth: 1)),
        titlesData: FlTitlesData(
          leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          bottomTitles: AxisTitles(sideTitles: SideTitles(
            showTitles: true, interval: 1,
            getTitlesWidget: (val, _) {
              final i = val.toInt();
              if (i < 0 || i >= 7) return const SizedBox();
              return Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(_dayLabels[i],
                    style: TextStyle(fontSize: 11,
                        color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
                        fontWeight: FontWeight.w600)),
              );
            },
          )),
        ),
        borderData: FlBorderData(show: false),
        lineBarsData: [LineChartBarData(
          spots: spots, isCurved: true, curveSmoothness: 0.35,
          color: AppColors.primary, barWidth: 3,
          dotData: FlDotData(show: true,
              getDotPainter: (_, __, ___, ____) => FlDotCirclePainter(
                radius: 5, color: AppColors.primary, strokeWidth: 2,
                strokeColor: isDark ? AppColors.darkSurface : Colors.white)),
          belowBarData: BarAreaData(show: true, gradient: LinearGradient(
            begin: Alignment.topCenter, end: Alignment.bottomCenter,
            colors: [AppColors.primary.withOpacity(0.25), AppColors.primary.withOpacity(0)])),
        )],
      )),
    );
  }
}

class _EmotionBarChart extends StatelessWidget {
  final Map<String, int> frequency;
  final bool isDark;
  const _EmotionBarChart({required this.frequency, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final sorted = frequency.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final top = sorted.take(6).toList();
    final maxVal = top.isEmpty ? 1 : top.first.value;

    return Container(
      height: 200,
      padding: const EdgeInsets.fromLTRB(8, 16, 16, 8),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: isDark ? AppColors.darkOutline : AppColors.outline),
      ),
      child: BarChart(BarChartData(
        alignment: BarChartAlignment.spaceAround,
        maxY: (maxVal + 1).toDouble(),
        gridData: FlGridData(
          show: true, drawVerticalLine: false, horizontalInterval: 1,
          getDrawingHorizontalLine: (_) => FlLine(
              color: isDark ? AppColors.darkOutline : AppColors.outline, strokeWidth: 1)),
        borderData: FlBorderData(show: false),
        titlesData: FlTitlesData(
          leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          bottomTitles: AxisTitles(sideTitles: SideTitles(
            showTitles: true,
            getTitlesWidget: (val, _) {
              final i = val.toInt();
              if (i < 0 || i >= top.length) return const SizedBox();
              return Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(EmotionUtils.emoji(top[i].key),
                    style: const TextStyle(fontSize: 16)),
              );
            },
          )),
        ),
        barGroups: top.asMap().entries.map((e) {
          final color = EmotionUtils.color(e.value.key);
          return BarChartGroupData(x: e.key, barRods: [
            BarChartRodData(
              toY: e.value.value.toDouble(),
              gradient: LinearGradient(
                begin: Alignment.bottomCenter, end: Alignment.topCenter,
                colors: [color, color.withOpacity(0.6)]),
              width: 28,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
            ),
          ]);
        }).toList(),
      )),
    );
  }
}
