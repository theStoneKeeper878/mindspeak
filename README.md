# MindSpeak — Voice-Based Mental Wellness Companion

A Flutter mobile app that transcribes your spoken thoughts in real-time, analyzes emotional tone using Claude AI, and tracks your mood trends over time.

## Screenshots
| Home | Emotion Result | Journal | Insights | Settings |
|------|---------------|---------|---------|---------|
| Mic button + waveform | Emotion cards + nudge | Scrollable journal | Line & bar charts | Notifications & API key |

## Quick Start

### Prerequisites
- Flutter SDK ≥ 3.0 ([flutter.dev/docs/get-started](https://flutter.dev/docs/get-started))
- Android Studio / VS Code with Flutter extension
- Android device/emulator API 24+

### 1. Install dependencies
```bash
cd mindspeak
flutter pub get
```

### 2. Configure Claude API key
Open the app → **Settings** → paste your Anthropic API key.  
Get a key at [console.anthropic.com](https://console.anthropic.com).

> **Without a key**, MindSpeak falls back to smart keyword-based local emotion detection — no network required.

### 3. Run
```bash
flutter run
```

## Architecture

```
lib/
├── main.dart
├── core/
│   ├── constants/app_constants.dart
│   ├── theme/app_theme.dart           # Light/dark, color tokens, typography
│   └── utils/emotion_utils.dart
├── data/
│   ├── models/journal_entry.dart      # Hive model + pre-generated adapter
│   └── repositories/
│       ├── claude_nlp_repository.dart # Claude API + local fallback
│       └── hive_journal_repository.dart
├── domain/
│   ├── entities/
│   │   ├── emotion_result.dart
│   │   └── weekly_stats.dart
│   └── repositories/                  # Abstract interfaces
├── application/
│   └── providers/                     # Riverpod StateNotifiers & FutureProviders
│       ├── repository_providers.dart
│       ├── recording_provider.dart
│       └── journal_provider.dart
└── presentation/
    ├── navigation/main_navigation.dart
    └── screens/
        ├── home/                       # Mic, waveform, real-time transcript
        ├── emotion_result/             # Emotion cards, insight, nudge
        ├── journal/                    # List, filter, swipe-delete, detail sheet
        ├── dashboard/                  # Line chart, bar chart, streak
        └── settings/                  # Notifications, duration, export, clear
```

## Key Features
- 🎙️ **Real-time transcription** via `speech_to_text`
- 🧠 **Claude AI analysis** — emotion, intensity, valence, insight, wellness nudge
- 📊 **7-day mood charts** via `fl_chart`
- 📔 **Local journal** with Hive — works 100% offline (except NLP)
- 🔔 **Daily reminders** via `flutter_local_notifications`
- 🌙 **Full dark mode** support
- 📥 **CSV export** of all journal entries

## NLP Prompt Contract
Claude returns strict JSON:
```json
{
  "primary_emotion": "calm",
  "emotion_intensity": 4,
  "secondary_emotions": ["gratitude"],
  "valence": 0.6,
  "one_line_insight": "You're finding your footing today.",
  "wellness_suggestion": "Take a 5-minute walk outside.",
  "keywords": ["peaceful", "morning", "coffee"]
}
```

## Permissions Required (Android)
| Permission | Reason |
|-----------|--------|
| `RECORD_AUDIO` | Real-time speech-to-text |
| `INTERNET` | Claude API calls |
| `POST_NOTIFICATIONS` | Daily wellness reminders |
| `SCHEDULE_EXACT_ALARM` | Precise reminder timing |

## Adding Fonts
Place Nunito `.ttf` files in `assets/fonts/`:
- `Nunito-Regular.ttf`
- `Nunito-SemiBold.ttf`
- `Nunito-Bold.ttf`
- `Nunito-ExtraBold.ttf`

Download free from [fonts.google.com/specimen/Nunito](https://fonts.google.com/specimen/Nunito).

> Alternatively, remove the `fonts:` block from `pubspec.yaml` — Google Fonts will download them automatically at runtime via the `google_fonts` package.

## License
MIT
