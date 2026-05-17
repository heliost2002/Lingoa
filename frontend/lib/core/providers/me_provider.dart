import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:lingora_frontend/data/repositories/lingora_repository.dart';
import 'package:lingora_frontend/core/localization/app_strings.dart';

class MeController extends ChangeNotifier {
  static const _hideFeedbackKey = 'hide_feedback';

  MeController({required LingoraRepository repository})
      : _repository = repository;

  final LingoraRepository _repository;

  bool _loading = false;
  // token/username/email use database
  String? _token;
  String? _username;
  String? _email;
  // native/target language/voice speed/hide feedback use localstorage
  String? _nativeLanguage;
  String? _targetLanguage;
  bool _hideFeedback = false;
  String _voiceSpeed = 'normal';

  bool get loading => _loading;
  bool get hideFeedback => _hideFeedback;
  String get voiceSpeed => _voiceSpeed;
  String? get token => _token;
  String? get username => _username;
  String? get email => _email;
  String? get nativeLanguage => _nativeLanguage;
  String? get targetLanguage => _targetLanguage;
  String t(String key) => AppStrings.of(_nativeLanguage ?? 'en', key);

  Future<void> loadLocalPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    final storedHideFeedback = prefs.getBool(_hideFeedbackKey);
    if (storedHideFeedback != null && _hideFeedback != storedHideFeedback) {
      _hideFeedback = storedHideFeedback;
      notifyListeners();
    }
  }

  void setUsernameLocal(String value) {
    final next = value.trim();
    if (next.isEmpty || _username == next) {
      return;
    }
    _username = next;
    notifyListeners();
  }

  String? languageLabel(String? code) {
    if (code == null || code.isEmpty) {
      return null;
    }
    switch (code) {
      case 'en':
        return t('lang_english');
      case 'zh-Hant':
        return t('lang_zh_hant');
      case 'ja':
        return t('lang_japanese');
      case 'ko':
        return t('lang_korean');
      case 'fr':
        return t('lang_french');
      case 'de':
        return t('lang_german');
      case 'es':
        return t('lang_spanish');
      default:
        return code;
    }
  }

  void setHideFeedback(bool value) {
    if (_hideFeedback == value) {
      return;
    }
    _hideFeedback = value;
    notifyListeners();
    _saveHideFeedback(value);
  }

  Future<void> _saveHideFeedback(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_hideFeedbackKey, value);
  }

  void setVoiceSpeed(String value) {
    const allowed = {'slow', 'normal', 'fast'};
    final next = allowed.contains(value) ? value : 'normal';
    if (_voiceSpeed == next) {
      return;
    }
    _voiceSpeed = next;
    notifyListeners();
  }

  void setNativeLanguage(String? value) {
    if (_nativeLanguage == value) {
      return;
    }
    _nativeLanguage = value;
    notifyListeners();
  }

  void setTargetLanguage(String? value) {
    if (_targetLanguage == value) {
      return;
    }
    _targetLanguage = value;
    notifyListeners();
  }

  Future<void> ensureLoaded(String? token, {bool force = false}) async {
    if (token == null || token.isEmpty) {
      clearHistoryWithoutSetting();
      return;
    }
    if (_loading) {
      return;
    }
    final hasProfile = _username != null || _email != null;
    if (!force && _token == token && hasProfile) {
      return;
    }

    _loading = true;
    _token = token;
    notifyListeners();

    try {
      final data = await _repository.getMyProfile(token);
      final nextUsername = data['username']?.toString();
      final nextEmail = data['email']?.toString();
      final nextNativeLanguage = data['native_language']?.toString();
      final nextTargetLanguage = data['target_language']?.toString();

      final preloadTasks = <Future<void>>[];
      if (nextNativeLanguage != null && nextNativeLanguage.isNotEmpty) {
        preloadTasks.add(AppStrings.ensureLanguageLoaded(nextNativeLanguage));
      }
      if (nextTargetLanguage != null && nextTargetLanguage.isNotEmpty) {
        preloadTasks.add(AppStrings.ensureLanguageLoaded(nextTargetLanguage));
      }
      if (preloadTasks.isNotEmpty) {
        await Future.wait(preloadTasks);
      }

      _username = nextUsername;
      _email = nextEmail;

      // Language preference is primarily local; only adopt backend values when
      // we don't already have a local selection.
      if ((_nativeLanguage == null || _nativeLanguage!.isEmpty) &&
          nextNativeLanguage != null &&
          nextNativeLanguage.isNotEmpty) {
        _nativeLanguage = nextNativeLanguage;
      }
      if ((_targetLanguage == null || _targetLanguage!.isEmpty) &&
          nextTargetLanguage != null &&
          nextTargetLanguage.isNotEmpty) {
        _targetLanguage = nextTargetLanguage;
      }
      final rawVoiceSpeed = data['voice_speed']?.toString();
      _voiceSpeed = (rawVoiceSpeed == 'slow' ||
              rawVoiceSpeed == 'normal' ||
              rawVoiceSpeed == 'fast')
          ? rawVoiceSpeed!
          : 'normal';
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  void clearHistoryWithoutSetting() {
    _token = null;
    _loading = false;
    _username = null;
    _email = null;
    notifyListeners();
  }
}
