class AppConstants {
  // NLP
  static const claudeApiUrl = 'https://api.anthropic.com/v1/messages';
  static const claudeModel = 'claude-3-haiku-20240307';
  static const claudeApiVersion = '2023-06-01';

  // Storage keys
  static const hiveJournalBox = 'journal_entries';
  static const prefApiKey = 'claude_api_key';
  static const prefNotificationsEnabled = 'notifications_enabled';
  static const prefNotificationHour = 'notification_hour';
  static const prefNotificationMinute = 'notification_minute';
  static const prefMaxRecordingDuration = 'max_recording_duration';

  // Recording
  static const defaultMaxDurationSeconds = 300; // 5 min
  static const minTranscriptWords = 10;

  // Retry
  static const maxRetryAttempts = 3;
  static const retryBaseDelayMs = 1000;

  // Emotions
  static const List<String> validEmotions = [
    'joy', 'calm', 'sadness', 'anxiety',
    'anger', 'frustration', 'gratitude',
    'loneliness', 'hope', 'neutral',
  ];

  static const Map<String, String> emotionEmojis = {
    'joy': '😊',
    'calm': '😌',
    'sadness': '😔',
    'anxiety': '😰',
    'anger': '😤',
    'frustration': '😣',
    'gratitude': '🙏',
    'loneliness': '🌧️',
    'hope': '✨',
    'neutral': '😐',
  };

  // Fallback wellness suggestions
  static const List<String> fallbackSuggestions = [
    'Take 4 slow deep breaths to reset your nervous system.',
    'Step outside for 5 minutes and notice three things you can see.',
    'Write down one thing you\'re grateful for right now.',
    'Drink a glass of water and stretch your shoulders.',
    'Put on a song that always lifts your mood.',
    'Send a kind message to someone you care about.',
    'Rest for 10 minutes with your eyes closed.',
  ];
}
