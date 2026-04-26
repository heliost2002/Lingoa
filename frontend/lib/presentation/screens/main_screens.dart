import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:provider/provider.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:lingora_frontend/core/localization/app_strings.dart';
import 'package:lingora_frontend/presentation/widgets/common/common.dart';
import 'package:lingora_frontend/data/repositories/lingora_repository.dart';
import 'package:lingora_frontend/core/providers/me_provider.dart';
import 'package:lingora_frontend/presentation/screens/tabs/academic/academic_tab_page.dart';
import 'package:lingora_frontend/presentation/screens/tabs/conversation/conversation_tab_page.dart';
import 'package:lingora_frontend/presentation/screens/tabs/general/general_tab_page.dart';
import 'package:lingora_frontend/presentation/screens/tabs/learn/learn_tab_page.dart';
import 'package:lingora_frontend/presentation/screens/tabs/revised/revised_tab_page.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    this.token,
    required this.onLogout,
    required this.nativeLanguage,
    required this.onNativeLanguageChanged,
    required this.themeMode,
    required this.onThemeModeChanged,
  });

  final String? token;
  final VoidCallback onLogout;
  final String nativeLanguage;
  final ValueChanged<String> onNativeLanguageChanged;
  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onThemeModeChanged;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class TopicAllScreen extends StatelessWidget {
  const TopicAllScreen({
    super.key,
    required this.title,
    required this.items,
    this.onSelect,
    required this.placeholder,
    required this.userName,
    required this.nativeLanguage,
    required this.targetLanguage,
    required this.token,
  });

  final String title;
  final List<String> items;
  final ValueChanged<String>? onSelect;
  final String placeholder;
  final String userName;
  final String nativeLanguage;
  final String targetLanguage;
  final String? token;
  static const List<String> _speakerPool = [
    'Leo',
    'Anna',
    'Felix',
    'Sophie',
    'Max',
    'Lena',
    'Jonas',
    'Mia',
    'Noah',
    'Emma',
    'Lea',
    'Ryan',
    'Clara',
    'Ben',
    'Olivia',
  ];

  String _speakerForTitle(String item) {
    final hash = item.runes.fold<int>(0, (sum, c) => sum + c);
    return _speakerPool[hash % _speakerPool.length];
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: cs.surface,
      appBar: AppBar(
        backgroundColor: cs.surface,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios_new_rounded,
            color: cs.onSurface,
          ),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          title,
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: cs.onSurface,
          ),
        ),
      ),
      body: ListView.separated(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        itemCount: items.length,
        separatorBuilder: (_, __) =>
            Divider(height: 28, color: cs.outlineVariant),
        itemBuilder: (context, index) {
          final item = items[index];
          return InkWell(
            onTap: () {
              final speaker = _speakerForTitle(item);
              onSelect?.call(item);
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => ConversationDetailScreen(
                    title: item,
                    speaker: speaker,
                    placeholder: placeholder,
                    userName: userName,
                    nativeLanguage: nativeLanguage,
                    targetLanguage: targetLanguage,
                    token: token,
                    topic: item,
                  ),
                ),
              );
            },
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    item,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: cs.onSurface,
                    ),
                  ),
                ),
                Icon(Icons.star_border_rounded, color: cs.onSurfaceVariant),
                const SizedBox(width: 6),
                Icon(Icons.chevron_right_rounded, color: cs.onSurfaceVariant),
              ],
            ),
          );
        },
      ),
    );
  }
}

class ConversationDetailScreen extends StatefulWidget {
  const ConversationDetailScreen({
    super.key,
    required this.title,
    required this.speaker,
    required this.placeholder,
    required this.userName,
    required this.nativeLanguage,
    required this.targetLanguage,
    required this.token,
    this.level,
    this.topic,
    this.chatMode = 'conversation',
    this.academicSkill,
    this.academicTopicKey,
  });

  final String title;
  final String speaker;
  final String placeholder;
  final String userName;
  final String nativeLanguage;
  final String targetLanguage;
  final String? token;
  final String? level;
  final String? topic;
  final String chatMode;
  final String? academicSkill;
  final String? academicTopicKey;

  @override
  State<ConversationDetailScreen> createState() =>
      _ConversationDetailScreenState();
}

class _ConversationDetailScreenState extends State<ConversationDetailScreen> {
  final LingoraRepository _repository = LingoraRepository();

  final TextEditingController _inputController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final List<_ChatEntry> _messages = [];
  bool _sending = false;
  String? _selectionMode;
  bool _toolLoading = false;
  bool _vocabMode = false;

