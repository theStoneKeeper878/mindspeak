import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:uuid/uuid.dart';

import '../../core/constants/app_constants.dart';
import '../../data/models/journal_entry.dart';
import '../../domain/entities/emotion_result.dart';
import 'repository_providers.dart';

// ── Recording state ───────────────────────────────────────────────────────────

enum RecordingStatus { idle, listening, processing, done, error }

class RecordingState {
  final RecordingStatus status;
  final String transcript;
  final int elapsedSeconds;
  final EmotionResult? result;
  final String? errorMessage;

  const RecordingState({
    this.status = RecordingStatus.idle,
    this.transcript = '',
    this.elapsedSeconds = 0,
    this.result,
    this.errorMessage,
  });

  RecordingState copyWith({
    RecordingStatus? status,
    String? transcript,
    int? elapsedSeconds,
    EmotionResult? result,
    String? errorMessage,
  }) {
    return RecordingState(
      status: status ?? this.status,
      transcript: transcript ?? this.transcript,
      elapsedSeconds: elapsedSeconds ?? this.elapsedSeconds,
      result: result ?? this.result,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  bool get isRecording => status == RecordingStatus.listening;
  bool get isProcessing => status == RecordingStatus.processing;

  String get formattedTime {
    final m = elapsedSeconds ~/ 60;
    final s = elapsedSeconds % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  int get wordCount => transcript.trim().isEmpty
      ? 0
      : transcript.trim().split(RegExp(r'\s+')).length;
}

// ── Notifier ──────────────────────────────────────────────────────────────────

class RecordingNotifier extends StateNotifier<RecordingState> {
  final Ref _ref;
  final SpeechToText _speech = SpeechToText();
  bool _speechAvailable = false;

  RecordingNotifier(this._ref) : super(const RecordingState());

  Future<void> init() async {
    _speechAvailable = await _speech.initialize(
      onError: (e) => state = state.copyWith(
        status: RecordingStatus.error,
        errorMessage: 'Microphone error: ${e.errorMsg}',
      ),
    );
  }

  Future<void> startRecording(int maxDurationSeconds) async {
    if (!_speechAvailable) {
      await init();
      if (!_speechAvailable) {
        state = state.copyWith(
          status: RecordingStatus.error,
          errorMessage: 'Speech recognition not available on this device.',
        );
        return;
      }
    }

    state = const RecordingState(status: RecordingStatus.listening);

    await _speech.listen(
      onResult: (result) {
        state = state.copyWith(transcript: result.recognizedWords);
      },
      listenFor: Duration(seconds: maxDurationSeconds),
      pauseFor: const Duration(seconds: 4),
      partialResults: true,
      localeId: 'en_US',
    );
  }

  void updateElapsed(int seconds) {
    state = state.copyWith(elapsedSeconds: seconds);
  }

  Future<EmotionResult?> stopAndAnalyze() async {
    await _speech.stop();

    final transcript = state.transcript.trim();
    final wordCount = transcript.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).length;

    if (wordCount < AppConstants.minTranscriptWords) {
      state = state.copyWith(
        status: RecordingStatus.error,
        errorMessage: 'Please speak a bit more so I can understand you better.',
      );
      return null;
    }

    state = state.copyWith(status: RecordingStatus.processing);

    try {
      final nlp = _ref.read(nlpRepositoryProvider);
      final result = await nlp.analyze(transcript);
      state = state.copyWith(status: RecordingStatus.done, result: result);
      return result;
    } catch (e) {
      state = state.copyWith(
        status: RecordingStatus.error,
        errorMessage: 'Could not analyze your entry. Please try again.',
      );
      return null;
    }
  }

  Future<JournalEntry?> saveEntry() async {
    if (state.result == null) return null;

    final entry = JournalEntry(
      id: const Uuid().v4(),
      createdAt: DateTime.now(),
      transcript: state.transcript,
      primaryEmotion: state.result!.primaryEmotion,
      emotionIntensity: state.result!.intensity,
      secondaryEmotions: state.result!.secondaryEmotions,
      valence: state.result!.valence,
      insight: state.result!.insight,
      wellnessSuggestion: state.result!.wellnessSuggestion,
      keywords: state.result!.keywords,
      durationSeconds: state.elapsedSeconds,
    );

    await _ref.read(journalRepositoryProvider).save(entry);
    return entry;
  }

  void reset() {
    _speech.cancel();
    state = const RecordingState();
  }

  @override
  void dispose() {
    _speech.cancel();
    super.dispose();
  }
}

final recordingProvider =
    StateNotifierProvider<RecordingNotifier, RecordingState>((ref) {
  return RecordingNotifier(ref);
});
