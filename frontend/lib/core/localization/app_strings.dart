import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

class AppStrings {
  static const String _fallbackLanguage = 'en';

  static final Map<String, Map<String, String>> _cache = {};
  static final Map<String, Future<void>> _inFlight = {};

  static Future<void> init({String initialLanguage = _fallbackLanguage}) async {
    await ensureLanguageLoaded(_fallbackLanguage);

    final normalizedInitial = _normalizeLanguage(initialLanguage);
    if (normalizedInitial != _fallbackLanguage) {
      await ensureLanguageLoaded(normalizedInitial);
    }
  }

  static Future<void> ensureLanguageLoaded(String lang) {
    final normalized = _normalizeLanguage(lang);
    if (_cache.containsKey(normalized)) {
      return Future.value();
    }

    final pending = _inFlight[normalized];
    if (pending != null) {
      return pending;
    }

    final future = _loadLanguage(normalized);
    _inFlight[normalized] = future;

    return future.whenComplete(() {
      _inFlight.remove(normalized);
    });
  }

  static String of(String lang, String key) {
    final normalized = _normalizeLanguage(lang);
    final primaryTable = _cache[normalized];
    final fallbackTable = _cache[_fallbackLanguage];

    final value = primaryTable?[key] ?? fallbackTable?[key];
    if (value != null) {
      return value;
    }

    if (normalized != _fallbackLanguage && !_cache.containsKey(normalized)) {
      unawaited(ensureLanguageLoaded(normalized));
    }

    return key;
  }

  static Future<void> _loadLanguage(String lang) async {
    try {
      final raw = await rootBundle.loadString('assets/i18n/$lang.json');
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) {
        return;
      }

      final table = <String, String>{};
      decoded.forEach((key, value) {
        if (value != null) {
          table[key] = value.toString();
        }
      });
      _cache[lang] = table;
    } catch (_) {
      // Keep graceful fallback behavior if a language file is missing or malformed.
    }
  }

  static String _normalizeLanguage(String lang) {
    final normalized = lang.trim();
    switch (normalized) {
      case 'zh':
      case 'zh_TW':
      case 'zh-tw':
      case 'zh-HK':
      case 'zh-hk':
      case 'zh-Hant':
      case 'zh_hant':
      case 'zh-hant':
        return 'zh-Hant';
      default:
        return normalized.isEmpty ? _fallbackLanguage : normalized;
    }
  }
}
