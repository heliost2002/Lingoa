import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:lingora_frontend/core/constants/api_constants.dart';

class ApiException implements Exception {
  ApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}

class LingoraRepository {
  static final _authBaseUrl = '$kApiBaseUrl/api/v1/auth';
  static final _languageUrl = '$kApiBaseUrl/api/v1/auth/language';
  static final _chatUrl = '$kApiBaseUrl/api/v1/chat';
  static final _vocabUrl = '$kApiBaseUrl/api/v1/vocab';
  static final _grammarUrl = '$kApiBaseUrl/api/v1/grammar';
  static final _translateSentenceUrl = '$kApiBaseUrl/api/v1/translate-sentence';
  static final _suggestUrl = '$kApiBaseUrl/api/v1/suggest';
  static final _vocabularyUrl = '$kApiBaseUrl/api/v1/vocabulary';
  static final _chatHistoryUrl = '$kApiBaseUrl/api/v1/chat-history';
  static final _storyUrl = '$kApiBaseUrl/api/v1/story';

  Future<Map<String, dynamic>> getMyProfile(String token) async {
    final response = await http.get(
      Uri.parse('$_authBaseUrl/me'),
      headers: _authHeaders(token),
    );
    return _expectSuccess(response, fallbackMessage: 'Unable to load profile');
  }

  Future<String> login({
    required String username,
    required String password,
  }) async {
    final data = await _postAuth(
      path: 'login',
      payload: {
        'username': username,
        'password': password,
      },
    );
    final token = data['access_token'] as String?;
    if (token == null || token.isEmpty) {
      throw ApiException('Missing token');
    }
    return token;
  }

  Future<String> register({
    required String username,
    required String email,
    required String password,
  }) async {
    final data = await _postAuth(
      path: 'register',
      payload: {
        'username': username,
        'email': email,
        'password': password,
      },
    );
    final token = data['access_token'] as String?;
    if (token == null || token.isEmpty) {
      throw ApiException('Missing token');
    }
    return token;
  }

  Future<void> saveLanguage({
    required String token,
    required String nativeLanguage,
    required String targetLanguage,
  }) async {
    final response = await http.post(
      Uri.parse(_languageUrl),
      headers: _jsonHeaders(token: token),
      body: jsonEncode({
        'native_language': nativeLanguage,
        'target_language': targetLanguage,
      }),
    );
    _expectSuccess(response, fallbackMessage: 'Failed to save languages');
  }

  Future<Map<String, dynamic>> sendChat({
    required String prompt,
    required List<Map<String, String>> history,
    required String nativeLanguage,
    required String targetLanguage,
    String? level,
    String? topic,
    String mode = 'conversation',
    String? academicSkill,
    bool teachingMode = false,
    String? token,
  }) async {
    final response = await http.post(
      Uri.parse(_chatUrl),
      headers: _jsonHeaders(token: token),
      body: jsonEncode({
        'prompt': prompt,
        'history': history,
        'native_language': nativeLanguage,
        'target_language': targetLanguage,
        if (level != null) 'level': level,
        if (topic != null) 'topic': topic,
        'mode': mode,
        if (academicSkill != null) 'academic_skill': academicSkill,
        'teaching_mode': teachingMode,
      }),
    );
    return _expectSuccess(response, fallbackMessage: 'Chat failed');
  }

  Future<Map<String, dynamic>> translateVocab({
    required String text,
    required String nativeLanguage,
    required String targetLanguage,
    String? token,
  }) async {
    final response = await http.post(
      Uri.parse(_vocabUrl),
      headers: _jsonHeaders(token: token),
      body: jsonEncode({
        'text': text,
        'native_language': nativeLanguage,
        'target_language': targetLanguage,
      }),
    );
    return _expectSuccess(response,
        fallbackMessage: 'Vocabulary lookup failed');
  }

  Future<Map<String, dynamic>> analyzeGrammar({
    required String text,
    required String nativeLanguage,
    required String targetLanguage,
    String? token,
  }) async {
    final response = await http.post(
      Uri.parse(_grammarUrl),
      headers: _jsonHeaders(token: token),
      body: jsonEncode({
        'text': text,
        'native_language': nativeLanguage,
        'target_language': targetLanguage,
      }),
    );
    return _expectSuccess(response, fallbackMessage: 'Grammar analysis failed');
  }

