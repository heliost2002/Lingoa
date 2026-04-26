import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Persists user's preferred TTS voice name + rate across app launches.
class VoicePrefs extends ChangeNotifier {
  static const _voiceKey = 'tts_voice_name';
  static const _localeKey = 'tts_voice_locale';
  static const _rateKey = 'tts_rate';

  String? _voiceName;
  String? _voiceLocale;
  double _rate = 1.0;

  String? get voiceName => _voiceName;
  String? get voiceLocale => _voiceLocale;
  double get rate => _rate;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    _voiceName = prefs.getString(_voiceKey);
    _voiceLocale = prefs.getString(_localeKey);
    final r = prefs.getDouble(_rateKey);
    if (r != null && r >= 0.1 && r <= 2.0) _rate = r;
    notifyListeners();
  }

  Future<void> setVoice({String? name, String? locale}) async {
    _voiceName = name;
    _voiceLocale = locale;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    if (name == null) {
      await prefs.remove(_voiceKey);
    } else {
      await prefs.setString(_voiceKey, name);
    }
    if (locale == null) {
      await prefs.remove(_localeKey);
    } else {
      await prefs.setString(_localeKey, locale);
    }
  }

  Future<void> setRate(double rate) async {
    final clamped = rate.clamp(0.1, 2.0);
    _rate = clamped;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_rateKey, clamped);
  }
}
