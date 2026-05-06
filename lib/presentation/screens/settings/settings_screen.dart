import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';

import '../../../application/providers/journal_provider.dart';
import '../../../application/providers/repository_providers.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  bool _notificationsEnabled = false;
  TimeOfDay _reminderTime = const TimeOfDay(hour: 20, minute: 0);
  int _maxDuration = AppConstants.defaultMaxDurationSeconds;
  String _apiKey = '';
  bool _showApiKey = false;
  final _apiKeyController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadPrefs();
  }

  Future<void> _loadPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _notificationsEnabled = prefs.getBool(AppConstants.prefNotificationsEnabled) ?? false;
      final h = prefs.getInt(AppConstants.prefNotificationHour) ?? 20;
      final m = prefs.getInt(AppConstants.prefNotificationMinute) ?? 0;
      _reminderTime = TimeOfDay(hour: h, minute: m);
      _maxDuration = prefs.getInt(AppConstants.prefMaxRecordingDuration) ??
          AppConstants.defaultMaxDurationSeconds;
      _apiKey = prefs.getString(AppConstants.prefApiKey) ?? '';
      _apiKeyController.text = _apiKey;
    });
  }

  Future<void> _savePrefs() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(AppConstants.prefNotificationsEnabled, _notificationsEnabled);
    await prefs.setInt(AppConstants.prefNotificationHour, _reminderTime.hour);
    await prefs.setInt(AppConstants.prefNotificationMinute, _reminderTime.minute);
    await prefs.setInt(AppConstants.prefMaxRecordingDuration, _maxDuration);
    await prefs.setString(AppConstants.prefApiKey, _apiKeyController.text.trim());
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _reminderTime,
    );
    if (picked != null) {
      setState(() => _reminderTime = picked);
      await _savePrefs();
      if (_notificationsEnabled) await _scheduleNotification();
    }
  }

  Future<void> _scheduleNotification() async {
    final plugin = FlutterLocalNotificationsPlugin();
    await plugin.initialize(const InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      iOS: DarwinInitializationSettings(),
    ));
    await plugin.cancel(0);
    if (!_notificationsEnabled) return;

    await plugin.periodicallyShow(
      0,
      'Time for MindSpeak 💙',
      'Take a moment to speak your thoughts.',
      RepeatInterval.daily,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'mindspeak_daily', 'Daily Reminder',
          channelDescription: 'Daily wellness check-in reminder',
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
        ),
        iOS: DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.inexact,
    );
  }

  Future<void> _exportCsv() async {
    try {
      final entries = await ref.read(journalRepositoryProvider).getAll();
      if (entries.isEmpty) {
        _showSnack('No entries to export.');
        return;
      }

      final buffer = StringBuffer();
      buffer.writeln('id,date,primary_emotion,intensity,valence,keywords,transcript');
      for (final e in entries) {
        final row = [
          e.id,
          e.createdAt.toIso8601String(),
          e.primaryEmotion,
          e.emotionIntensity,
          e.valence,
          e.keywords.join(';'),
          '"${e.transcript.replaceAll('"', '""')}"',
        ].join(',');
        buffer.writeln(row);
      }

      final dir = await getApplicationDocumentsDirectory();
      final file = File('${dir.path}/mindspeak_export.csv');
      await file.writeAsString(buffer.toString());
      _showSnack('Exported to ${file.path}');
    } catch (e) {
      _showSnack('Export failed: $e');
    }
  }

  Future<void> _clearAllData() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Clear All Data?'),
        content: const Text(
            'This will permanently delete all your journal entries. This cannot be undone.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete Everything'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await ref.read(journalRepositoryProvider).clearAll();
      ref.invalidate(journalEntriesProvider);
      ref.invalidate(weeklyStatsProvider);
      _showSnack('All data cleared.');
    }
  }

  void _showSnack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(msg), behavior: SnackBarBehavior.floating));
  }

  @override
  void dispose() {
    _apiKeyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Settings', style: Theme.of(context).textTheme.headlineMedium),
                    const SizedBox(height: 4),
                    Text('Personalise your experience',
                        style: Theme.of(context).textTheme.bodyMedium
                            ?.copyWith(color: AppColors.textSecondary)),
                    const SizedBox(height: 28),

                    // ── Notifications ─────────────────────────────────────
                    _SectionLabel(label: 'NOTIFICATIONS'),
                    _SettingsCard(isDark: isDark, children: [
                      SwitchListTile.adaptive(
                        title: const Text('Daily Reminder'),
                        subtitle: const Text('Get a gentle nudge to check in'),
                        value: _notificationsEnabled,
                        activeColor: AppColors.primary,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                        onChanged: (v) async {
                          setState(() => _notificationsEnabled = v);
                          await _savePrefs();
                          await _scheduleNotification();
                        },
                      ),
                      if (_notificationsEnabled) ...[
                        const Divider(height: 1, indent: 16, endIndent: 16),
                        ListTile(
                          leading: const Icon(Icons.access_time_rounded,
                              color: AppColors.primary),
                          title: const Text('Reminder Time'),
                          trailing: Text(
                            _reminderTime.format(context),
                            style: TextStyle(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w700),
                          ),
                          onTap: _pickTime,
                        ),
                      ],
                    ]),
                    const SizedBox(height: 20),

                    // ── Recording ─────────────────────────────────────────
                    _SectionLabel(label: 'RECORDING'),
                    _SettingsCard(isDark: isDark, children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Max Duration',
                                style: Theme.of(context).textTheme.titleSmall),
                            const SizedBox(height: 8),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: [60, 180, 300].map((s) {
                                final label = s == 60 ? '1 min' : s == 180 ? '3 min' : '5 min';
                                final selected = _maxDuration == s;
                                return GestureDetector(
                                  onTap: () async {
                                    setState(() => _maxDuration = s);
                                    await _savePrefs();
                                  },
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 200),
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 20, vertical: 10),
                                    decoration: BoxDecoration(
                                      color: selected
                                          ? AppColors.primary
                                          : AppColors.primary.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(label,
                                        style: TextStyle(
                                          color: selected ? Colors.white : AppColors.primary,
                                          fontWeight: FontWeight.w700,
                                        )),
                                  ),
                                );
                              }).toList(),
                            ),
                          ],
                        ),
                      ),
                    ]),
                    const SizedBox(height: 20),

                    // ── NLP API Key ────────────────────────────────────────
                    _SectionLabel(label: 'NLP PROVIDER'),
                    _SettingsCard(isDark: isDark, children: [
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Claude API Key',
                                style: Theme.of(context).textTheme.titleSmall),
                            const SizedBox(height: 4),
                            Text('Get yours at console.anthropic.com',
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(color: AppColors.textSecondary)),
                            const SizedBox(height: 10),
                            TextField(
                              controller: _apiKeyController,
                              obscureText: !_showApiKey,
                              decoration: InputDecoration(
                                hintText: 'sk-ant-...',
                                suffixIcon: IconButton(
                                  icon: Icon(_showApiKey
                                      ? Icons.visibility_off_rounded
                                      : Icons.visibility_rounded),
                                  onPressed: () =>
                                      setState(() => _showApiKey = !_showApiKey),
                                ),
                              ),
                              onSubmitted: (_) => _savePrefs(),
                            ),
                            const SizedBox(height: 8),
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                onPressed: () async {
                                  await _savePrefs();
                                  _showSnack('API key saved ✓');
                                },
                                child: const Text('Save Key'),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: AppColors.warning.withOpacity(0.12),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Row(children: [
                                const Icon(Icons.info_outline_rounded,
                                    color: AppColors.warning, size: 16),
                                const SizedBox(width: 8),
                                Expanded(child: Text(
                                  'Without a key, MindSpeak uses smart local analysis.',
                                  style: Theme.of(context).textTheme.bodySmall
                                      ?.copyWith(color: AppColors.warning),
                                )),
                              ]),
                            ),
                          ],
                        ),
                      ),
                    ]),
                    const SizedBox(height: 20),

                    // ── Data ──────────────────────────────────────────────
                    _SectionLabel(label: 'DATA'),
                    _SettingsCard(isDark: isDark, children: [
                      ListTile(
                        leading: const Icon(Icons.download_rounded,
                            color: AppColors.primary),
                        title: const Text('Export Journal as CSV'),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: _exportCsv,
                      ),
                      const Divider(height: 1, indent: 16, endIndent: 16),
                      ListTile(
                        leading: const Icon(Icons.delete_forever_rounded,
                            color: AppColors.error),
                        title: Text('Clear All Data',
                            style: TextStyle(color: AppColors.error)),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: _clearAllData,
                      ),
                    ]),
                    const SizedBox(height: 20),

                    // ── About ─────────────────────────────────────────────
                    _SectionLabel(label: 'ABOUT'),
                    _SettingsCard(isDark: isDark, children: [
                      ListTile(
                        leading: const Icon(Icons.favorite_rounded,
                            color: AppColors.accent),
                        title: const Text('MindSpeak'),
                        subtitle: const Text('Version 1.0.0 · Made with care'),
                      ),
                      const Divider(height: 1, indent: 16, endIndent: 16),
                      ListTile(
                        leading: const Icon(Icons.privacy_tip_outlined,
                            color: AppColors.primary),
                        title: const Text('Privacy Policy'),
                        subtitle: const Text('All data stays on your device'),
                        trailing: const Icon(Icons.chevron_right_rounded),
                      ),
                    ]),
                    const SizedBox(height: 32),

                    Center(
                      child: Text('MindSpeak cares about your wellbeing 💙',
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: AppColors.textSecondary)),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String label;
  const _SectionLabel({required this.label});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: AppColors.textSecondary, letterSpacing: 1.2)),
    );
  }
}

class _SettingsCard extends StatelessWidget {
  final List<Widget> children;
  final bool isDark;
  const _SettingsCard({required this.children, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: isDark ? AppColors.darkOutline : AppColors.outline),
      ),
      child: Column(children: children),
    );
  }
}