  Future<Map<String, dynamic>> getSuggestions({
    required List<Map<String, String>> history,
    required String nativeLanguage,
    required String targetLanguage,
    String? token,
  }) async {
    final response = await http.post(
      Uri.parse(_suggestUrl),
      headers: _jsonHeaders(token: token),
      body: jsonEncode({
        'history': history,
        'native_language': nativeLanguage,
        'target_language': targetLanguage,
      }),
    );
    return _expectSuccess(response, fallbackMessage: 'Suggestions failed');
  }

  Future<Map<String, dynamic>> generateStory({
    String? prompt,
    required String genre,
    required String level,
    required String targetLanguage,
    required String nativeLanguage,
    bool isPublic = false,
    String? token,
  }) async {
    try {
      final response = await http
          .post(
            Uri.parse('$_storyUrl/generate'),
            headers: _jsonHeaders(token: token),
            body: jsonEncode({
              if (prompt != null && prompt.isNotEmpty) 'prompt': prompt,
              'genre': genre,
              'level': level,
              'target_language': targetLanguage,
              'native_language': nativeLanguage,
              'is_public': isPublic,
            }),
          )
          .timeout(const Duration(seconds: 240));
      return _expectSuccess(response,
          fallbackMessage: 'Failed to generate story');
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(
        'Story generation timed out. The server is busy — please try again.',
      );
    }
  }

  Future<List<dynamic>> getPublicStories(
      {String? targetLanguage, String? token}) async {
    final query = targetLanguage != null && targetLanguage.isNotEmpty
        ? '?target_language=$targetLanguage'
        : '';
    final response = await http.get(
      Uri.parse('$_storyUrl/public$query'),
      headers: token != null ? _authHeaders(token) : {},
    );
    return _decodeList(response, 'Failed to load public stories');
  }

  Future<List<dynamic>> getMyStories({String? token}) async {
    final response = await http.get(
      Uri.parse('$_storyUrl/mine'),
      headers: token != null ? _authHeaders(token) : {},
    );
    return _decodeList(response, 'Failed to load my stories');
  }

  Future<Map<String, dynamic>> getStoryById(
      {required int id, String? token}) async {
    final response = await http.get(
      Uri.parse('$_storyUrl/$id'),
      headers: token != null ? _authHeaders(token) : {},
    );
    return _expectSuccess(response, fallbackMessage: 'Failed to load story');
  }

