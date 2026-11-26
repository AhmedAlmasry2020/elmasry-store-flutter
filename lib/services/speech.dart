// El-Masry Store (Flutter)
// Author: Ahmed El-Masry
// File: lib/services/speech.dart - text to speech (Arabic voice when the device has one).
import 'package:flutter_tts/flutter_tts.dart';

class Speech {
  Speech._();
  static final Speech instance = Speech._();
  final FlutterTts _tts = FlutterTts();

  /// [pitch] and [rate] follow the React store's voice presets.
  Future<void> speak(
    String text, {
    bool arabic = false,
    double pitch = 1,
    double rate = 1,
  }) async {
    try {
      await _tts.stop();
      await _tts.setLanguage(arabic ? 'ar-EG' : 'en-US');
      await _tts.setPitch(pitch);
      await _tts.setSpeechRate((rate * 0.5).clamp(0.1, 1.0));
      await _tts.speak(text);
    } catch (_) {}
  }

  Future<void> stop() async {
    try {
      await _tts.stop();
    } catch (_) {}
  }
}
