import 'package:flutter/material.dart';
import '../constants/app_constants.dart';
import '../theme/app_theme.dart';

class EmotionUtils {
  static String emoji(String emotion) {
    return AppConstants.emotionEmojis[emotion.toLowerCase()] ?? '💭';
  }

  static Color color(String emotion) {
    switch (emotion.toLowerCase()) {
      case 'joy': return AppColors.joy;
      case 'calm': return AppColors.calm;
      case 'sadness': return AppColors.sadness;
      case 'anxiety': return AppColors.anxiety;
      case 'anger': return AppColors.anger;
      case 'frustration': return AppColors.frustration;
      case 'gratitude': return AppColors.gratitude;
      case 'loneliness': return AppColors.loneliness;
      case 'hope': return AppColors.hope;
      default: return AppColors.neutral;
    }
  }

  static String label(String emotion) {
    if (emotion.isEmpty) return 'Neutral';
    return emotion[0].toUpperCase() + emotion.substring(1);
  }

  static double valenceToY(double valence) {
    // Map -1..1 to 0..10 for chart display
    return (valence + 1) * 5;
  }

  static String weeklyMessage(String dominantEmotion, double avgValence) {
    if (avgValence > 0.4) {
      return 'You\'ve had a wonderful week — keep that energy flowing! 🌟';
    } else if (avgValence > 0.1) {
      return 'A mostly positive week. Small wins add up — celebrate them! ✨';
    } else if (avgValence > -0.2) {
      return 'Some ups and downs this week — that\'s perfectly human. 💙';
    } else {
      return 'It\'s been a tough week. Remember: every storm passes. 🌈';
    }
  }
}
