import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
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
  });

  final String title;
  final String speaker;
  final String placeholder;
  final String userName;
  final String nativeLanguage;
  final String targetLanguage;
  final String? token;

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

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    _inputController.dispose();
    _scrollController.dispose();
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
      setState(() {
        if (_messages.isNotEmpty && translatedPrompt.isNotEmpty) {
          final last = _messages.last;
          if (last.role == 'user') {
            _messages[_messages.length - 1] = _ChatEntry(
              role: 'user',
              content: translatedPrompt,
              phonetic: translatedPromptPhonetic,
            );
          }
        }
        _messages.add(
          _ChatEntry(
            role: 'assistant',
            content: reply.isEmpty ? '...' : reply,
            phonetic: replyPhonetic,
          ),
        );
      });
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

  void _toggleVocabMode() {
    setState(() {
      _selectionMode = _selectionMode == 'vocab' ? null : 'vocab';
    });
  }

  void _toggleGrammarMode() {
    setState(() {
      _selectionMode = _selectionMode == 'grammar' ? null : 'grammar';
    });
  }

  void _onMessageTapped(_ChatEntry entry) {
    if (_selectionMode == 'vocab') {
      _showVocabSheet(entry.content);
    } else if (_selectionMode == 'grammar') {
      _showGrammarSheet(entry.content);
    }
  }

  void _showVocabSheet(String initialText) {
    final editController = TextEditingController(text: initialText);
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
                _tNative('vocab_input_title'),
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: cs.onSurface,
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: editController,
                maxLines: 3,
                decoration: InputDecoration(
                  hintText: _tNative('vocab_input_hint'),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _toolLoading
                      ? null
                      : () => _lookupVocab(editController.text.trim(), ctx),
                  child: Text(
                    _toolLoading
                        ? _tNative('translating')
                        : _tNative('submit'),
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    ).then((_) => editController.dispose());
  }

  Future<void> _lookupVocab(String text, BuildContext sheetContext) async {
    if (text.isEmpty) return;
    setState(() => _toolLoading = true);

    try {
      final data = await _repository.translateVocab(
        text: text,
        nativeLanguage: widget.nativeLanguage,
        targetLanguage: widget.targetLanguage,
        token: widget.token,
      );
      if (mounted && sheetContext.mounted) {
        Navigator.of(sheetContext).pop();
        _showVocabResult(
          original: data['original']?.toString() ?? text,
          translation: data['translation']?.toString() ?? '',
          partOfSpeech: data['part_of_speech']?.toString() ?? '',
        );
      }
    } on ApiException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.message)),
        );
      }
    } finally {
      if (mounted) setState(() { _toolLoading = false; _selectionMode = null; });
    }
  }

  void _showVocabResult({
    required String original,
    required String translation,
    required String partOfSpeech,
  }) {
    final cs = Theme.of(context).colorScheme;
    showModalBottomSheet(
      context: context,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _tNative('vocab_result_title'),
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
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: cs.onSurface,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              translation,
              style: TextStyle(fontSize: 16, color: cs.primary),
            ),
            const SizedBox(height: 8),
            Chip(
              label: Text(partOfSpeech),
              labelStyle: TextStyle(color: cs.onSecondaryContainer),
              backgroundColor: cs.secondaryContainer,
              side: BorderSide.none,
            ),
            const SizedBox(height: 16),
          ],
        ),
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
                child: Text(text, style: TextStyle(fontSize: 15, color: cs.onSurface)),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _toolLoading
                      ? null
                      : () => _analyzeGrammar(text, ctx),
                  child: Text(
                    _toolLoading
                        ? _tNative('analyzing')
                        : _tNative('submit'),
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
      if (mounted) setState(() { _toolLoading = false; _selectionMode = null; });
    }
  }

  void _showGrammarResult({required String original, required String analysis}) {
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
                  IconButton(
                    tooltip: _tNative('vocab_button'),
                    onPressed: _sending ? null : _toggleVocabMode,
                    icon: Icon(
                      Icons.translate_rounded,
                      size: 20,
                      color: _selectionMode == 'vocab'
                          ? cs.primary
                          : cs.onSurfaceVariant,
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
            if (_selectionMode != null)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                color: cs.primaryContainer,
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        _selectionMode == 'vocab'
                            ? _tNative('vocab_mode_hint')
                            : _tNative('grammar_mode_hint'),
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
            EnhancedChatInputWidget(
              textController: _inputController,
              onSendMessage: _sendMessage,
              hintText: widget.placeholder,
              enabled: !_sending,
              isSending: _sending,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMessage(_ChatEntry entry) {
    final isUser = entry.role == 'user';
    final alignment = isUser ? Alignment.centerRight : Alignment.centerLeft;
    final name = isUser ? widget.userName : widget.speaker;
    final cs = Theme.of(context).colorScheme;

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
            onTap: _selectionMode != null ? () => _onMessageTapped(entry) : null,
            child: Container(
              margin: EdgeInsets.only(
                top: 6,
                left: isUser ? 44 : 0,
                right: isUser ? 0 : 44,
                bottom: 4,
              ),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: isUser ? cs.primaryContainer : cs.surfaceContainerHighest,
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(16),
                  topRight: const Radius.circular(16),
                  bottomLeft: Radius.circular(isUser ? 16 : 4),
                  bottomRight: Radius.circular(isUser ? 4 : 16),
                ),
                border: Border.all(
                  color: _selectionMode != null
                      ? cs.primary.withValues(alpha: 0.5)
                      : cs.outlineVariant.withValues(alpha: 0.45),
                  width: _selectionMode != null ? 1.5 : 1.0,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    entry.content,
                    style: TextStyle(
                      color: isUser ? cs.onPrimaryContainer : cs.onSurface,
                      height: 1.35,
                    ),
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
    return TopicAllScreen._speakerPool[hash % TopicAllScreen._speakerPool.length];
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
                        ),
                      ),
                    );
                  },
                ),
                AcademicTabPage(nativeLanguage: widget.nativeLanguage),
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
          ),
        ),
      ),
    );
  }

}

class _ChatEntry {
  _ChatEntry({required this.role, required this.content, this.phonetic});

  final String role;
  final String content;
  final String? phonetic;
}
