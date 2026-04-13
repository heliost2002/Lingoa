import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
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

  String _introTitle() {
    switch (widget.targetLanguage) {
      case 'ja':
        return '近所でのあいさつ';
      case 'ko':
        return '이웃에서 인사하기';
      case 'zh-Hant':
        return '在鄰里打招呼';
      case 'fr':
        return 'Se saluer dans le quartier';
      case 'de':
        return 'Willkommen in der Nachbarschaft';
      case 'es':
        return 'Bienvenido al vecindario';
      case 'en':
      default:
        return 'Welcome to the neighborhood';
    }
  }

  String _introBody() {
    switch (widget.targetLanguage) {
      case 'ja':
        return '日本語で自分の名前をどう伝えるか、そして相手の名前をどう聞くかを練習しましょう。';
      case 'ko':
        return '한국어로 자기 이름을 어떻게 말하고, 상대 이름을 어떻게 물어보는지 연습해 보세요.';
      case 'zh-Hant':
        return '練習如何用目標語言介紹自己的名字，以及如何詢問對方的名字。';
      case 'fr':
        return 'Entrainez-vous a dire votre nom et a demander le nom de quelqu’un dans votre langue cible.';
      case 'de':
        return 'Wie sage ich meinen Namen auf Deutsch? Und wie frage ich nach dem Namen von jemandem?';
      case 'es':
        return 'Practica como decir tu nombre y como preguntar el nombre de otra persona en tu idioma objetivo.';
      case 'en':
      default:
        return 'Practice saying your name and asking someone else’s name in your target language.';
    }
  }

  @override
  void dispose() {
    _inputController.dispose();
    _scrollController.dispose();
    super.dispose();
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
          .where((m) => m.role != 'user' || m.content != text)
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
            content: reply,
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
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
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
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: cs.onSurface,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Icon(Icons.autorenew_rounded, color: cs.onSurfaceVariant),
                  const SizedBox(width: 14),
                  Icon(Icons.check_rounded, color: cs.onSurfaceVariant),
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
                            _introTitle(),
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: cs.onSurface,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            _introBody(),
                            style: TextStyle(color: cs.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    const SizedBox(height: 4),
                    const SizedBox(height: 16),
                    ..._messages.map(_buildMessage),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(26, 10, 26, 24),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final width = constraints.maxWidth;
                  final buttonSize = width < 360 ? 46.0 : 52.0;
                  final iconSize = width < 360 ? 22.0 : 26.0;
                  final gap = width < 360 ? 12.0 : 16.0;
                  return Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _chatInputPill(widget.placeholder, buttonSize, width),
                      SizedBox(width: gap),
                      _actionCircle(
                        icon: Icons.mic_rounded,
                        filled: false,
                        size: buttonSize,
                        iconSize: iconSize,
                        background: cs.surfaceContainerHighest,
                        iconColor: cs.onSurfaceVariant,
                      ),
                      SizedBox(width: gap),
                      _actionCircle(
                        icon: Icons.lightbulb_outline_rounded,
                        filled: false,
                        size: buttonSize,
                        iconSize: iconSize,
                        background: cs.surfaceContainerHighest,
                        iconColor: cs.onSurfaceVariant,
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMessage(_ChatEntry entry) {
    final isUser = entry.role == 'user';
    final isMobilePlatform = defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS;
    final isMobileUi = !kIsWeb && isMobilePlatform;
    final alignment = isMobileUi
        ? Alignment.center
        : (isUser ? Alignment.centerRight : Alignment.centerLeft);
    final name = isUser ? widget.userName : widget.speaker;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Align(
          alignment: alignment,
          child: Padding(
            padding: EdgeInsets.only(
              top: 8,
              left: isMobileUi ? 0 : (isUser ? 40 : 0),
              right: isMobileUi ? 0 : (isUser ? 0 : 40),
            ),
            child: Text(
              name,
              style: const TextStyle(
                color: Color(0xFF1E2A3A),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
        Align(
          alignment: alignment,
          child: Container(
            margin: EdgeInsets.only(
              top: 8,
              left: isMobileUi ? 0 : (isUser ? 40 : 0),
              right: isMobileUi ? 0 : (isUser ? 0 : 40),
              bottom: 4,
            ),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: isUser ? const Color(0xFFE4E7EE) : const Color(0xFFF1F3F6),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.content,
                  style: TextStyle(
                      color: isUser
                          ? const Color(0xFF1E2A3A)
                          : const Color(0xFF6C7480)),
                ),
                if (entry.phonetic != null && entry.phonetic!.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    entry.phonetic!,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF6B7280),
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _chatInputPill(
      String placeholder, double buttonSize, double maxWidth) {
    final pillWidth = (maxWidth * 0.6).clamp(220.0, 320.0);
    return Container(
      width: pillWidth,
      height: buttonSize,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: const Color(0xFFE4E7EE),
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(
            color: Color(0x22000000),
            blurRadius: 10,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _inputController,
              decoration: InputDecoration(
                hintText: placeholder,
                hintStyle: const TextStyle(
                  color: Color(0xFF5E6A7C),
                  fontSize: 13,
                ),
                border: InputBorder.none,
                isDense: true,
              ),
              style: const TextStyle(color: Color(0xFF1E2A3A)),
              minLines: 1,
              maxLines: 1,
              onSubmitted: (_) => _sendMessage(),
            ),
          ),
          InkWell(
            onTap: _sendMessage,
            child: Container(
              width: buttonSize - 12,
              height: buttonSize - 18,
              decoration: BoxDecoration(
                color: const Color(0xFF2C323B),
                borderRadius: BorderRadius.circular(20),
              ),
              alignment: Alignment.center,
              child: const Icon(
                Icons.arrow_forward_rounded,
                color: Colors.white,
                size: 18,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _actionCircle({
    required IconData icon,
    required bool filled,
    double size = 56,
    double iconSize = 28,
    Color? background,
    Color? iconColor,
  }) {
    final color = background ??
        (filled ? const Color(0xFF2F66EE) : const Color(0xFFE6EAF0));
    final resolvedIconColor =
        iconColor ?? (filled ? Colors.white : const Color(0xFF2F66EE));
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        boxShadow: filled
            ? const [
                BoxShadow(
                  color: Color(0x332F66EE),
                  blurRadius: 12,
                  offset: Offset(0, 6),
                ),
              ]
            : null,
      ),
      child: Icon(icon, color: resolvedIconColor, size: iconSize),
    );
  }
}

class _HomeScreenState extends State<HomeScreen> {
  final LingoraRepository _repository = LingoraRepository();
  late final MeController _meController;
  int _selectedNav = 0;
  String? _currentLessonTitle;

  String t(String key) => AppStrings.of(widget.nativeLanguage, key);

  final _oldPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _meController = MeController(repository: _repository);
    _meController.ensureLoaded(widget.token);
  }

  @override
  void dispose() {
    _meController.dispose();
    _oldPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    _meController.ensureLoaded(widget.token);

    return ChangeNotifierProvider<MeController>.value(
      value: _meController,
      child: Scaffold(
        body: SafeArea(
          child: _selectedNav == 1
              ? AcademicTabPage(nativeLanguage: widget.nativeLanguage)
              : _selectedNav == 2
                  ? LearnTabPage(nativeLanguage: widget.nativeLanguage)
                  : _selectedNav == 3
                      ? RevisedTabPage(nativeLanguage: widget.nativeLanguage)
                      : _selectedNav == 4
                          ? GeneralTabPage(
                              token: widget.token,
                              nativeLanguage: widget.nativeLanguage,
                              onLogout: widget.onLogout,
                              onOpenLearnTab: () =>
                                  setState(() => _selectedNav = 2),
                              onNativeLanguageChanged:
                                  widget.onNativeLanguageChanged,
                              themeMode: widget.themeMode,
                              onThemeModeChanged: widget.onThemeModeChanged,
                            )
                          : ConversationTabPage(
                              nativeLanguage: widget.nativeLanguage,
                              targetLanguage:
                                  _meController.targetLanguage ?? 'en',
                              onLessonSelected: (title) {
                                setState(() => _currentLessonTitle = title);
                              },
                            ),
        ),
        bottomNavigationBar: HomeBottomNavigation(
          currentIndex: _selectedNav,
          onTap: (i) => setState(() => _selectedNav = i),
          translate: t,
          currentLessonTitle: _currentLessonTitle,
        ),
      ),
    );
  }

  void updateState(VoidCallback updater) {
    setState(updater);
  }
}

class _ChatEntry {
  _ChatEntry({required this.role, required this.content, this.phonetic});

  final String role;
  final String content;
  final String? phonetic;
}
