import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  // Primary palette — soft teal
  static const primary = Color(0xFF4ECDC4);
  static const primaryLight = Color(0xFF7EDDD7);
  static const primaryDark = Color(0xFF2BA89F);

  // Accent
  static const accent = Color(0xFFFF6B9D);
  static const accentLight = Color(0xFFFF9EC0);

  // Neutrals
  static const background = Color(0xFFF8FFFE);
  static const surface = Color(0xFFFFFFFF);
  static const surfaceVariant = Color(0xFFEEFAF9);
  static const outline = Color(0xFFD0EFED);

  // Dark mode
  static const darkBackground = Color(0xFF0D1B1E);
  static const darkSurface = Color(0xFF152023);
  static const darkSurfaceVariant = Color(0xFF1E2E31);
  static const darkOutline = Color(0xFF2A4044);

  // Text
  static const textPrimary = Color(0xFF1A2E2C);
  static const textSecondary = Color(0xFF5A7A77);
  static const textHint = Color(0xFF9AB8B5);

  static const darkTextPrimary = Color(0xFFE8F8F7);
  static const darkTextSecondary = Color(0xFF8EC5C1);
  static const darkTextHint = Color(0xFF4A7A76);

  // Emotion colors
  static const joy = Color(0xFFFFD166);
  static const calm = Color(0xFF4ECDC4);
  static const sadness = Color(0xFF6B8CFF);
  static const anxiety = Color(0xFFFF9F43);
  static const anger = Color(0xFFFF6B6B);
  static const frustration = Color(0xFFFF8E53);
  static const gratitude = Color(0xFF26DE81);
  static const loneliness = Color(0xFFA29BFE);
  static const hope = Color(0xFF74B9FF);
  static const neutral = Color(0xFFB2BEC3);

  // Semantic
  static const success = Color(0xFF26DE81);
  static const warning = Color(0xFFFFD166);
  static const error = Color(0xFFFF6B6B);
}

class AppTheme {
  static ThemeData get lightTheme {
    final base = ThemeData.light(useMaterial3: true);
    return base.copyWith(
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        brightness: Brightness.light,
        primary: AppColors.primary,
        secondary: AppColors.accent,
        surface: AppColors.surface,
        error: AppColors.error,
      ),
      scaffoldBackgroundColor: AppColors.background,
      textTheme: _buildTextTheme(Brightness.light),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        titleTextStyle: GoogleFonts.nunito(
          fontSize: 20,
          fontWeight: FontWeight.w800,
          color: AppColors.textPrimary,
        ),
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: AppColors.outline, width: 1),
        ),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: AppColors.surface,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.textHint,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          textStyle: GoogleFonts.nunito(fontSize: 16, fontWeight: FontWeight.w700),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surfaceVariant,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
    );
  }

  static ThemeData get darkTheme {
    final base = ThemeData.dark(useMaterial3: true);
    return base.copyWith(
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        brightness: Brightness.dark,
        primary: AppColors.primary,
        secondary: AppColors.accent,
        surface: AppColors.darkSurface,
        error: AppColors.error,
      ),
      scaffoldBackgroundColor: AppColors.darkBackground,
      textTheme: _buildTextTheme(Brightness.dark),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        titleTextStyle: GoogleFonts.nunito(
          fontSize: 20,
          fontWeight: FontWeight.w800,
          color: AppColors.darkTextPrimary,
        ),
        iconTheme: const IconThemeData(color: AppColors.darkTextPrimary),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: AppColors.darkSurface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: AppColors.darkOutline, width: 1),
        ),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: AppColors.darkSurface,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.darkTextHint,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          textStyle: GoogleFonts.nunito(fontSize: 16, fontWeight: FontWeight.w700),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.darkSurfaceVariant,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
    );
  }

  static TextTheme _buildTextTheme(Brightness brightness) {
    final color = brightness == Brightness.light ? AppColors.textPrimary : AppColors.darkTextPrimary;
    return TextTheme(
      displayLarge: GoogleFonts.nunito(fontSize: 57, fontWeight: FontWeight.w800, color: color),
      displayMedium: GoogleFonts.nunito(fontSize: 45, fontWeight: FontWeight.w800, color: color),
      displaySmall: GoogleFonts.nunito(fontSize: 36, fontWeight: FontWeight.w700, color: color),
      headlineLarge: GoogleFonts.nunito(fontSize: 32, fontWeight: FontWeight.w700, color: color),
      headlineMedium: GoogleFonts.nunito(fontSize: 28, fontWeight: FontWeight.w700, color: color),
      headlineSmall: GoogleFonts.nunito(fontSize: 24, fontWeight: FontWeight.w600, color: color),
      titleLarge: GoogleFonts.nunito(fontSize: 22, fontWeight: FontWeight.w700, color: color),
      titleMedium: GoogleFonts.nunito(fontSize: 16, fontWeight: FontWeight.w600, color: color),
      titleSmall: GoogleFonts.nunito(fontSize: 14, fontWeight: FontWeight.w600, color: color),
      bodyLarge: GoogleFonts.nunito(fontSize: 16, fontWeight: FontWeight.w400, color: color),
      bodyMedium: GoogleFonts.nunito(fontSize: 14, fontWeight: FontWeight.w400, color: color),
      bodySmall: GoogleFonts.nunito(fontSize: 12, fontWeight: FontWeight.w400, color: color),
      labelLarge: GoogleFonts.nunito(fontSize: 14, fontWeight: FontWeight.w700, color: color),
      labelMedium: GoogleFonts.nunito(fontSize: 12, fontWeight: FontWeight.w600, color: color),
      labelSmall: GoogleFonts.nunito(fontSize: 11, fontWeight: FontWeight.w500, color: color),
    );
  }
}