  final FlutterTts _flutterTts = FlutterTts();
  final stt.SpeechToText _speech = stt.SpeechToText();
  bool _isListening = false;
  bool _speechAvailable = false;
  List<String> _suggestions = [];
  bool _suggestionsLoading = false;
  bool _showSuggestions = false;
  bool _teachingMode = false;

  String _stripHtml(String value) {
    var cleaned = value.replaceAll(RegExp(r'<[^>]*>'), '');
    cleaned = cleaned
        .replaceAll('&nbsp;', ' ')
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>')
        .replaceAll('&amp;', '&')
        .replaceAll('&quot;', '"')
        .replaceAll('&#39;', "'");
    return cleaned.trim();
  }

  String _tLang(String key) => AppStrings.of(widget.targetLanguage, key);
  String _tNative(String key) => AppStrings.of(widget.nativeLanguage, key);

  static const _ttsLangMap = {
    'en': 'en-US',
    'ja': 'ja-JP',
    'ko': 'ko-KR',
    'zh-Hant': 'zh-TW',
    'fr': 'fr-FR',
    'de': 'de-DE',
    'es': 'es-ES',
  };

  String? get _scopeKey {
    if (widget.chatMode == 'academic' &&
        widget.academicSkill != null &&
        widget.academicSkill!.isNotEmpty) {
      final topicKey = widget.academicTopicKey;
      if (topicKey != null && topicKey.isNotEmpty) {
        return 'academic:${widget.academicSkill}:$topicKey';
      }
      return 'academic:${widget.academicSkill}';
    }
    if (widget.level != null && widget.level!.isNotEmpty) {
      return 'level:${widget.level}';
    }
    if (widget.topic != null && widget.topic!.isNotEmpty) {
      return 'topic:${widget.topic}';
    }
    return null;
  }

  @override
  void initState() {
    super.initState();
    _initTts();
    _initSpeech();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    final scope = _scopeKey;
    if (scope == null) return;
    try {
      final rows = await _repository.getChatHistory(
        scopeKey: scope,
        token: widget.token,
      );
      if (!mounted || rows.isEmpty) return;
      setState(() {
        for (final r in rows) {
          final m = Map<String, dynamic>.from(r as Map);
          final entry = _ChatEntry(
            role: m['role']?.toString() ?? 'assistant',
            content: m['content']?.toString() ?? '',
            phonetic: m['phonetic']?.toString(),
          );
          entry.translatedContent = m['translated_content']?.toString();
          _messages.add(entry);
        }
      });
      _scrollToBottom();
    } catch (_) {}
  }

  Future<void> _persistMessage(_ChatEntry entry) async {
    final scope = _scopeKey;
    if (scope == null) return;
    try {
      await _repository.saveChatMessage(
        scopeKey: scope,
        role: entry.role,
        content: entry.content,
        phonetic: entry.phonetic,
        translatedContent: entry.translatedContent,
        token: widget.token,
      );
    } catch (_) {}
  }

  Future<void> _initTts() async {
    await _flutterTts.setSpeechRate(0.5);
    await _flutterTts.setPitch(1.0);
    await _flutterTts.setVolume(1.0);
  }

  Future<void> _initSpeech() async {
    _speechAvailable = await _speech.initialize();
    if (mounted) setState(() {});
  }

  Future<void> _speak(String text) async {
    final lang = _ttsLangMap[widget.targetLanguage] ?? 'en-US';
    await _flutterTts.setLanguage(lang);
    await _flutterTts.speak(text);
  }

  Future<void> _toggleSuggestions() async {
    if (_showSuggestions && !_suggestionsLoading) {
      setState(() {
        _showSuggestions = false;
        _suggestions = [];
      });
      return;
    }
    if (_suggestionsLoading) return;
    setState(() {
      _showSuggestions = true;
      _suggestionsLoading = true;
      _suggestions = [];
    });

    try {
      final history =
          _messages.map((m) => {'role': m.role, 'content': m.content}).toList();
      final data = await _repository.getSuggestions(
        history: history,
        nativeLanguage: widget.nativeLanguage,
        targetLanguage: widget.targetLanguage,
        token: widget.token,
      );
      final raw = data['suggestions'] as List<dynamic>? ?? [];
      if (mounted) {
        setState(() {
          _suggestions = raw.map((e) => e.toString()).toList();
          _suggestionsLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _suggestionsLoading = false;
          _showSuggestions = false;
          _suggestions = [];
        });
      }
    }
  }

  void _useSuggestion(String text) {
    setState(() {
      _showSuggestions = false;
      _suggestions = [];
      _suggestionsLoading = false;
    });
    _inputController.text = text;
    _sendMessage();
  }

