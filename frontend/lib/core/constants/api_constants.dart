import 'package:flutter/foundation.dart';

const String _kApiBaseUrlFromEnv = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: '',
);

String _defaultApiBaseUrl() {
  if (kIsWeb) {
    return 'http://127.0.0.1:8001';
  }
  if (defaultTargetPlatform == TargetPlatform.android) {
    return 'http://10.0.2.2:8001';
  }
  return 'http://127.0.0.1:8001';
}

final String kApiBaseUrl =
    _kApiBaseUrlFromEnv.isNotEmpty ? _kApiBaseUrlFromEnv : _defaultApiBaseUrl();

