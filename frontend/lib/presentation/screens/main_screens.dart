part of lingora_frontend;

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    this.token,
    required this.onLogout,
    required this.nativeLanguage,
  });

  final String? token;
  final VoidCallback onLogout;
  final String nativeLanguage;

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
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded,
              color: Color(0xFF1E2A3A)),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.w700,
            color: Color(0xFF1E2A3A),
          ),
        ),
      ),
      body: ListView.separated(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        itemCount: items.length,
        separatorBuilder: (_, __) =>
            const Divider(height: 28, color: Color(0xFFE4E7ED)),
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
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF323A46),
                    ),
                  ),
                ),
                const Icon(Icons.star_border_rounded, color: Color(0xFF9AA3B2)),
                const SizedBox(width: 6),
                const Icon(Icons.chevron_right_rounded,
                    color: Color(0xFF8A93A3)),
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
      final translatedPromptPhonetic =
          _stripHtml(data['translated_prompt_phonetic']?.toString().trim() ?? '');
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
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_ios_new_rounded,
                        color: Color(0xFF1E2A3A)),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  Expanded(
                    child: Text(
                      widget.title,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1E2A3A),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  const Icon(Icons.autorenew_rounded,
                      color: Color(0xFF8A93A3)),
                  const SizedBox(width: 14),
                  const Icon(Icons.check_rounded, color: Color(0xFF8A93A3)),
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
                      style: const TextStyle(
                        color: Color(0xFF1E2A3A),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1F3F6),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _introTitle(),
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF1E2A3A),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            _introBody(),
                            style: const TextStyle(color: Color(0xFF6C7480)),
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
                        background: const Color(0xFFE4E7EE),
                        iconColor: const Color(0xFF5E6A7C),
                      ),
                      SizedBox(width: gap),
                      _actionCircle(
                        icon: Icons.lightbulb_outline_rounded,
                        filled: false,
                        size: buttonSize,
                        iconSize: iconSize,
                        background: const Color(0xFFE4E7EE),
                        iconColor: const Color(0xFF5E6A7C),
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
    final bubbleColor = const Color(0xFFF1F3F6);
    final textColor = const Color(0xFF1E2A3A);
    final isMobilePlatform =
        defaultTargetPlatform == TargetPlatform.android ||
            defaultTargetPlatform == TargetPlatform.iOS;
    final isMobileUi = !kIsWeb && isMobilePlatform;
    final alignment =
        isMobileUi ? Alignment.center : (isUser ? Alignment.centerRight : Alignment.centerLeft);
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
              color: bubbleColor,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.content,
                  style: TextStyle(color: textColor),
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
    final color =
        background ?? (filled ? const Color(0xFF2F66EE) : const Color(0xFFE6EAF0));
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
  int _selectedNav = 0;
  bool _flexibleModeLearn = true;
  bool _flexibleModeWriting = true;
  int _profileTabIndex = 1;
  String? _currentLessonTitle;
  final List<String> _technologyTopics = const [
    'Using a Smartphone',
    'Social Media',
    'Online Safety',
    'Passwords & Security',
    'Email Communication',
    'Apps and Downloads',
    'Troubleshooting',
    'Computer Basics',
    'AI and Chatbots',
    'Online Learning Tools',
    'Gaming',
    'Tech Support',
    'Internet Problems',
    'Cloud Storage',
    'Digital Payments',
  ];
  final List<String> _entertainmentTopics = const [
    'Watching Movies',
    'TV Shows',
    'Listening to Music',
    'Playing Games',
    'Going to Concerts',
    'Talking About Hobbies',
    'Reading Books',
    'Watching YouTube',
    'Social Events',
    'Festivals',
    'Outdoor Activities',
    'Photography',
    'Art and Culture',
    'Sports Events',
    'Nightlife',
  ];
  final List<String> _healthTopics = const [
    'Visiting a Doctor',
    'Describing Symptoms',
    'Buying Medicine',
    'Exercise Routine',
    'Going to the Gym',
    'Healthy Lifestyle',
    'Mental Health',
    'Sleeping Well',
    'Diet Plans',
    'Injuries',
    'Emergency Situations',
    'Yoga & Relaxation',
    'Stress Relief',
    'Health Checkups',
    'Talking About Illness',
  ];
  final List<String> _financeTopics = const [
    'Credit Cards',
    'Banking',
    'Saving Money',
    'Budgeting',
    'Paying Bills',
    'Online Payments',
    'Investing Basics',
    'Currency Exchange',
    'Shopping Budget',
    'Financial Planning',
    'E-wallets',
    'ATM Use',
    'Fraud Awareness',
  ];
  final List<String> _relationshipTopics = const [
    'Making Friends',
    'Introducing Yourself',
    'Family Members',
    'Dating',
    'Talking About Feelings',
    'Giving Advice',
    'Apologizing',
    'Invitations',
    'Celebrations',
    'Conflicts',
    'Compliments',
    'Social Etiquette',
    'Networking',
    'Keeping in Touch',
    'Saying Goodbye',
  ];
  final List<String> _educationTopics = const [
    'Classroom',
    'Asking Questions',
    'Doing Homework',
    'Taking Exams',
    'Group Projects',
    'Talking to Teachers',
    'School Subjects',
    'Giving Presentations',
    'Online Learning',
    'Study Plans',
    'Library Use',
    'School Rules',
    'Note Taking',
    'Academic Writing',
    'Graduation',
  ];
  final List<String> _travelTopics = const [
    'At the Airport',
    'Booking a Flight',
    'Checking into a Hotel',
    'Asking for Directions',
    'Using Public Transport',
    'Lost Passport',
    'At Immigration',
    'Renting a Car',
    'Packing Luggage',
    'Travel Problems',
    'Visiting Tourist Spots',
    'Buying Tickets',
    'Taking a Taxi',
    'Travel Planning',
    'Travel Insurance',
  ];
  final List<String> _dailyLifeTopics = const [
    'Morning Routine',
    'Going to Work/School',
    'Doing Housework',
    'Making Phone Calls',
    'Sending Messages',
    'Time Management',
    'Shopping for Essentials',
    'Watching TV',
    'Using Social Media',
    'Weekend Activities',
    'Running Errands',
    'Sleeping Habits',
    'Personal Hygiene',
    'Talking About Weather',
    'Daily Schedule',
  ];
  final List<String> _workTopics = const [
    'Job Interviews',
    'Writing Emails',
    'Office Conversations',
    'Meetings',
    'Making Presentations',
    'Asking for Help',
    'Deadlines',
    'Teamwork',
    'Office Equipment',
    'Remote Work',
    'Talking with Boss',
    'Business Trips',
    'Problem Solving',
    'Work Stress',
    'Career Planning',
  ];
  final List<String> _foodTopics = const [
    'Ordering at a Restaurant',
    'Fast Food Ordering',
    'Making Reservations',
    'Talking About Food Preferences',
    'At a Café',
    'Street Food',
    'Cooking at Home',
    'Reading a Menu',
    'Paying the Bill',
    'Complaining About Food',
    'Healthy Eating',
    'Ordering Delivery',
    'Buffet Dining',
    'Special Diets',
    'Dining Etiquette',
  ];
  final List<String> _shoppingTopics = const [
    'At the Supermarket',
    'Buying Clothes',
    'Asking for Discounts',
    'Online Shopping',
    'Returning Items',
    'Paying at the Counter',
    'Shopping for Groceries',
    'At a Convenience Store',
    'Comparing Prices',
    'Buying Electronics',
    'Shopping for Gifts',
    'Asking for Sizes',
    'At a Bookstore',
    'Shopping at a Night Market',
    'Customer Service Help',
  ];
  final List<String> _speakerPool = const [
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
  bool _reviewBeforeSend = false;
  bool _hideFeedback = false;
  bool _tutorial = false;
  bool _showResetPassword = false;
  bool _changingPassword = false;
  bool _deletingAccount = false;
  String? _changePasswordError;
  String? _changePasswordSuccess;
  bool _meLoading = false;
  String? _meUsername;
  String? _meEmail;
  String? _meNativeLanguage;
  String? _meTargetLanguage;
  String? _meError;

  String t(String key) => AppStrings.of(widget.nativeLanguage, key);

  String? _languageLabel(String? code) {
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

  final _oldPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadMe();
  }

  @override
  void dispose() {
    _oldPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _loadMe() async {
    final token = widget.token;
    if (token == null || token.isEmpty) {
      return;
    }
    setState(() {
      _meLoading = true;
      _meError = null;
    });

    try {
      final data = await _repository.getMyProfile(token);
      setState(() {
        _meUsername = data['username']?.toString();
        _meEmail = data['email']?.toString();
        _meNativeLanguage = data['native_language']?.toString();
        _meTargetLanguage = data['target_language']?.toString();
      });
    } on ApiException catch (exc) {
      setState(() => _meError = exc.message);
    } catch (exc) {
      setState(() => _meError = exc.toString());
    } finally {
      if (mounted) {
        setState(() => _meLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: _selectedNav == 1
            ? AcademicTabPage(state: this)
            : _selectedNav == 2
            ? LearnTabPage(state: this)
            : _selectedNav == 3
                ? WritingTabPage(state: this)
                : _selectedNav == 4
                    ? RevisedTabPage(state: this)
                    : _selectedNav == 5
                        ? GeneralTabPage(state: this)
                        : ConversationTabPage(state: this),
      ),
      bottomNavigationBar: HomeBottomNavigation(
        currentIndex: _selectedNav,
        onTap: (i) => setState(() => _selectedNav = i),
        translate: t,
        currentLessonTitle: _currentLessonTitle,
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






