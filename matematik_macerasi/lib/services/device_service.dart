import 'package:flutter/services.dart';

/// Mobil telefon donanım/cihaz geri bildirim servisi:
/// - Cihaz Titreşim Motoru / Dokunsal Geri Bildirim (HapticFeedback)
/// - Seslendirme (TTS) şimdilik devre dışı bırakılmıştır.
class DeviceService {
  DeviceService._();
  static final DeviceService instance = DeviceService._();

  bool soundEnabled = true;
  bool voiceEnabled = false;

  Future<void> init() async {}

  /// Seslendirme şimdilik kapalıdır (çağrılar sessizce geçilir).
  Future<void> speak(String text) async {}

  Future<void> stopSpeaking() async {}

  /// Hafif dokunma titreşimi
  void vibrateTap() {
    if (!soundEnabled) return;
    HapticFeedback.selectionClick();
  }

  /// Telefon sallandığında / ok yerleştiğinde orta şiddette cihaz titreşimi
  void vibrateShake() {
    if (!soundEnabled) return;
    HapticFeedback.mediumImpact();
  }

  /// Doğru cevap titreşimi + sistem tıklama sesi
  void feedbackCorrect() {
    if (!soundEnabled) return;
    SystemSound.play(SystemSoundType.click);
    HapticFeedback.lightImpact();
  }

  /// Yanlış cevap uyarı titreşimi
  void feedbackWrong() {
    if (!soundEnabled) return;
    HapticFeedback.heavyImpact();
  }
}