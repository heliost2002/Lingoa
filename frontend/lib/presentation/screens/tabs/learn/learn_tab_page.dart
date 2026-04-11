part of lingora_frontend;

class LearnTabPage extends StatelessWidget {
  const LearnTabPage({super.key, required this.state});

  final _HomeScreenState state;

  @override
  Widget build(BuildContext context) => state._buildLearnPage();
}

extension _LearnTabMethods on _HomeScreenState {
Widget _buildLearnPage() {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 180),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 12),
          Center(
            child: Text(
              t('lesson_list'),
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
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(top: 18),
                      child: Icon(
                        Icons.menu_book_rounded,
                        color: Color(0xFFE32E34),
                        size: 92,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Text(
                        t('lesson_card_desc'),
                        style: const TextStyle(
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
                    Text(
                      t('flexible_mode'),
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
                          updateState(() => _flexibleModeLearn = value),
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
                levelTab('A1', t('level_novice'), true),
                levelTab('A2', t('level_elementary'), false),
                levelTab('B1', t('level_intermediate'), false),
                levelTab('B2', t('level_upper_intermediate'), false),
                levelTab('C1', t('level_advanced'), false),
              ],
            ),
          ),
          const SizedBox(height: 20),
            lessonItem(
              number: '1',
              title: t('lesson_greetings'),
              desc:
                  t('lesson_greetings_desc'),
              active: true,
            ),
          const Divider(height: 28, color: Color(0xFFE3E5E8)),
            lessonItem(
              number: '2',
              title: t('lesson_pronouns'),
              desc:
                  t('lesson_pronouns_desc'),
              active: true,
            ),
          const Divider(height: 28, color: Color(0xFFE3E5E8)),
            lessonItem(
              number: '3',
              title: t('lesson_verbs'),
              desc:
                  t('lesson_verbs_desc'),
              active: false,
            ),
        ],
      ),
    );
  }
}





