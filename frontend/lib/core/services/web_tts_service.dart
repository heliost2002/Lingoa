import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

class WebTtsService {
  static final WebTtsService _instance = WebTtsService._internal();

  factory WebTtsService() {
    return _instance;
  }

  WebTtsService._internal();

  final FlutterTts _flutterTts = FlutterTts();
  bool _initialized = false;
  bool _speaking = false;

  Future<void> init() async {
    if (_initialized) return;
    try {
      if (kIsWeb) {
        debugPrint('Web TTS: Using browser SpeechSynthesis API');
      }
      await _flutterTts.awaitSpeakCompletion(false);
      await _flutterTts.setSpeechRate(0.5);
      await _flutterTts.setPitch(1.0);
      await _flutterTts.setVolume(1.0);

      _flutterTts.setCompletionHandler(() {
        _speaking = false;
        debugPrint('TTS: Speech completed');
      });

      _initialized = true;
    } catch (e) {
      debugPrint('TTS init error: $e');
    }
  }

  Future<void> speak(String text, String language, {double speed = 0.5}) async {
    try {
      if (text.isEmpty) return;

      await stop();
      await Future.delayed(const Duration(milliseconds: 200));

      await _flutterTts.setLanguage(language);
      await _flutterTts.setSpeechRate(speed);
      await _flutterTts.setPitch(1.0);
      await _flutterTts.setVolume(1.0);

      _speaking = true;
      final result = await _flutterTts.speak(text);
      debugPrint('TTS speak: $result for language $language (speed: $speed), text: ${text.substring(0, (text.length > 30 ? 30 : text.length))}...');
    } catch (e) {
      _speaking = false;
      debugPrint('TTS speak error: $e');
    }
  }

  Future<void> stop() async {
    try {
      if (_speaking) {
        await _flutterTts.stop();
        await Future.delayed(const Duration(milliseconds: 100));
        _speaking = false;
      }
    } catch (e) {
      debugPrint('TTS stop error: $e');
    }
  }
}
