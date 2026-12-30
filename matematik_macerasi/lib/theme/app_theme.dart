import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

/// Ortak ölçüler – çocukların rahat dokunabilmesi için büyük tutuldu.
class AppSizes {
  AppSizes._();

  static const double minTouch = 64;
  static const double radiusL = 28;
  static const double radiusM = 22;
  static const double radiusS = 16;
  static const double pagePadding = 20;
}

class AppTheme {
  AppTheme._();

  /// Nunito yuvarlak hatlıdır ve tüm Türkçe karakterleri (ğ, ş, ı, İ, ö, ü, ç)
  /// kalınlık farkı olmadan eksiksiz destekler.
  static TextStyle font({
    double size = 18,
    FontWeight weight = FontWeight.w700,
    Color color = AppColors.text,
    double? height,
  }) {
    final effectiveWeight = weight == FontWeight.w700
        ? FontWeight.w800
        : (weight == FontWeight.w600 ? FontWeight.w700 : weight);
    return GoogleFonts.nunito(
      fontSize: size,
      fontWeight: effectiveWeight,
      color: color,
      height: height,
    );
  }

  static ThemeData get light {
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.orange,
        primary: AppColors.orange,
        secondary: AppColors.green,
        surface: AppColors.cream,
      ),
      scaffoldBackgroundColor: AppColors.cream,
    );
    return base.copyWith(
      textTheme: GoogleFonts.nunitoTextTheme(base.textTheme).apply(
        bodyColor: AppColors.text,
        displayColor: AppColors.text,
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.all(Colors.white),
        trackColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected)
              ? AppColors.green
              : AppColors.locked,
        ),
        trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSizes.radiusM),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}