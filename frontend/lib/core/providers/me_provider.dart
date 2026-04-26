import 'package:flutter/material.dart';
import 'package:lingora_frontend/data/repositories/lingora_repository.dart';
import 'package:lingora_frontend/core/localization/app_strings.dart';

class MeController extends ChangeNotifier {
  MeController({required LingoraRepository repository})
      : _repository = repository;

  final LingoraRepository _repository;

  bool _loading = false;
  bool _hideFeedback = false;
  bool _tutorial = false;
  String _voiceSpeed = 'normal';
  String? _token;
  String? _username;
  String? _email;
  String? _nativeLanguage;
  String? _targetLanguage;
  String? _currentLessonTitle;
  String? _academicTabTitle;
  String? _storyTabTitle;
  String? _learnTabTitle;

  bool get loading => _loading;
  bool get hideFeedback => _hideFeedback;
  bool get tutorial => _tutorial;
  String get voiceSpeed => _voiceSpeed;
  String? get token => _token;
  String? get username => _username;
  String? get email => _email;
  String? get nativeLanguage => _nativeLanguage;
  String? get targetLanguage => _targetLanguage;
  String? get currentLessonTitle => _currentLessonTitle;
  String? get academicTabTitle => _academicTabTitle;
  String? get storyTabTitle => _storyTabTitle;
  String? get learnTabTitle => _learnTabTitle;
  String t(String key) => AppStrings.of(_nativeLanguage ?? 'en', key);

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
  }

  void setTutorial(bool value) {
    if (_tutorial == value) {
      return;
    }
    _tutorial = value;
    notifyListeners();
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

  void setCurrentLessonTitle(String? value) {
    if (_currentLessonTitle == value) {
      return;
    }
    _currentLessonTitle = value;
    notifyListeners();
  }

  void setAcademicTabTitle(String? value) {
    if (_academicTabTitle == value) {
      return;
    }
    _academicTabTitle = value;
    notifyListeners();
  }

  void setStoryTabTitle(String? value) {
    if (_storyTabTitle == value) {
      return;
    }
    _storyTabTitle = value;
    notifyListeners();
  }

  void setLearnTabTitle(String? value) {
    if (_learnTabTitle == value) {
      return;
    }
    _learnTabTitle = value;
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
      clear();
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
      _nativeLanguage = nextNativeLanguage;
      _targetLanguage = nextTargetLanguage;
      _hideFeedback = data['hide_feedback'] == true;
      _tutorial = data['tutorial'] == true;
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

  void clear() {
    _token = null;
    _loading = false;
    _hideFeedback = false;
    _tutorial = false;
    _voiceSpeed = 'normal';
    _username = null;
    _email = null;
    _nativeLanguage = null;
    _targetLanguage = null;
    _currentLessonTitle = null;
    _academicTabTitle = null;
    _storyTabTitle = null;
    _learnTabTitle = null;
    notifyListeners();
  }
}
