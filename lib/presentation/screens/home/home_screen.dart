import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../application/providers/recording_provider.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';
import '../emotion_result/emotion_result_screen.dart';
import 'widgets/mic_button.dart';
import 'widgets/waveform_widget.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen>
    with SingleTickerProviderStateMixin {
  Timer? _timer;
  int _maxDuration = AppConstants.defaultMaxDurationSeconds;
  late AnimationController _bgController;
  late Animation<double> _bgAnimation;

  @override
  void initState() {
    super.initState();
    _bgController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat(reverse: true);
    _bgAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _bgController, curve: Curves.easeInOut),
    );
    _loadPrefs();
  }

  Future<void> _loadPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _maxDuration = prefs.getInt(AppConstants.prefMaxRecordingDuration) ??
          AppConstants.defaultMaxDurationSeconds;
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _bgController.dispose();
    super.dispose();
  }

  Future<void> _onMicTap() async {
    final notifier = ref.read(recordingProvider.notifier);
    final state = ref.read(recordingProvider);

    HapticFeedback.mediumImpact();

    if (state.isRecording) {
      _timer?.cancel();
      final result = await notifier.stopAndAnalyze();
      if (result != null && mounted) {
        _navigateToResult();
      }
    } else {
      final status = await Permission.microphone.request();
      if (!status.isGranted) {
        if (mounted) _showPermissionDenied();
        return;
      }

      await notifier.startRecording(_maxDuration);
      _startTimer(notifier);
    }
  }

  void _startTimer(RecordingNotifier notifier) {
    _timer?.cancel();
    int elapsed = 0;
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      elapsed++;
      notifier.updateElapsed(elapsed);
      if (elapsed >= _maxDuration) {
        t.cancel();
        notifier.stopAndAnalyze().then((result) {
          if (result != null && mounted) _navigateToResult();
        });
      }
    });
  }

  void _navigateToResult() {
    Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder: (_, a, b) => const EmotionResultScreen(),
        transitionsBuilder: (_, a, b, child) => FadeTransition(
          opacity: a,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.05),
              end: Offset.zero,
            ).animate(CurvedAnimation(parent: a, curve: Curves.easeOut)),
            child: child,
          ),
        ),
      ),
    );
  }

  void _showPermissionDenied() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Microphone Access Needed'),
        content: const Text(
          'MindSpeak needs your microphone to listen to your thoughts. '
          'Please allow access in your device settings.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              openAppSettings();
            },
            child: const Text('Open Settings'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(recordingProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: AnimatedBuilder(
        animation: _bgAnimation,
        builder: (context, _) {
          return Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: isDark
                    ? [
                        AppColors.darkBackground,
                        Color.lerp(AppColors.darkBackground,
                            AppColors.primaryDark, _bgAnimation.value * 0.15)!,
                      ]
                    : [
                        AppColors.background,
                        Color.lerp(AppColors.background,
                            AppColors.primaryLight, _bgAnimation.value * 0.1)!,
                      ],
              ),
            ),
            child: SafeArea(
              child: Column(
                children: [
                  _buildAppBar(context),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Status message
                        _buildStatusMessage(state, context),
                        const SizedBox(height: 48),

                        // Waveform (shown only when recording)
                        AnimatedOpacity(
                          opacity: state.isRecording ? 1 : 0,
                          duration: const Duration(milliseconds: 400),
                          child: const WaveformWidget(),
                        ),
                        const SizedBox(height: 24),

                        // Mic button
                        MicButton(
                          isRecording: state.isRecording,
                          isProcessing: state.isProcessing,
                          onTap: state.isProcessing ? null : _onMicTap,
                        ),

                        const SizedBox(height: 32),

                        // Timer
                        AnimatedOpacity(
                          opacity: state.isRecording ? 1 : 0,
                          duration: const Duration(milliseconds: 300),
                          child: Text(
                            state.formattedTime,
                            style: Theme.of(context)
                                .textTheme
                                .headlineMedium
                                ?.copyWith(
                                  color: AppColors.primary,
                                  fontFeatures: const [FontFeature.tabularFigures()],
                                ),
                          ),
                        ),

                        const SizedBox(height: 24),

                        // Transcript
                        if (state.transcript.isNotEmpty) _buildTranscript(state, context),

                        // Cancel button
                        if (state.isRecording) ...[
                          const SizedBox(height: 24),
                          TextButton.icon(
                            onPressed: () {
                              _timer?.cancel();
                              ref.read(recordingProvider.notifier).reset();
                            },
                            icon: const Icon(Icons.close_rounded, size: 18),
                            label: const Text('Cancel'),
                            style: TextButton.styleFrom(
                              foregroundColor: AppColors.textSecondary,
                            ),
                          ),
                        ],

                        // Error message
                        if (state.status == RecordingStatus.error &&
                            state.errorMessage != null)
                          Padding(
                            padding: const EdgeInsets.all(16),
                            child: Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: AppColors.error.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                    color: AppColors.error.withOpacity(0.3)),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.info_outline_rounded,
                                      color: AppColors.error, size: 20),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(state.errorMessage!,
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodyMedium
                                            ?.copyWith(color: AppColors.error)),
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildAppBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Row(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('MindSpeak',
                  style: Theme.of(context).textTheme.headlineSmall),
              Text('How are you feeling today?',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.textSecondary,
                      )),
            ],
          ),
          const Spacer(),
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.12),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(Icons.self_improvement_rounded,
                color: AppColors.primary, size: 22),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusMessage(RecordingState state, BuildContext context) {
    String msg;
    Color color;
    if (state.isRecording) {
      msg = 'I\'m listening… speak freely';
      color = AppColors.primary;
    } else if (state.isProcessing) {
      msg = 'Analyzing your feelings…';
      color = AppColors.accent;
    } else if (state.status == RecordingStatus.error) {
      msg = 'Something went wrong';
      color = AppColors.error;
    } else {
      msg = 'Tap the mic to start';
      color = AppColors.textSecondary;
    }

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      child: Text(
        msg,
        key: ValueKey(msg),
        style: Theme.of(context)
            .textTheme
            .titleMedium
            ?.copyWith(color: color),
      ),
    );
  }

  Widget _buildTranscript(RecordingState state, BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24),
      padding: const EdgeInsets.all(16),
      constraints: const BoxConstraints(maxHeight: 140),
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.primary.withOpacity(0.2)),
      ),
      child: SingleChildScrollView(
        child: Text(
          state.transcript,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      ),
    );
  }
}
