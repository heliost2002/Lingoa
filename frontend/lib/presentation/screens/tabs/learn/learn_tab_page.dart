import 'package:flutter/material.dart';
import 'package:lingora_frontend/core/localization/app_strings.dart';
import 'package:lingora_frontend/presentation/widgets/common/common.dart';

class LearnTabPage extends StatefulWidget {
  const LearnTabPage({
    super.key,
    required this.nativeLanguage,
  });

  final String nativeLanguage;

  @override
  State<LearnTabPage> createState() => _LearnTabPageState();
}

class _LearnTabPageState extends State<LearnTabPage> {
  bool _flexibleMode = true;

  String t(String key) => AppStrings.of(widget.nativeLanguage, key);

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 180),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Text(
              t('lesson_list'),
              style: const TextStyle(
                color: Color(0xFF133F8A),
                fontSize: 25,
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
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(
                  t('flexible_mode'),
                  style: const TextStyle(
                    color: Color(0xFF0E3F8D),
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(width: 12),
                Switch(
                  value: _flexibleMode,
                  activeTrackColor: const Color(0xFF17479B),
                  activeThumbColor: Colors.white,
                  onChanged: (value) => setState(() => _flexibleMode = value),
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
            desc: t('lesson_greetings_desc'),
            active: true,
          ),
          const Divider(height: 28, color: Color(0xFFE3E5E8)),
          lessonItem(
            number: '2',
            title: t('lesson_pronouns'),
            desc: t('lesson_pronouns_desc'),
            active: true,
          ),
          const Divider(height: 28, color: Color(0xFFE3E5E8)),
          lessonItem(
            number: '3',
            title: t('lesson_verbs'),
            desc: t('lesson_verbs_desc'),
            active: false,
          ),
        ],
      ),
    );
  }
}
