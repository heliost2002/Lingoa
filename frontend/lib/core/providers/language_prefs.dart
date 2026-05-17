import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LanguagePrefs extends ChangeNotifier {
  static const _nativeKey = 'native_language';
  static const _targetKey = 'target_language';

  bool _loaded = false;
  String _nativeLanguage = 'en';
  String? _targetLanguage;

  bool get loaded => _loaded;
  String get nativeLanguage => _nativeLanguage;
  String? get targetLanguage => _targetLanguage;

  Future<void> ensureLoaded() async {
    if (_loaded) {
      return;
    }
    await load();
  }

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final native = prefs.getString(_nativeKey);
    final target = prefs.getString(_targetKey);

    if (native != null && native.isNotEmpty) {
      _nativeLanguage = native;
    }
    if (target != null && target.isNotEmpty) {
      _targetLanguage = target;
    }

    _loaded = true;
    notifyListeners();
  }

  Future<void> setNativeLanguage(String value) async {
    if (value.isEmpty || _nativeLanguage == value) {
      return;
    }
    _nativeLanguage = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_nativeKey, value);
  }

  Future<void> setTargetLanguage(String? value) async {
    if (_targetLanguage == value) {
      return;
    }
    _targetLanguage = (value != null && value.isNotEmpty) ? value : null;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    if (_targetLanguage == null) {
      await prefs.remove(_targetKey);
    } else {
      await prefs.setString(_targetKey, _targetLanguage!);
    }
  }
}
