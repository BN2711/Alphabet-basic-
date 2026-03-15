import 'package:flutter_tts/flutter_tts.dart';

class TTSService {
  static final FlutterTts _tts = FlutterTts();
  static bool _isInitialized = false;

  static Future<void> init() async {
    if (_isInitialized) return;

    try {
      await _tts.setLanguage("vi-VN");
      await _tts.setSpeechRate(0.45); // Tốc độ chậm cho trẻ em
      await _tts.setVolume(1.0);
      await _tts.setPitch(1.1); // Giọng hơi cao (trẻ em)
      _isInitialized = true;
    } catch (e) {
      print('TTS init error: $e');
    }
  }

  static Future<void> speak(String text) async {
    try {
      await _tts.stop();
      await _tts.speak(text);
    } catch (e) {
      print('TTS speak error: $e');
    }
  }

  static Future<void> stop() async {
    try {
      await _tts.stop();
    } catch (e) {
      print('TTS stop error: $e');
    }
  }

  static Future<void> setSpeechRate(double rate) async {
    try {
      await _tts.setSpeechRate(rate);
    } catch (e) {
      print('TTS rate error: $e');
    }
  }

  static Future<void> setPitch(double pitch) async {
    try {
      await _tts.setPitch(pitch);
    } catch (e) {
      print('TTS pitch error: $e');
    }
  }
}