import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';

/// Mobil telefon donanım/cihaz özellikleri servisi:
/// 1) Yerleşik Türkçe Sesli Okuma (Text-to-Speech - flutter_tts)
/// 2) Cihaz Titreşim Motoru / Dokunsal Geri Bildirim (HapticFeedback)
class DeviceService {
  DeviceService._();
  static final DeviceService instance = DeviceService._();

  final FlutterTts _tts = FlutterTts();
  bool _initialized = false;
  bool soundEnabled = true;
  bool voiceEnabled = true;

  Future<void> init() async {
    if (_initialized) return;
    _initialized = true;
    try {
      await _tts.setLanguage('tr-TR');
      await _tts.setSpeechRate(0.46);
      await _tts.setPitch(1.1);
    } catch (e) {
      debugPrint('TTS başlatma uyarısı: $e');
    }
  }

  /// Metni telefonun Türkçe TTS motoruyla sesli okur.
  Future<void> speak(String text) async {
    if (!voiceEnabled) return;
    await init();
    try {
      await _tts.stop();
      await _tts.speak(text);
    } catch (e) {
      debugPrint('TTS okuma uyarısı: $e');
    }
  }

  Future<void> stopSpeaking() async {
    try {
      await _tts.stop();
    } catch (_) {}
  }

  void vibrateTap() {
    if (!soundEnabled) return;
    HapticFeedback.selectionClick();
  }

  void vibrateShake() {
    if (!soundEnabled) return;
    HapticFeedback.mediumImpact();
  }

  void feedbackCorrect() {
    if (!soundEnabled) return;
    SystemSound.play(SystemSoundType.click);
    HapticFeedback.lightImpact();
  }

  void feedbackWrong() {
    if (!soundEnabled) return;
    HapticFeedback.heavyImpact();
  }
}