import 'package:flutter/material.dart';

/// Matematik Macerası – kesinleşen renk paleti.
class AppColors {
  AppColors._();

  // Ana palet
  static const cream = Color(0xFFFFF8E7);
  static const orange = Color(0xFFFFA94D);
  static const green = Color(0xFF8BCB63);
  static const blue = Color(0xFF8EC5F0);
  static const purple = Color(0xFFC5A5E8);
  static const pink = Color(0xFFF5A4B8);
  static const text = Color(0xFF384052);
  static const star = Color(0xFFFFD45C);

  // Yardımcı tonlar (gölge, ahşap, gökyüzü)
  static const orangeDark = Color(0xFFE8862A);
  static const greenDark = Color(0xFF5FA33D);
  static const blueDark = Color(0xFF5A9FD6);
  static const purpleDark = Color(0xFF9C77CC);
  static const pinkDark = Color(0xFFD9768F);
  static const starDark = Color(0xFFE5B02E);

  static const sky = Color(0xFFCFE9FB);
  static const skyLight = Color(0xFFEAF6FE);
  static const grass = Color(0xFFA8DB7E);
  static const grassDark = Color(0xFF7DBF55);

  static const wood = Color(0xFFE9B26B);
  static const woodLight = Color(0xFFF6CF8E);
  static const woodDark = Color(0xFFA86A2C);
  static const woodText = Color(0xFF5C3613);

  static const textSoft = Color(0xFF6B7385);
  static const white = Color(0xFFFFFFFF);
  static const locked = Color(0xFFD9D6CF);

  /// Bir rengin "gölge/basılı" tonu.
  static Color shadowOf(Color c) {
    if (c == orange) return orangeDark;
    if (c == green) return greenDark;
    if (c == blue) return blueDark;
    if (c == purple) return purpleDark;
    if (c == pink) return pinkDark;
    if (c == star) return starDark;
    final hsl = HSLColor.fromColor(c);
    return hsl.withLightness((hsl.lightness - 0.15).clamp(0.0, 1.0)).toColor();
  }

  /// Pastel kart zemini.
  static Color pastelOf(Color c) => Color.lerp(c, Colors.white, 0.65)!;
}