  Future<void> _toggleListening() async {
    if (_isListening) {
      await _speech.stop();
      setState(() => _isListening = false);
      return;
    }
    if (!_speechAvailable) return;

    final lang = _ttsLangMap[widget.targetLanguage] ?? 'en-US';
    setState(() => _isListening = true);
    await _speech.listen(
      localeId: lang,
      onResult: (result) {
        if (result.finalResult && result.recognizedWords.isNotEmpty) {
          _inputController.text = result.recognizedWords;
          setState(() => _isListening = false);
          _sendMessage();
        }
      },
    );
  }

  @override
  void dispose() {
    _inputController.dispose();
    _scrollController.dispose();
    _flutterTts.stop();
    _speech.stop();
    super.dispose();
  }

  Future<void> _confirmResetConversation() async {
    if (_messages.isEmpty || _sending) {
      return;
    }
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(_tNative('reset_conversation_title')),
          content: Text(_tNative('reset_conversation_message')),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(AppStrings.of(widget.nativeLanguage, 'cancel')),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(AppStrings.of(widget.nativeLanguage, 'confirm')),
            ),
          ],
        );
      },
    );

    if (confirmed == true && mounted) {
      setState(() {
        _messages.clear();
      });
      final scope = _scopeKey;
      if (scope != null) {
        try {
          await _repository.clearChatHistory(
            scopeKey: scope,
            token: widget.token,
          );
        } catch (_) {}
      }
    }
  }

  Future<void> _sendMessage() async {
    final text = _inputController.text.trim();
    if (text.isEmpty || _sending) {
      return;
    }
    setState(() {
      _sending = true;
      _messages.add(_ChatEntry(role: 'user', content: text));
    });
    _inputController.clear();
    _scrollToBottom();

    try {
      final history = _messages
          .take(_messages.length - 1)
          .map((m) => {'role': m.role, 'content': m.content})
          .toList();
      final data = await _repository.sendChat(
        prompt: text,
        history: history,
        nativeLanguage: widget.nativeLanguage,
        targetLanguage: widget.targetLanguage,
        level: widget.level,
        topic: widget.topic,
        mode: widget.chatMode,
        academicSkill: widget.academicSkill,
        teachingMode: _teachingMode,
        token: widget.token,
      );
      final translatedPrompt = _stripHtml(
        data['translated_prompt']?.toString().trim() ?? '',
      );
      final translatedPromptPhonetic = _stripHtml(
          data['translated_prompt_phonetic']?.toString().trim() ?? '');
      final reply = _stripHtml(data['reply']?.toString() ?? '');
      final replyPhonetic =
          _stripHtml(data['reply_phonetic']?.toString().trim() ?? '');
      _ChatEntry? persistedUser;
      late final _ChatEntry persistedAssistant;
      setState(() {
        if (_messages.isNotEmpty && translatedPrompt.isNotEmpty) {
          final last = _messages.last;
          if (last.role == 'user') {
            final replaced = _ChatEntry(
              role: 'user',
              content: translatedPrompt,
              phonetic: translatedPromptPhonetic,
            );
            _messages[_messages.length - 1] = replaced;
            persistedUser = replaced;
          }
        }
        persistedAssistant = _ChatEntry(
          role: 'assistant',
          content: reply.isEmpty ? '...' : reply,
          phonetic: replyPhonetic,
        );
        _messages.add(persistedAssistant);
      });
      if (persistedUser != null) {
        await _persistMessage(persistedUser!);
      } else {
        await _persistMessage(_ChatEntry(role: 'user', content: text));
      }
      await _persistMessage(persistedAssistant);
    } on ApiException catch (exc) {
      setState(() {
        _messages.add(
          _ChatEntry(role: 'assistant', content: 'Error: ${exc.message}'),
        );
      });
    } catch (exc) {
      setState(() {
        _messages.add(
          _ChatEntry(role: 'assistant', content: 'Error: $exc'),
        );
      });
    } finally {
      if (mounted) {
        setState(() => _sending = false);
      }
      _scrollToBottom();
    }
  }

  void _toggleGrammarMode() {
    setState(() {
      _selectionMode = _selectionMode == 'grammar' ? null : 'grammar';
    });
  }

  void _onMessageTapped(_ChatEntry entry) {
    if (_selectionMode == 'grammar') {
      _showGrammarSheet(entry.content);
    }
  }

  Future<void> _translateMessage(_ChatEntry entry) async {
    if (entry.isTranslating || entry.translatedContent != null) return;
    setState(() => entry.isTranslating = true);

    try {
      final data = await _repository.translateSentence(
        text: entry.content,
        nativeLanguage: widget.nativeLanguage,
        targetLanguage: widget.targetLanguage,
        token: widget.token,
      );
      if (mounted) {
        setState(() {
          entry.translatedContent = data['translation']?.toString() ?? '';
        });
      }
    } on ApiException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.message)),
        );
      }
    } finally {
      if (mounted) setState(() => entry.isTranslating = false);
    }
  }

  Future<void> _lookupWord(String word) async {
    if (word.trim().isEmpty) return;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => _DictionarySheet(
        word: word.trim(),
        repository: _repository,
        nativeLanguage: widget.nativeLanguage,
        targetLanguage: widget.targetLanguage,
        token: widget.token,
        tNative: _tNative,
      ),
    );
  }

  void _showGrammarSheet(String text) {
    final cs = Theme.of(context).colorScheme;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(ctx).viewInsets.bottom,
            left: 20,
            right: 20,
            top: 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _tNative('grammar_input_title'),
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: cs.onSurface,
                ),
              ),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: cs.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(text,
                    style: TextStyle(fontSize: 15, color: cs.onSurface)),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed:
                      _toolLoading ? null : () => _analyzeGrammar(text, ctx),
                  child: Text(
                    _toolLoading ? _tNative('analyzing') : _tNative('submit'),
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _analyzeGrammar(String text, BuildContext sheetCtx) async {
    setState(() => _toolLoading = true);

    try {
      final data = await _repository.analyzeGrammar(
        text: text,
        nativeLanguage: widget.nativeLanguage,
        targetLanguage: widget.targetLanguage,
        token: widget.token,
      );
      if (mounted && sheetCtx.mounted) {
        Navigator.of(sheetCtx).pop();
        _showGrammarResult(
          original: data['original']?.toString() ?? text,
          analysis: data['analysis']?.toString() ?? '',
        );
      }
    } on ApiException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.message)),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _toolLoading = false;
          _selectionMode = null;
        });
      }
    }
  }

  void _showGrammarResult(
      {required String original, required String analysis}) {
    final cs = Theme.of(context).colorScheme;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => DraggableScrollableSheet(
        initialChildSize: 0.5,
        minChildSize: 0.3,
        maxChildSize: 0.85,
        expand: false,
        builder: (ctx, scrollCtrl) => Padding(
          padding: const EdgeInsets.all(20),
          child: ListView(
            controller: scrollCtrl,
            children: [
              Text(
                _tNative('grammar_result_title'),
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: cs.onSurface,
                ),
              ),
              const Divider(),
              Text(
                original,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: cs.onSurface,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                analysis,
                style: TextStyle(height: 1.5, color: cs.onSurface),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _scrollToBottom() {
    if (!_scrollController.hasClients) return;
    Future.delayed(const Duration(milliseconds: 80), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent + 120,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: cs.surface,
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 4, 8),
              child: Row(
                children: [
                  IconButton(
                    icon: Icon(
                      Icons.arrow_back_ios_new_rounded,
                      color: cs.onSurface,
                    ),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  Expanded(
                    child: Text(
                      widget.title,
                      textAlign: TextAlign.center,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: cs.onSurface,
                      ),
                    ),
                  ),
                  if (widget.topic != null &&
                      widget.level == null &&
                      widget.chatMode != 'academic')
                    IconButton(
                      tooltip: _tNative('teaching_mode'),
                      onPressed: _sending
                          ? null
                          : () =>
                              setState(() => _teachingMode = !_teachingMode),
                      icon: Icon(
                        Icons.school_rounded,
                        size: 20,
                        color: _teachingMode ? cs.primary : cs.onSurfaceVariant,
                      ),
                    ),
                  IconButton(
                    tooltip: _tNative('mic_button'),
                    onPressed: _sending ? null : _toggleListening,
                    icon: Icon(
                      _isListening ? Icons.mic_rounded : Icons.mic_none_rounded,
                      size: 20,
                      color: _isListening ? cs.error : cs.onSurfaceVariant,
                    ),
                  ),
                  IconButton(
                    tooltip: _tNative('vocab_button'),
                    onPressed: _sending
                        ? null
                        : () => setState(() => _vocabMode = !_vocabMode),
                    icon: Icon(
                      Icons.translate_rounded,
                      size: 20,
                      color: _vocabMode ? cs.primary : cs.onSurfaceVariant,
                    ),
                  ),
                  IconButton(
                    tooltip: _tNative('grammar_button'),
                    onPressed: _sending ? null : _toggleGrammarMode,
                    icon: Icon(
                      Icons.auto_stories_rounded,
                      size: 20,
                      color: _selectionMode == 'grammar'
                          ? cs.primary
                          : cs.onSurfaceVariant,
                    ),
                  ),
                  IconButton(
                    tooltip: _tNative('reset_conversation'),
                    onPressed: _confirmResetConversation,
                    icon: Icon(
                      Icons.autorenew_rounded,
                      size: 20,
                      color: _messages.isEmpty || _sending
                          ? cs.outline
                          : cs.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            if (_teachingMode)
              Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                color: cs.primaryContainer,
                child: Row(
                  children: [
                    Icon(Icons.school_rounded,
                        size: 16, color: cs.onPrimaryContainer),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _tNative('teaching_mode_hint'),
                        style: TextStyle(
                            color: cs.onPrimaryContainer, fontSize: 13),
                      ),
                    ),
                  ],
                ),
              ),
            if (_isListening)
              Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                color: cs.errorContainer,
                child: Row(
                  children: [
                    Icon(Icons.mic_rounded,
                        size: 16, color: cs.onErrorContainer),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _tNative('listening'),
                        style: TextStyle(
                          color: cs.onErrorContainer,
                          fontSize: 13,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: _toggleListening,
                      child: Text(_tNative('exit_selection_mode')),
                    ),
                  ],
                ),
              ),
            if (_selectionMode == 'grammar')
              Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                color: cs.primaryContainer,
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        _tNative('grammar_mode_hint'),
                        style: TextStyle(
                          color: cs.onPrimaryContainer,
                          fontSize: 13,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: () => setState(() => _selectionMode = null),
                      child: Text(_tNative('exit_selection_mode')),
                    ),
                  ],
                ),
              ),
            Expanded(
              child: SingleChildScrollView(
                controller: _scrollController,
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.speaker,
                      style: TextStyle(
                        color: cs.onSurface,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: cs.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _tLang('conv_intro_title'),
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: cs.onSurface,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            _tLang('conv_intro_body'),
                            style: TextStyle(color: cs.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    const SizedBox(height: 16),
                    ..._messages.map(_buildMessage),
                    if (_sending) _buildTypingIndicator(),
                  ],
                ),
              ),
            ),
            if (_showSuggestions)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                decoration: BoxDecoration(
                  color: cs.surfaceContainer,
                  border: Border(
                      top: BorderSide(
                          color: cs.outlineVariant.withValues(alpha: 0.3))),
                ),
                child: _suggestionsLoading
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                    strokeWidth: 2, color: cs.primary),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                _tNative('suggest_loading'),
                                style: TextStyle(
                                    fontSize: 13, color: cs.onSurfaceVariant),
                              ),
                            ],
                          ),
                        ),
                      )
                    : Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: _suggestions
                            .map((s) => ActionChip(
                                  label: Text(s,
                                      style: TextStyle(
                                          fontSize: 13, color: cs.onSurface)),
                                  backgroundColor: cs.surfaceContainerHighest,
                                  side: BorderSide(color: cs.outlineVariant),
                                  onPressed: () => _useSuggestion(s),
                                ))
                            .toList(),
                      ),
              ),
            Row(
              children: [
                IconButton(
                  tooltip: _tNative('suggest_button'),
                  onPressed: _sending ? null : _toggleSuggestions,
                  icon: Icon(
                    Icons.lightbulb_outline_rounded,
                    color: _showSuggestions ? cs.primary : cs.onSurfaceVariant,
                  ),
                ),
                Expanded(
                  child: EnhancedChatInputWidget(
                    textController: _inputController,
                    onSendMessage: _sendMessage,
                    hintText: widget.placeholder,
                    enabled: !_sending,
                    isSending: _sending,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  static const _compoundPrefixes = {
    'in',
    'on',
    'at',
    'to',
    'of',
    'by',
    'up',
    'an',
    'am',
    'im',
    'um',
    'the',
    'der',
    'die',
    'das',
    'den',
    'dem',
    'des',
    'ein',
    'eine',
    'einem',
    'einen',
    'le',
    'la',
    'les',
    'un',
    'une',
    'el',
    'los',
    'las',
    'del',
    'no',
    'の',
    'を',
    'に',
    'は',
    'が',
    'で',
    'と',
    'も',
    'へ',
  };

  List<String> _splitWords(String text) {
    final cjkPattern = RegExp(r'[\u4E00-\u9FFF\u3040-\u309F\u30A0-\u30FF]');
    if (cjkPattern.hasMatch(text)) {
      return text.split('').where((c) => c.trim().isNotEmpty).toList();
    }
    final koreanPattern = RegExp(r'[\uAC00-\uD7AF]');
    if (koreanPattern.hasMatch(text)) {
      return text.split(RegExp(r'\s+')).where((s) => s.isNotEmpty).toList();
    }
    final raw = text.split(RegExp(r'\s+')).where((s) => s.isNotEmpty).toList();
    final result = <String>[];
    for (var i = 0; i < raw.length; i++) {
      if (_compoundPrefixes.contains(raw[i].toLowerCase()) &&
          i + 1 < raw.length) {
        result.add('${raw[i]} ${raw[i + 1]}');
        i++;
      } else {
        result.add(raw[i]);
      }
    }
    return result;
  }

  Widget _buildTappableText(String text, Color textColor) {
    final words = _splitWords(text);
    return Wrap(
      children: words.map((word) {
        final trimmed = word.trim();
        if (trimmed.isEmpty) {
          return Text(' ', style: TextStyle(color: textColor, height: 1.35));
        }
        return GestureDetector(
          onTap: () => _lookupWord(trimmed),
          child: Text(
            word,
            style: TextStyle(
              color: textColor,
              height: 1.35,
              decoration: TextDecoration.underline,
              decorationColor: textColor.withValues(alpha: 0.3),
              decorationStyle: TextDecorationStyle.dotted,
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildMessage(_ChatEntry entry) {
    final isUser = entry.role == 'user';
    final alignment = isUser ? Alignment.centerRight : Alignment.centerLeft;
    final name = isUser ? widget.userName : widget.speaker;
    final cs = Theme.of(context).colorScheme;
    final textColor = isUser ? cs.onPrimaryContainer : cs.onSurface;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Align(
          alignment: alignment,
          child: Padding(
            padding: EdgeInsets.only(
              top: 8,
              left: isUser ? 44 : 0,
              right: isUser ? 0 : 44,
            ),
            child: Text(
              name,
              style: TextStyle(
                color: cs.onSurfaceVariant,
                fontWeight: FontWeight.w600,
                fontSize: 12,
              ),
            ),
          ),
        ),
        Align(
          alignment: alignment,
          child: GestureDetector(
            onTap: _selectionMode == 'grammar'
                ? () => _onMessageTapped(entry)
                : null,
            child: Container(
              margin: EdgeInsets.only(
                top: 6,
                left: isUser ? 44 : 0,
                right: isUser ? 0 : 44,
                bottom: 4,
              ),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color:
                    isUser ? cs.primaryContainer : cs.surfaceContainerHighest,
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(16),
                  topRight: const Radius.circular(16),
                  bottomLeft: Radius.circular(isUser ? 16 : 4),
                  bottomRight: Radius.circular(isUser ? 4 : 16),
                ),
                border: Border.all(
                  color: _selectionMode == 'grammar'
                      ? cs.primary.withValues(alpha: 0.5)
                      : cs.outlineVariant.withValues(alpha: 0.45),
                  width: _selectionMode == 'grammar' ? 1.5 : 1.0,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (_vocabMode)
                    _buildTappableText(entry.content, textColor)
                  else
                    Text(
                      entry.content,
                      style: TextStyle(color: textColor, height: 1.35),
                    ),
                  if (entry.phonetic != null && entry.phonetic!.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      entry.phonetic!,
                      style: TextStyle(
                        fontSize: 12,
                        color: cs.onSurfaceVariant,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      GestureDetector(
                        onTap: () => _speak(entry.content),
                        child: Icon(
                          Icons.volume_up_rounded,
                          size: 18,
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                      const Spacer(),
                      GestureDetector(
                        onTap: entry.isTranslating
                            ? null
                            : () => _translateMessage(entry),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.g_translate_rounded,
                              size: 14,
                              color: cs.primary,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              entry.isTranslating
                                  ? _tNative('translating')
                                  : _tNative('translate_sentence'),
                              style: TextStyle(
                                fontSize: 12,
                                color: cs.primary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  if (entry.translatedContent != null) ...[
                    const SizedBox(height: 6),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: cs.surface.withValues(alpha: 0.6),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        entry.translatedContent!,
                        style: TextStyle(
                          fontSize: 13,
                          color: cs.onSurfaceVariant,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTypingIndicator() {
    final cs = Theme.of(context).colorScheme;
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(top: 8, right: 44, bottom: 4),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: cs.surfaceContainerHighest,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(16),
            topRight: Radius.circular(16),
            bottomLeft: Radius.circular(4),
            bottomRight: Radius.circular(16),
          ),
          border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.45)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.bolt_rounded, size: 14, color: cs.primary),
            const SizedBox(width: 6),
            Text(
              _tNative('ai_typing'),
              style: TextStyle(
                color: cs.onSurfaceVariant,
                fontSize: 12,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HomeScreenState extends State<HomeScreen> {
  final LingoraRepository _repository = LingoraRepository();
  late final MeController _meController;
  int _selectedNav = 0;

  String t(String key) => AppStrings.of(widget.nativeLanguage, key);

  String _speakerForTitle(String item) {
    final hash = item.runes.fold<int>(0, (sum, c) => sum + c);
    return TopicAllScreen
        ._speakerPool[hash % TopicAllScreen._speakerPool.length];
  }

  @override
  void initState() {
    super.initState();
    _meController = MeController(repository: _repository);
    _meController.ensureLoaded(widget.token);
  }

  @override
  void didUpdateWidget(covariant HomeScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.token != widget.token) {
      _meController.ensureLoaded(widget.token, force: true);
    }
  }

  @override
  void dispose() {
    _meController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<MeController>.value(
      value: _meController,
      child: Consumer<MeController>(
        builder: (context, me, _) => Scaffold(
          body: SafeArea(
            child: IndexedStack(
              index: _selectedNav,
              children: [
                ConversationTabPage(
                  nativeLanguage: widget.nativeLanguage,
                  targetLanguage: me.targetLanguage ?? 'en',
                  onLessonSelected: me.setCurrentLessonTitle,
                  onOpenTopicChat: (title) {
                    me.setCurrentLessonTitle(title);
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => ConversationDetailScreen(
                          title: title,
                          speaker: _speakerForTitle(title),
                          placeholder: t('chat_placeholder'),
                          userName: me.username ?? t('loading'),
                          nativeLanguage: widget.nativeLanguage,
                          targetLanguage: me.targetLanguage ?? 'en',
                          token: widget.token,
                          topic: title,
                        ),
                      ),
                    );
                  },
                ),
                AcademicTabPage(
                  nativeLanguage: widget.nativeLanguage,
                  onOpenAcademicLesson: (title, skill, topicKey) {
                    me.setAcademicTabTitle(title);
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => ConversationDetailScreen(
                          title: title,
                          speaker: 'Academic Tutor',
                          placeholder: t('chat_placeholder'),
                          userName: me.username ?? t('loading'),
                          nativeLanguage: widget.nativeLanguage,
                          targetLanguage: me.targetLanguage ?? 'en',
                          token: widget.token,
                          topic: title,
                          chatMode: 'academic',
                          academicSkill: skill,
                          academicTopicKey: topicKey,
                        ),
                      ),
                    );
                  },
                ),
                LearnTabPage(nativeLanguage: widget.nativeLanguage),
                RevisedTabPage(nativeLanguage: widget.nativeLanguage),
                GeneralTabPage(
                  token: widget.token,
                  nativeLanguage: widget.nativeLanguage,
                  onLogout: widget.onLogout,
                  onOpenLearnTab: () => setState(() => _selectedNav = 2),
                  onNativeLanguageChanged: widget.onNativeLanguageChanged,
                  themeMode: widget.themeMode,
                  onThemeModeChanged: widget.onThemeModeChanged,
                ),
              ],
            ),
          ),
          bottomNavigationBar: HomeBottomNavigation(
            currentIndex: _selectedNav,
            onTap: (i) => setState(() => _selectedNav = i),
            translate: t,
            currentLessonTitle: me.currentLessonTitle,
            academicTabTitle: me.academicTabTitle,
            learnTabTitle: me.learnTabTitle,
            hideFeedback: me.hideFeedback,
          ),
        ),
      ),
    );
  }
}

class _DictionarySheet extends StatefulWidget {
  const _DictionarySheet({
    required this.word,
    required this.repository,
    required this.nativeLanguage,
    required this.targetLanguage,
    required this.token,
    required this.tNative,
  });

  final String word;
  final LingoraRepository repository;
  final String nativeLanguage;
  final String targetLanguage;
  final String? token;
  final String Function(String) tNative;

  @override
  State<_DictionarySheet> createState() => _DictionarySheetState();
}

class _DictionarySheetState extends State<_DictionarySheet> {
  final FlutterTts _tts = FlutterTts();
  bool _loading = true;
  String _translation = '';
  String _pos = '';
  List<Map<String, String>> _examples = [];
  String? _error;
  bool _saved = false;

  static const _ttsLangMap = {
    'en': 'en-US',
    'ja': 'ja-JP',
    'ko': 'ko-KR',
    'zh-Hant': 'zh-TW',
    'fr': 'fr-FR',
    'de': 'de-DE',
    'es': 'es-ES',
  };

  Future<void> _speak(String text) async {
    final lang = _ttsLangMap[widget.targetLanguage] ?? 'en-US';
    await _tts.setLanguage(lang);
    await _tts.setSpeechRate(0.5);
    await _tts.setPitch(1.0);
    await _tts.speak(text);
  }

  Future<void> _saveWord() async {
    if (_saved) return;
    try {
      await widget.repository.saveWord(
        word: widget.word,
        translation: _translation,
        partOfSpeech: _pos,
        exampleSentence: _examples.isNotEmpty ? _examples[0]['sentence'] : null,
        exampleTranslation:
            _examples.isNotEmpty ? _examples[0]['translation'] : null,
        targetLanguage: widget.targetLanguage,
        nativeLanguage: widget.nativeLanguage,
        token: widget.token,
      );
      if (mounted) setState(() => _saved = true);
    } catch (_) {}
  }

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _tts.stop();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final data = await widget.repository.translateVocab(
        text: widget.word,
        nativeLanguage: widget.nativeLanguage,
        targetLanguage: widget.targetLanguage,
        token: widget.token,
      );
      if (!mounted) return;
      final rawExamples = data['examples'] as List<dynamic>? ?? [];
      setState(() {
        _translation = data['translation']?.toString() ?? '';
        _pos = data['part_of_speech']?.toString() ?? '';
        _examples = rawExamples
            .map((e) => {
                  'sentence': (e['sentence'] ?? '').toString(),
                  'translation': (e['translation'] ?? '').toString(),
                })
            .toList();
        _loading = false;
      });
    } on ApiException catch (e) {
      if (mounted) {
        setState(() {
          _error = e.message;
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = '$e';
          _loading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final t = widget.tNative;

    if (_loading) {
      return Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              widget.word,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: cs.onSurface,
              ),
            ),
            const SizedBox(height: 20),
            const CircularProgressIndicator(),
            const SizedBox(height: 20),
          ],
        ),
      );
    }

    if (_error != null) {
      return Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Error: $_error', style: TextStyle(color: cs.error)),
            const SizedBox(height: 16),
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: cs.outlineVariant,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Icon(Icons.menu_book_rounded, size: 20, color: cs.primary),
              const SizedBox(width: 8),
              Text(
                t('dictionary'),
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: cs.onSurface,
                ),
              ),
            ],
          ),
          const Divider(height: 20),
          Row(
            children: [
              Expanded(
                child: Text(
                  widget.word,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: cs.onSurface,
                  ),
                ),
              ),
              IconButton(
                onPressed: _saved ? null : _saveWord,
                icon: Icon(
                  _saved ? Icons.bookmark_rounded : Icons.bookmark_add_outlined,
                  size: 22,
                  color: _saved ? cs.primary : cs.onSurfaceVariant,
                ),
                visualDensity: VisualDensity.compact,
              ),
              IconButton(
                onPressed: () => _speak(widget.word),
                icon:
                    Icon(Icons.volume_up_rounded, size: 22, color: cs.primary),
                visualDensity: VisualDensity.compact,
              ),
            ],
          ),
          if (_pos.isNotEmpty) ...[
            const SizedBox(height: 4),
            Chip(
              label: Text(_pos),
              labelStyle:
                  TextStyle(fontSize: 12, color: cs.onSecondaryContainer),
              backgroundColor: cs.secondaryContainer,
              side: BorderSide.none,
              visualDensity: VisualDensity.compact,
            ),
          ],
          const SizedBox(height: 12),
          Text(
            t('definition'),
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: cs.onSurface,
              decoration: TextDecoration.underline,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            _translation,
            style: TextStyle(fontSize: 15, color: cs.onSurface),
          ),
          if (_examples.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text(
              t('examples'),
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: cs.onSurface,
                decoration: TextDecoration.underline,
              ),
            ),
            const SizedBox(height: 8),
            ..._examples.map((ex) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          GestureDetector(
                            onTap: () => _speak(ex['sentence'] ?? ''),
                            child: Padding(
                              padding: const EdgeInsets.only(top: 2, right: 6),
                              child: Icon(Icons.volume_up_rounded,
                                  size: 16, color: cs.primary),
                            ),
                          ),
                          Expanded(
                            child: Text(
                              ex['sentence'] ?? '',
                              style: TextStyle(
                                fontSize: 14,
                                color: cs.primary,
                                height: 1.4,
                              ),
                            ),
                          ),
                        ],
                      ),
                      Padding(
                        padding: const EdgeInsets.only(left: 22),
                        child: Text(
                          ex['translation'] ?? '',
                          style: TextStyle(
                            fontSize: 13,
                            color: cs.onSurfaceVariant,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                )),
          ],
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}

class _ChatEntry {
  _ChatEntry({required this.role, required this.content, this.phonetic});

  final String role;
  final String content;
  final String? phonetic;
  String? translatedContent;
  bool isTranslating = false;
}
