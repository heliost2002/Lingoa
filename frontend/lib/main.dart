import 'package:flutter/material.dart';

void main() {
  runApp(const LingoraApp());
}

class LingoraApp extends StatelessWidget {
  const LingoraApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Lingora',
      theme: ThemeData(scaffoldBackgroundColor: const Color(0xFFF6F6F7)),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedNav = 0;
  bool _flexibleModeLearn = true;
  bool _flexibleModeWriting = true;
  int _profileTabIndex = 0;
  bool _reviewBeforeSend = false;
  bool _hideFeedback = false;
  bool _tutorial = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: _selectedNav == 2
            ? _buildLearnPage()
            : _selectedNav == 3
                ? _buildWritingPage()
                : _selectedNav == 4
                    ? _buildRevisedPage()
                    : _selectedNav == 5
                        ? _buildProfilePage()
                        : _buildPracticePage(),
      ),
      bottomNavigationBar: _buildBottomZone(),
    );
  }

  Widget _buildPracticePage() {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text('Hi', style: TextStyle(fontSize: 24)),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'Hallo Halland',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1650A8),
                  ),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  gradient: const LinearGradient(
                    colors: [Color(0xFFFFA335), Color(0xFFFF6231)],
                  ),
                ),
                child: const Text(
                  'Upgrade to PRO',
                  style: TextStyle(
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
                const Expanded(
                  child: Text(
                    'Start a conversation and save some words. Once you have saved at least 4 words, you can start learning them!',
                    style: TextStyle(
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
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: const Color(0xFFDCE0E7)),
            ),
            child: Row(
              children: [
                Container(
                  width: 58,
                  height: 58,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    gradient: const LinearGradient(
                      colors: [Color(0xFF77A5FF), Color(0xFF2D6BFF)],
                    ),
                  ),
                  alignment: Alignment.center,
                  child: const Text(
                    'v',
                    style: TextStyle(
                      fontStyle: FontStyle.italic,
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 30,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Vocadaily',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF222930),
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Build a habit of learning new words\nevery day.',
                        style: TextStyle(
                          color: Color(0xFF7D8593),
                          fontSize: 18,
                          height: 1.3,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                  decoration: BoxDecoration(
                    color: const Color(0xFF2F66EE),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Text(
                    'Get free',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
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
                  'Introduction',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 20),
                ),
              ),
              const Spacer(),
              const Text(
                '1/15',
                style: TextStyle(
                  color: Color(0xFF5E6470),
                  fontSize: 24,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(28),
            child: Container(
              width: double.infinity,
              height: 190,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFFEFD6A3), Color(0xFFD9A55E)],
                ),
              ),
              alignment: Alignment.center,
              child: const Icon(
                Icons.groups_rounded,
                color: Colors.white,
                size: 80,
              ),
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'Meeting New People',
            style: TextStyle(
              color: Color(0xFF2E56A5),
              fontSize: 21,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            "Discuss how to introduce yourself and ask for someone's name in a conversational setting.",
            style: TextStyle(color: Color(0xFF525A66), height: 1.35, fontSize: 18),
          ),
          const SizedBox(height: 100),
        ],
      ),
    );
  }

  Widget _buildLearnPage() {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 180),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 12),
          const Center(
            child: Text(
              'Lesson list',
              style: TextStyle(
                color: Color(0xFF133F8A),
                fontSize: 50 / 2,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: const Color(0xFFF1F1F2),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: const Color(0xFFE5E5E8)),
            ),
            child: Column(
              children: [
                const Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: EdgeInsets.only(top: 18),
                      child: Icon(
                        Icons.menu_book_rounded,
                        color: Color(0xFFE32E34),
                        size: 92,
                      ),
                    ),
                    SizedBox(width: 16),
                    Expanded(
                      child: Text(
                        'The lessons are designed to help you master the language, communication skills, and also gain a deeper understanding of the culture and grammar of Deutsch.',
                        style: TextStyle(
                          color: Color(0xFF454951),
                          fontSize: 24,
                          height: 1.34,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    const Text(
                      'Flexible mode',
                      style: TextStyle(
                        color: Color(0xFF0E3F8D),
                        fontSize: 24 / 1.3,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Switch(
                      value: _flexibleModeLearn,
                      activeTrackColor: const Color(0xFF17479B),
                      activeThumbColor: Colors.white,
                      onChanged: (value) =>
                          setState(() => _flexibleModeLearn = value),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Container(
            decoration: BoxDecoration(
              color: const Color(0xFFF2F2F3),
              borderRadius: BorderRadius.circular(26),
              border: Border.all(color: const Color(0xFFE3E4E7)),
            ),
            child: Row(
              children: [
                _levelTab('A1', 'Novice', true),
                _levelTab('A2', 'Elementary', false),
                _levelTab('B1', 'Intermediate', false),
                _levelTab('B2', 'Upper-Intermediate', false),
                _levelTab('C1', 'Advanced', false),
              ],
            ),
          ),
          const SizedBox(height: 20),
          _lessonItem(
            number: '1',
            title: 'Greetings and Introductions',
            desc:
                'Welcome to our German lesson on Greetings and Introductions! Mastering these basic expressions will help you start conversations naturally.',
            active: true,
          ),
          const Divider(height: 28, color: Color(0xFFE3E5E8)),
          _lessonItem(
            number: '2',
            title: 'Personal Pronouns',
            desc:
                'In this German lesson, English speakers will learn about personal pronouns such as ich, du, er and how they are used in everyday speech.',
            active: true,
          ),
          const Divider(height: 28, color: Color(0xFFE3E5E8)),
          _lessonItem(
            number: '3',
            title: 'Present Tense Verbs',
            desc:
                'Master the art of expressing actions and states in the present moment with our German present tense verbs lesson.',
            active: false,
          ),
        ],
      ),
    );
  }

  Widget _buildWritingPage() {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 180),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 12),
          const Center(
            child: Text(
              'Lesson list',
              style: TextStyle(
                color: Color(0xFF133F8A),
                fontSize: 50 / 2,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: const Color(0xFFF1F1F2),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: const Color(0xFFE5E5E8)),
            ),
            child: Column(
              children: [
                const Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: EdgeInsets.only(top: 18),
                      child: Icon(
                        Icons.menu_book_rounded,
                        color: Color(0xFFE32E34),
                        size: 92,
                      ),
                    ),
                    SizedBox(width: 16),
                    Expanded(
                      child: Text(
                        'The lessons are designed to help you master the language, communication skills, and also gain a deeper understanding of the culture and grammar of Deutsch.',
                        style: TextStyle(
                          color: Color(0xFF454951),
                          fontSize: 24,
                          height: 1.34,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    const Text(
                      'Flexible mode',
                      style: TextStyle(
                        color: Color(0xFF0E3F8D),
                        fontSize: 24 / 1.3,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Switch(
                      value: _flexibleModeWriting,
                      activeTrackColor: const Color(0xFF17479B),
                      activeThumbColor: Colors.white,
                      onChanged: (value) =>
                          setState(() => _flexibleModeWriting = value),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Container(
            decoration: BoxDecoration(
              color: const Color(0xFFF2F2F3),
              borderRadius: BorderRadius.circular(26),
              border: Border.all(color: const Color(0xFFE3E4E7)),
            ),
            child: Row(
              children: [
                _levelTab('A1', 'Novice', true),
                _levelTab('A2', 'Elementary', false),
                _levelTab('B1', 'Intermediate', false),
                _levelTab('B2', 'Upper-Intermediate', false),
                _levelTab('C1', 'Advanced', false),
              ],
            ),
          ),
          const SizedBox(height: 20),
          _lessonItem(
            number: '1',
            title: 'Greetings and Introductions',
            desc:
                'Welcome to our German lesson on Greetings and Introductions! Mastering these basic expressions will help you start conversations naturally.',
            active: true,
          ),
          const Divider(height: 28, color: Color(0xFFE3E5E8)),
          _lessonItem(
            number: '2',
            title: 'Personal Pronouns',
            desc:
                'In this German lesson, English speakers will learn about personal pronouns such as ich, du, er and how they are used in everyday speech.',
            active: true,
          ),
          const Divider(height: 28, color: Color(0xFFE3E5E8)),
          _lessonItem(
            number: '3',
            title: 'Present Tense Verbs',
            desc:
                'Master the art of expressing actions and states in the present moment with our German present tense verbs lesson.',
            active: false,
          ),
        ],
      ),
    );
  }

  Widget _buildRevisedPage() {
    return Container(
      color: Colors.white,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 140),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),
            Row(
              children: [
                _revisedCard(
                  title: 'Quick Answer',
                  subtitle: 'Multiple choice',
                  icon: Icons.help_outline_rounded,
                  color: const Color(0xFF2F66EE),
                ),
                const SizedBox(width: 14),
                _revisedCard(
                  title: 'Flashcards',
                  subtitle: 'Spelling practice',
                  icon: Icons.keyboard_rounded,
                  color: const Color(0xFFED8B2A),
                ),
              ],
            ),
            const SizedBox(height: 18),
            const Text(
              'Vocabulary list',
              style: TextStyle(
                color: Color(0xFF6B7280),
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 10),
            _revisedListRow(
              title: 'router',
              subtitle: 'router',
            ),
            const Divider(height: 26, color: Color(0xFFE6E8EF)),
            _revisedListRow(
              title: '1 word',
              subtitle: '',
              trailing: const Icon(Icons.chevron_right_rounded,
                  color: Color(0xFF9AA3B2)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _revisedCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
  }) {
    return Expanded(
      child: Container(
        height: 120,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: color.withValues(alpha: 0.2)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 10),
            Text(
              title,
              style: const TextStyle(
                color: Color(0xFF1E2A3A),
                fontWeight: FontWeight.w700,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: const TextStyle(color: Color(0xFF6B7280), fontSize: 12),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _revisedListRow({
    required String title,
    required String subtitle,
    Widget? trailing,
  }) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: Color(0xFF2F66EE),
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (subtitle.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    subtitle,
                    style: const TextStyle(color: Color(0xFF8C95A5)),
                  ),
                ),
            ],
          ),
        ),
        if (trailing != null) trailing,
      ],
    );
  }

  Widget _buildProfilePage() {
    return Container(
      color: Colors.white,
      child: Transform.scale(
        scale: 0.95,
        alignment: Alignment.topCenter,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 140),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 6),
              Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1F2F6),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    alignment: Alignment.center,
                    child: const Icon(
                      Icons.arrow_back_ios_new_rounded,
                      size: 18,
                      color: Color(0xFF1E2A3A),
                    ),
                  ),
                  const Expanded(
                    child: Text(
                      'Settings',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1E2A3A),
                      ),
                    ),
                  ),
                  const SizedBox(width: 36),
                ],
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  _profileTab('Account', 0),
                  _profileTab('General', 1),
                ],
              ),
              const SizedBox(height: 18),
              _profileTabIndex == 0 ? _buildAccountTab() : _buildGeneralTab(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _profileTab(String label, int index) {
    final selected = _profileTabIndex == index;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _profileTabIndex = index),
        child: Column(
          children: [
            Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: selected ? const Color(0xFF2B66D9) : const Color(0xFF8C95A5),
              ),
            ),
            const SizedBox(height: 8),
            Container(
              height: 3,
              width: 44,
              decoration: BoxDecoration(
                color: selected ? const Color(0xFF2B66D9) : Colors.transparent,
                borderRadius: BorderRadius.circular(6),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAccountTab() {
    return Column(
      children: [
        _profileSectionCard(
          title: 'Personal Info',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Username',
                style: TextStyle(color: Color(0xFF5A6575)),
              ),
              const SizedBox(height: 8),
              _profileTextField('chen199940'),
              const SizedBox(height: 14),
              const Text(
                'Email (cannot change)',
                style: TextStyle(color: Color(0xFF5A6575)),
              ),
              const SizedBox(height: 8),
              _profileTextField('chen199940@gmail.com'),
            ],
          ),
        ),
        const SizedBox(height: 16),
        _profileSectionCard(
          title: 'Security',
          child: Column(
            children: [
              _profileRowItem(
                icon: Icons.logout_rounded,
                color: const Color(0xFF2C7CFF),
                title: 'Log out',
                subtitle: 'Sign out of this account',
              ),
              const Divider(height: 24, color: Color(0xFFE6E8EF)),
              _profileRowItem(
                icon: Icons.lock_reset_rounded,
                color: const Color(0xFF2C7CFF),
                title: 'Reset password',
                subtitle: 'Update your account password',
              ),
              const Divider(height: 24, color: Color(0xFFE6E8EF)),
              _profileRowItem(
                icon: Icons.delete_forever_rounded,
                color: const Color(0xFFE04A4A),
                title: 'Delete account',
                subtitle: 'Permanently remove your account',
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildGeneralTab() {
    return Column(
      children: [
        _settingsRow(
          label: 'You are studying',
          value: 'Deutsch',
          trailing: const Icon(Icons.chevron_right_rounded,
              color: Color(0xFF9AA3B2)),
        ),
        _settingsRow(
          label: 'Main language',
          value: 'English',
          trailing: const Icon(Icons.chevron_right_rounded,
              color: Color(0xFF9AA3B2)),
        ),
        _settingsRow(
          label: 'Language Level',
          value: 'A1',
          trailing: const Icon(Icons.chevron_right_rounded,
              color: Color(0xFF9AA3B2)),
        ),
        _settingsRow(
          label: 'Voice speed',
          customTrailing: _voiceSpeedControl(),
        ),
        _settingsToggleRow(
          label: 'Review message before sending',
          value: _reviewBeforeSend,
          onChanged: (v) => setState(() => _reviewBeforeSend = v),
        ),
        _settingsToggleRow(
          label: 'Hide feedback',
          value: _hideFeedback,
          onChanged: (v) => setState(() => _hideFeedback = v),
        ),
        _settingsToggleRow(
          label: 'Tutorial',
          value: _tutorial,
          onChanged: (v) => setState(() => _tutorial = v),
        ),
        const SizedBox(height: 14),
        _settingsRow(
          label: 'Support',
          trailing: const Icon(Icons.open_in_new_rounded,
              color: Color(0xFF9AA3B2)),
        ),
      ],
    );
  }

  Widget _settingsRow({
    required String label,
    String? value,
    Widget? trailing,
    Widget? customTrailing,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(color: Color(0xFFE9ECF2)),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                color: Color(0xFF2B323A),
                fontSize: 15,
              ),
            ),
          ),
          if (value != null)
            Text(
              value,
              style: const TextStyle(color: Color(0xFF8C95A5)),
            ),
          if (customTrailing != null) customTrailing,
          if (customTrailing == null && trailing != null) trailing,
        ],
      ),
    );
  }

  Widget _settingsToggleRow({
    required String label,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(color: Color(0xFFE9ECF2)),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                color: Color(0xFF2B323A),
                fontSize: 15,
              ),
            ),
          ),
          Switch(
            value: value,
            activeTrackColor: const Color(0xFF1F4EA8),
            activeThumbColor: Colors.white,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }

  Widget _voiceSpeedControl() {
    return Row(
      children: [
        Container(
          width: 26,
          height: 26,
          decoration: BoxDecoration(
            color: const Color(0xFF1F4EA8),
            borderRadius: BorderRadius.circular(7),
          ),
          alignment: Alignment.center,
          child: const Icon(
            Icons.chevron_left_rounded,
            color: Colors.white,
            size: 18,
          ),
        ),
        const SizedBox(width: 10),
        const Text(
          'Normal',
          style: TextStyle(color: Color(0xFF2B323A)),
        ),
        const SizedBox(width: 10),
        Container(
          width: 26,
          height: 26,
          decoration: BoxDecoration(
            color: const Color(0xFF1F4EA8),
            borderRadius: BorderRadius.circular(7),
          ),
          alignment: Alignment.center,
          child: const Icon(
            Icons.chevron_right_rounded,
            color: Colors.white,
            size: 18,
          ),
        ),
      ],
    );
  }

  Widget _profileSectionCard({required String title, required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF7F8FB),
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0F000000),
            blurRadius: 10,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1E2A3A),
            ),
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }

  Widget _profileTextField(String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE0E4EC)),
      ),
      child: Text(
        value,
        style: const TextStyle(color: Color(0xFF1E2A3A)),
      ),
    );
  }

  Widget _profileRowItem({
    required IconData icon,
    required Color color,
    required String title,
    required String subtitle,
  }) {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(12),
          ),
          alignment: Alignment.center,
          child: Icon(icon, color: color),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF1E2A3A),
                ),
              ),
              const SizedBox(height: 3),
              Text(
                subtitle,
                style: const TextStyle(color: Color(0xFF7C8594)),
              ),
            ],
          ),
        ),
        const Icon(Icons.chevron_right_rounded, color: Color(0xFF8A93A3)),
      ],
    );
  }

  Widget _levelTab(String level, String label, bool selected) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 18),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFF1232B6) : Colors.transparent,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Column(
          children: [
            Text(
              level,
              style: TextStyle(
                color: selected ? Colors.white : Colors.black,
                fontSize: 24 / 1.2,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              style: TextStyle(
                color: selected ? const Color(0xFFDDE5FF) : const Color(0xFF1A1D23),
                fontSize: 19,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _lessonItem({
    required String number,
    required String title,
    required String desc,
    required bool active,
  }) {
    final titleColor = active ? const Color(0xFF1550B0) : const Color(0xFF8D9097);
    final bodyColor = active ? const Color(0xFF21262D) : const Color(0xFFB6B9BF);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 40,
          height: 40,
          margin: const EdgeInsets.only(top: 4),
          decoration: BoxDecoration(
            color: active ? const Color(0xFF1352BB) : const Color(0xFFA9ADB4),
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: Text(
            number,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
              fontSize: 20,
            ),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  color: titleColor,
                  fontSize: 45 / 2,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                desc,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: bodyColor,
                  fontSize: 26 / 1.5,
                  height: 1.34,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBottomZone() {
    final learnMode = _selectedNav == 2 || _selectedNav == 3;

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFE5E8EE))),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  gradient: LinearGradient(
                    colors: learnMode
                        ? const [Color(0xFFE04378), Color(0xFFBF004A)]
                        : const [Color(0xFF3169EA), Color(0xFF1E50C5)],
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      learnMode
                          ? 'Continue your course:'
                          : 'Next speaking exercise:',
                      style: TextStyle(
                        color: learnMode
                            ? const Color(0xFFFFD2E4)
                            : const Color(0xFFBBCCFF),
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      learnMode
                          ? 'Greetings and Introductions'
                          : 'Talking About Hometowns',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 20,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            BottomNavigationBar(
              currentIndex: _selectedNav,
              onTap: (i) => setState(() => _selectedNav = i),
              type: BottomNavigationBarType.fixed,
              showUnselectedLabels: true,
              selectedItemColor: const Color(0xFF2F66EE),
              unselectedItemColor: const Color(0xFF8D9098),
              elevation: 0,
              items: const [
                BottomNavigationBarItem(
                  icon: Icon(Icons.chat_bubble_outline),
                  activeIcon: Icon(Icons.chat_bubble),
                  label: 'Conversation',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.school_outlined),
                  activeIcon: Icon(Icons.school),
                  label: 'Academic',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.person_outline),
                  activeIcon: Icon(Icons.person),
                  label: 'Learn',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.menu_book_outlined),
                  activeIcon: Icon(Icons.menu_book),
                  label: 'Writing',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.auto_fix_high_outlined),
                  activeIcon: Icon(Icons.auto_fix_high),
                  label: 'Revised',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.account_circle_outlined),
                  activeIcon: Icon(Icons.account_circle),
                  label: 'General',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