  Future<void> deleteStory({required int id, String? token}) async {
    final response = await http.delete(
      Uri.parse('$_storyUrl/$id'),
      headers: token != null ? _authHeaders(token) : {},
    );
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ApiException('Failed to delete story',
          statusCode: response.statusCode);
    }
  }

  List<dynamic> _decodeList(http.Response response, String fallbackMessage) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      final body = response.body.trim();
      if (body.isEmpty) return [];
      final decoded = jsonDecode(body);
      if (decoded is List) return decoded;
      return [];
    }
    throw ApiException(fallbackMessage, statusCode: response.statusCode);
  }

  Future<void> saveChatMessage({
    required String scopeKey,
    required String role,
    required String content,
    String? phonetic,
    String? translatedContent,
    String? token,
  }) async {
    final response = await http.post(
      Uri.parse(_chatHistoryUrl),
      headers: _jsonHeaders(token: token),
      body: jsonEncode({
        'scope_key': scopeKey,
        'role': role,
        'content': content,
        'phonetic': phonetic,
        'translated_content': translatedContent,
      }),
    );
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ApiException('Failed to save message',
          statusCode: response.statusCode);
    }
  }

  Future<List<dynamic>> getChatHistory({
    required String scopeKey,
    String? token,
  }) async {
    final uri = Uri.parse(_chatHistoryUrl).replace(
      queryParameters: {'scope': scopeKey},
    );
    final response = await http.get(
      uri,
      headers: token != null ? _authHeaders(token) : {},
    );
    if (response.statusCode >= 200 && response.statusCode < 300) {
      final body = response.body.trim();
      if (body.isEmpty) return [];
      final decoded = jsonDecode(body);
      if (decoded is List) return decoded;
      return [];
    }
    throw ApiException('Failed to load history',
        statusCode: response.statusCode);
  }

  Future<void> clearChatHistory({
    required String scopeKey,
    String? token,
  }) async {
    final uri = Uri.parse(_chatHistoryUrl).replace(
      queryParameters: {'scope': scopeKey},
    );
    final response = await http.delete(
      uri,
      headers: token != null ? _authHeaders(token) : {},
    );
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ApiException('Failed to clear history',
          statusCode: response.statusCode);
    }
  }

  Future<Map<String, dynamic>> saveWord({
    required String word,
    required String translation,
    required String partOfSpeech,
    String? exampleSentence,
    String? exampleTranslation,
    required String targetLanguage,
    required String nativeLanguage,
    String? token,
  }) async {
    final response = await http.post(
      Uri.parse(_vocabularyUrl),
      headers: _jsonHeaders(token: token),
      body: jsonEncode({
        'word': word,
        'translation': translation,
        'part_of_speech': partOfSpeech,
        'example_sentence': exampleSentence,
        'example_translation': exampleTranslation,
        'target_language': targetLanguage,
        'native_language': nativeLanguage,
      }),
    );
    return _expectSuccess(response, fallbackMessage: 'Failed to save word');
  }

  Future<List<dynamic>> getSavedWords({String? token}) async {
    final response = await http.get(
      Uri.parse(_vocabularyUrl),
      headers: token != null ? _authHeaders(token) : {},
    );
    final body = response.body.trim();
    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (body.isEmpty) return [];
      final decoded = jsonDecode(body);
      if (decoded is List) return decoded;
      return [];
    }
    throw ApiException('Failed to load vocabulary',
        statusCode: response.statusCode);
  }

  Future<void> deleteWord({required int id, String? token}) async {
    final response = await http.delete(
      Uri.parse('$_vocabularyUrl/$id'),
      headers: token != null ? _authHeaders(token) : {},
    );
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ApiException('Failed to delete word',
          statusCode: response.statusCode);
    }
  }

  Future<Map<String, dynamic>> translateSentence({
    required String text,
    required String nativeLanguage,
    required String targetLanguage,
    String? token,
  }) async {
    final response = await http.post(
      Uri.parse(_translateSentenceUrl),
      headers: _jsonHeaders(token: token),
      body: jsonEncode({
        'text': text,
        'native_language': nativeLanguage,
        'target_language': targetLanguage,
      }),
    );
    return _expectSuccess(response, fallbackMessage: 'Translation failed');
  }

  Future<void> changePassword({
    required String token,
    required String currentPassword,
    required String newPassword,
  }) async {
    final response = await http.post(
      Uri.parse('$_authBaseUrl/change-password'),
      headers: _jsonHeaders(token: token),
      body: jsonEncode({
        'current_password': currentPassword,
        'new_password': newPassword,
      }),
    );
    _expectSuccess(response, fallbackMessage: 'Failed');
  }

  Future<void> deleteAccount(String token) async {
    final response = await http.delete(
      Uri.parse('$_authBaseUrl/delete'),
      headers: _authHeaders(token),
    );
    _expectSuccess(response, fallbackMessage: 'Failed');
  }

  Future<Map<String, dynamic>> _postAuth({
    required String path,
    required Map<String, dynamic> payload,
  }) async {
    final response = await http.post(
      Uri.parse('$_authBaseUrl/$path'),
      headers: _jsonHeaders(),
      body: jsonEncode(payload),
    );
    return _expectSuccess(response, fallbackMessage: 'Auth failed');
  }

  Map<String, String> _authHeaders(String token) {
    return {'Authorization': 'Bearer $token'};
  }

  Map<String, String> _jsonHeaders({String? token}) {
    final headers = <String, String>{'Content-Type': 'application/json'};
    if (token != null && token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }

  Map<String, dynamic> _expectSuccess(
    http.Response response, {
    required String fallbackMessage,
  }) {
    final raw = response.body.trimLeft().toLowerCase();
    if (raw.startsWith('<!doctype') || raw.startsWith('<html')) {
      throw ApiException(
        'Server busy — please try again in a moment.',
        statusCode: response.statusCode,
      );
    }
    final body = _decodeJson(response.body);
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return body;
    }
    final detail = body['detail']?.toString();
    throw ApiException(
      detail == null || detail.isEmpty ? fallbackMessage : detail,
      statusCode: response.statusCode,
    );
  }

  Map<String, dynamic> _decodeJson(String raw) {
    if (raw.trim().isEmpty) {
      return <String, dynamic>{};
    }
    final decoded = jsonDecode(raw);
    if (decoded is Map<String, dynamic>) {
      return decoded;
    }
    return <String, dynamic>{};
  }
}
