part of lingora_frontend;

class ConversationTabPage extends StatelessWidget {
  const ConversationTabPage({super.key, required this.state});

  final _HomeScreenState state;

  @override
  Widget build(BuildContext context) => state._buildPracticePage();
}

extension _ConversationTabMethods on _HomeScreenState {
Widget _buildPracticePage() {
    final greeting = _buildGreeting();
    _currentLessonTitle ??= t('talking_hometowns');
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(greeting, style: const TextStyle(fontSize: 24)),
              const SizedBox(width: 10),
              const Spacer(),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  gradient: const LinearGradient(
                    colors: [Color(0xFFFFA335), Color(0xFFFF6231)],
                  ),
                ),
                child: Text(
                  t('upgrade_pro'),
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 18,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFD4EEF9),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    t('coach_tip'),
                    style: const TextStyle(
                      color: Color(0xFF27333C),
                      fontSize: 18,
                      height: 1.45,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                ClipRRect(
                  borderRadius: BorderRadius.circular(24),
                  child: Container(
                    width: 120,
                    height: 120,
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Color(0xFF55C8F5), Color(0xFF1B85D7)],
                      ),
                    ),
                    alignment: Alignment.center,
                    child: const Icon(
                      Icons.person_rounded,
                      color: Colors.white,
                      size: 64,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Container(
                decoration: BoxDecoration(
                  color: const Color(0xFFE9EAEC),
                  borderRadius: BorderRadius.circular(18),
                ),
                padding:
                    const EdgeInsets.symmetric(horizontal: 18, vertical: 7),
                child: Text(
                  'Technology',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 20),
                ),
              ),
              const Spacer(),
              Text(
                t('progress_1_15'),
                style: TextStyle(
                  color: Color(0xFF5E6470),
                  fontSize: 24,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Center(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(28),
              child: FractionallySizedBox(
                widthFactor: 0.85,
                child: AspectRatio(
                  aspectRatio: 5 / 2,
                  child: Container(
                    color: const Color(0xFFF4F6FB),
                    alignment: Alignment.center,
                    child: Image.asset(
                      'assets/images/technology.png',
                      width: double.infinity,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          _buildConversationList(
            items: _firstItems(_technologyTopics, 3),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => TopicAllScreen(
                    title: 'Technology',
                    items: _technologyTopics,
                    onSelect: (title) =>
                        updateState(() => _currentLessonTitle = title),
                    placeholder: t('chat_placeholder'),
                    userName: _userDisplayName(),
                    nativeLanguage: _meNativeLanguage ?? widget.nativeLanguage,
                    targetLanguage: _meTargetLanguage ?? 'en',
                    token: widget.token,
                  ),
                ),
              ),
              icon: const Text('Show all'),
              label: const Icon(Icons.chevron_right_rounded),
            ),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Container(
                decoration: BoxDecoration(
                  color: const Color(0xFFE9EAEC),
                  borderRadius: BorderRadius.circular(18),
                ),
                padding:
                    const EdgeInsets.symmetric(horizontal: 18, vertical: 7),
                child: const Text(
                  'Entertainment',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 20),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Center(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(28),
              child: FractionallySizedBox(
                widthFactor: 0.85,
                child: AspectRatio(
                  aspectRatio: 5 / 2,
                  child: Container(
                    color: const Color(0xFFF4F6FB),
                    alignment: Alignment.center,
                  child: Container(
                    color: const Color(0xFFF4F6FB),
                    alignment: Alignment.center,
                    child: Image.asset(
                      'assets/images/entertainment.jpg',
                      width: double.infinity,
                      fit: BoxFit.contain,
                    ),
                  ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          _buildConversationList(
            items: _firstItems(_entertainmentTopics, 3),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => TopicAllScreen(
                    title: 'Entertainment',
                    items: _entertainmentTopics,
                    onSelect: (title) =>
                        updateState(() => _currentLessonTitle = title),
                    placeholder: t('chat_placeholder'),
                    userName: _userDisplayName(),
                    nativeLanguage: _meNativeLanguage ?? widget.nativeLanguage,
                    targetLanguage: _meTargetLanguage ?? 'en',
                    token: widget.token,
                  ),
                ),
              ),
              icon: const Text('Show all'),
              label: const Icon(Icons.chevron_right_rounded),
            ),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Container(
                decoration: BoxDecoration(
                  color: const Color(0xFFE9EAEC),
                  borderRadius: BorderRadius.circular(18),
                ),
                padding:
                    const EdgeInsets.symmetric(horizontal: 18, vertical: 7),
                child: const Text(
                  'Health & Fitness',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 20),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Center(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(28),
              child: FractionallySizedBox(
                widthFactor: 0.85,
                child: AspectRatio(
                  aspectRatio: 5 / 2,
                  child: Container(
                    color: const Color(0xFFF4F6FB),
                    alignment: Alignment.center,
                    child: Image.asset(
                      'assets/images/health_fitness.png',
                      width: double.infinity,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          _buildConversationList(
            items: _firstItems(_healthTopics, 3),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => TopicAllScreen(
                    title: 'Health & Fitness',
                    items: _healthTopics,
                    onSelect: (title) =>
                        updateState(() => _currentLessonTitle = title),
                    placeholder: t('chat_placeholder'),
                    userName: _userDisplayName(),
                    nativeLanguage: _meNativeLanguage ?? widget.nativeLanguage,
                    targetLanguage: _meTargetLanguage ?? 'en',
                    token: widget.token,
                  ),
                ),
              ),
              icon: const Text('Show all'),
              label: const Icon(Icons.chevron_right_rounded),
            ),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Container(
                decoration: BoxDecoration(
                  color: const Color(0xFFE9EAEC),
                  borderRadius: BorderRadius.circular(18),
                ),
                padding:
                    const EdgeInsets.symmetric(horizontal: 18, vertical: 7),
                child: const Text(
                  'Money & Finance',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 20),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Center(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(28),
              child: FractionallySizedBox(
                widthFactor: 0.85,
                child: AspectRatio(
                  aspectRatio: 5 / 2,
                  child: Container(
                    color: const Color(0xFFF4F6FB),
                    alignment: Alignment.center,
                    child: Image.asset(
                      'assets/images/money_finance.png',
                      width: double.infinity,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          _buildConversationList(
            items: _firstItems(_financeTopics, 3),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => TopicAllScreen(
                    title: 'Money & Finance',
                    items: _financeTopics,
                    onSelect: (title) =>
                        updateState(() => _currentLessonTitle = title),
                    placeholder: t('chat_placeholder'),
                    userName: _userDisplayName(),
                    nativeLanguage: _meNativeLanguage ?? widget.nativeLanguage,
                    targetLanguage: _meTargetLanguage ?? 'en',
                    token: widget.token,
                  ),
                ),
              ),
              icon: const Text('Show all'),
              label: const Icon(Icons.chevron_right_rounded),
            ),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Container(
                decoration: BoxDecoration(
                  color: const Color(0xFFE9EAEC),
                  borderRadius: BorderRadius.circular(18),
                ),
                padding:
                    const EdgeInsets.symmetric(horizontal: 18, vertical: 7),
                child: const Text(
                  'Relationships',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 20),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Center(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(28),
              child: FractionallySizedBox(
                widthFactor: 0.85,
                child: AspectRatio(
                  aspectRatio: 5 / 2,
                  child: Container(
                    color: const Color(0xFFF4F6FB),
                    alignment: Alignment.center,
                    child: Image.asset(
                      'assets/images/relationships.png',
                      width: double.infinity,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          _buildConversationList(
            items: _firstItems(_relationshipTopics, 3),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => TopicAllScreen(
                    title: 'Relationships',
                    items: _relationshipTopics,
                    onSelect: (title) =>
                        updateState(() => _currentLessonTitle = title),
                    placeholder: t('chat_placeholder'),
                    userName: _userDisplayName(),
                    nativeLanguage: _meNativeLanguage ?? widget.nativeLanguage,
                    targetLanguage: _meTargetLanguage ?? 'en',
                    token: widget.token,
                  ),
                ),
              ),
              icon: const Text('Show all'),
              label: const Icon(Icons.chevron_right_rounded),
            ),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Container(
                decoration: BoxDecoration(
                  color: const Color(0xFFE9EAEC),
                  borderRadius: BorderRadius.circular(18),
                ),
                padding:
                    const EdgeInsets.symmetric(horizontal: 18, vertical: 7),
                child: const Text(
                  'School & Education',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 20),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Center(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(28),
              child: FractionallySizedBox(
                widthFactor: 0.85,
                child: AspectRatio(
                  aspectRatio: 5 / 2,
                  child: Container(
                    color: const Color(0xFFF4F6FB),
                    alignment: Alignment.center,
                    child: Image.asset(
                      'assets/images/education.jpg',
                      width: double.infinity,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          _buildConversationList(
            items: _firstItems(_educationTopics, 3),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => TopicAllScreen(
                    title: 'School & Education',
                    items: _educationTopics,
                    onSelect: (title) =>
                        updateState(() => _currentLessonTitle = title),
                    placeholder: t('chat_placeholder'),
                    userName: _userDisplayName(),
                    nativeLanguage: _meNativeLanguage ?? widget.nativeLanguage,
                    targetLanguage: _meTargetLanguage ?? 'en',
                    token: widget.token,
                  ),
                ),
              ),
              icon: const Text('Show all'),
              label: const Icon(Icons.chevron_right_rounded),
            ),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Container(
                decoration: BoxDecoration(
                  color: const Color(0xFFE9EAEC),
                  borderRadius: BorderRadius.circular(18),
                ),
                padding:
                    const EdgeInsets.symmetric(horizontal: 18, vertical: 7),
                child: const Text(
                  'Travel',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 20),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Center(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(28),
              child: FractionallySizedBox(
                widthFactor: 0.85,
                child: AspectRatio(
                  aspectRatio: 5 / 2,
                  child: Container(
                    color: const Color(0xFFF4F6FB),
                    alignment: Alignment.center,
                    child: Image.asset(
                      'assets/images/travel.jpg',
                      width: double.infinity,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          _buildConversationList(
            items: _firstItems(_travelTopics, 3),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => TopicAllScreen(
                    title: 'Travel',
                    items: _travelTopics,
                    onSelect: (title) =>
                        updateState(() => _currentLessonTitle = title),
                    placeholder: t('chat_placeholder'),
                    userName: _userDisplayName(),
                    nativeLanguage: _meNativeLanguage ?? widget.nativeLanguage,
                    targetLanguage: _meTargetLanguage ?? 'en',
                    token: widget.token,
                  ),
                ),
              ),
              icon: const Text('Show all'),
              label: const Icon(Icons.chevron_right_rounded),
            ),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Container(
                decoration: BoxDecoration(
                  color: const Color(0xFFE9EAEC),
                  borderRadius: BorderRadius.circular(18),
                ),
                padding:
                    const EdgeInsets.symmetric(horizontal: 18, vertical: 7),
                child: const Text(
                  'Daily life',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 20),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Center(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(28),
              child: FractionallySizedBox(
                widthFactor: 0.85,
                child: AspectRatio(
                  aspectRatio: 5 / 2,
                  child: Container(
                    color: const Color(0xFFF4F6FB),
                    alignment: Alignment.center,
                    child: Image.asset(
                      'assets/images/daily_life.jpg',
                      width: double.infinity,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          _buildConversationList(
            items: _firstItems(_dailyLifeTopics, 3),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => TopicAllScreen(
                    title: 'Daily life',
                    items: _dailyLifeTopics,
                    onSelect: (title) =>
                        updateState(() => _currentLessonTitle = title),
                    placeholder: t('chat_placeholder'),
                    userName: _userDisplayName(),
                    nativeLanguage: _meNativeLanguage ?? widget.nativeLanguage,
                    targetLanguage: _meTargetLanguage ?? 'en',
                    token: widget.token,
                  ),
                ),
              ),
              icon: const Text('Show all'),
              label: const Icon(Icons.chevron_right_rounded),
            ),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Container(
                decoration: BoxDecoration(
                  color: const Color(0xFFE9EAEC),
                  borderRadius: BorderRadius.circular(18),
                ),
                padding:
                    const EdgeInsets.symmetric(horizontal: 18, vertical: 7),
                child: const Text(
                  'Work & Office',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 20),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Center(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(28),
              child: FractionallySizedBox(
                widthFactor: 0.85,
                child: AspectRatio(
                  aspectRatio: 5 / 2,
                  child: Container(
                    color: const Color(0xFFF4F6FB),
                    alignment: Alignment.center,
                    child: Image.asset(
                      'assets/images/work_office.png',
                      width: double.infinity,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          _buildConversationList(
            items: _firstItems(_workTopics, 3),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => TopicAllScreen(
                    title: 'Work & Office',
                    items: _workTopics,
                    onSelect: (title) =>
                        updateState(() => _currentLessonTitle = title),
                    placeholder: t('chat_placeholder'),
                    userName: _userDisplayName(),
                    nativeLanguage: _meNativeLanguage ?? widget.nativeLanguage,
                    targetLanguage: _meTargetLanguage ?? 'en',
                    token: widget.token,
                  ),
                ),
              ),
              icon: const Text('Show all'),
              label: const Icon(Icons.chevron_right_rounded),
            ),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Container(
                decoration: BoxDecoration(
                  color: const Color(0xFFE9EAEC),
                  borderRadius: BorderRadius.circular(18),
                ),
                padding:
                    const EdgeInsets.symmetric(horizontal: 18, vertical: 7),
                child: const Text(
                  'Food & Dining',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 20),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Center(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(28),
              child: FractionallySizedBox(
                widthFactor: 0.85,
                child: AspectRatio(
                  aspectRatio: 5 / 2,
                  child: Container(
                    color: const Color(0xFFF4F6FB),
                    alignment: Alignment.center,
                    child: Image.asset(
                      'assets/images/food_dining.png',
                      width: double.infinity,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          _buildConversationList(
            items: _firstItems(_foodTopics, 3),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => TopicAllScreen(
                    title: 'Food & Dining',
                    items: _foodTopics,
                    onSelect: (title) =>
                        updateState(() => _currentLessonTitle = title),
                    placeholder: t('chat_placeholder'),
                    userName: _userDisplayName(),
                    nativeLanguage: _meNativeLanguage ?? widget.nativeLanguage,
                    targetLanguage: _meTargetLanguage ?? 'en',
                    token: widget.token,
                  ),
                ),
              ),
              icon: const Text('Show all'),
              label: const Icon(Icons.chevron_right_rounded),
            ),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Container(
                decoration: BoxDecoration(
                  color: const Color(0xFFE9EAEC),
                  borderRadius: BorderRadius.circular(18),
                ),
                padding:
                    const EdgeInsets.symmetric(horizontal: 18, vertical: 7),
                child: const Text(
                  'Shopping',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 20),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Center(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(28),
              child: FractionallySizedBox(
                widthFactor: 0.85,
                child: AspectRatio(
                  aspectRatio: 5 / 2,
                  child: Container(
                    color: const Color(0xFFF4F6FB),
                    alignment: Alignment.center,
                    child: Image.asset(
                      'assets/images/shopping.png',
                      width: double.infinity,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          _buildConversationList(
            items: _firstItems(_shoppingTopics, 3),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => TopicAllScreen(
                    title: 'Shopping',
                    items: _shoppingTopics,
                    onSelect: (title) =>
                        updateState(() => _currentLessonTitle = title),
                    placeholder: t('chat_placeholder'),
                    userName: _userDisplayName(),
                    nativeLanguage: _meNativeLanguage ?? widget.nativeLanguage,
                    targetLanguage: _meTargetLanguage ?? 'en',
                    token: widget.token,
                  ),
                ),
              ),
              icon: const Text('Show all'),
              label: const Icon(Icons.chevron_right_rounded),
            ),
          ),
          const SizedBox(height: 80),
        ],
      ),
    );
  }

  String _buildGreeting() {
    final displayName = (_meUsername ?? '').trim();
    return displayName.isEmpty ? t('hello') : '${t('hello')} $displayName';
  }

  String _userDisplayName() {
    final displayName = (_meUsername ?? '').trim();
    return displayName.isEmpty ? 'You' : displayName;
  }

  List<String> _firstItems(List<String> items, int count) {
    if (items.length <= count) {
      return items;
    }
    return items.sublist(0, count);
  }

  Widget _buildConversationList({required List<String> items}) {
    return Column(
      children: items.map((item) {
        return Column(
          children: [
            InkWell(
              onTap: () => _openConversationDetail(item),
              child: Row(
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
                  const Icon(Icons.chevron_right_rounded,
                      color: Color(0xFF8A93A3)),
                ],
              ),
            ),
            const SizedBox(height: 18),
            const Divider(height: 1, color: Color(0xFFE4E7ED)),
            const SizedBox(height: 18),
          ],
        );
      }).toList(),
    );
  }

  void _openConversationDetail(String title) {
    final speaker = _speakerForTitle(title);
    updateState(() => _currentLessonTitle = title);
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ConversationDetailScreen(
          title: title,
          speaker: speaker,
          placeholder: t('chat_placeholder'),
          userName: _userDisplayName(),
          nativeLanguage: _meNativeLanguage ?? widget.nativeLanguage,
          targetLanguage: _meTargetLanguage ?? 'en',
                    token: widget.token,
        ),
      ),
    );
  }

  String _speakerForTitle(String title) {
    final hash = title.runes.fold<int>(0, (sum, c) => sum + c);
    return _speakerPool[hash % _speakerPool.length];
  }
}



