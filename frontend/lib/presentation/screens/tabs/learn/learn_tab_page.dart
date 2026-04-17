import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lingora_frontend/core/localization/app_strings.dart';
import 'package:lingora_frontend/core/providers/me_provider.dart';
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

  void _selectLessonTitle(String title) {
    context.read<MeController>().setLearnTabTitle(title);
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 180),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Text(
              t('lesson_list'),
              style: TextStyle(
                color: cs.primary,
                fontSize: 25,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: cs.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: cs.outlineVariant),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(
                  t('flexible_mode'),
                  style: TextStyle(
                    color: cs.primary,
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(width: 12),
                Switch(
                  value: _flexibleMode,
                  onChanged: (value) => setState(() => _flexibleMode = value),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Container(
            decoration: BoxDecoration(
              color: cs.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(26),
              border: Border.all(color: cs.outlineVariant),
            ),
            child: Row(
              children: [
                levelTab(context, 'A1', t('level_novice'), true),
                levelTab(context, 'A2', t('level_elementary'), false),
                levelTab(context, 'B1', t('level_intermediate'), false),
                levelTab(context, 'B2', t('level_upper_intermediate'), false),
                levelTab(context, 'C1', t('level_advanced'), false),
              ],
            ),
          ),
          const SizedBox(height: 20),
          lessonItem(
            context: context,
            number: '1',
            title: t('lesson_greetings'),
            desc: t('lesson_greetings_desc'),
            active: true,
            onTap: () => _selectLessonTitle(t('lesson_greetings')),
          ),
          Divider(height: 28, color: cs.outlineVariant),
          lessonItem(
            context: context,
            number: '2',
            title: t('lesson_pronouns'),
            desc: t('lesson_pronouns_desc'),
            active: true,
            onTap: () => _selectLessonTitle(t('lesson_pronouns')),
          ),
          Divider(height: 28, color: cs.outlineVariant),
          lessonItem(
            context: context,
            number: '3',
            title: t('lesson_verbs'),
            desc: t('lesson_verbs_desc'),
            active: false,
            onTap: () => _selectLessonTitle(t('lesson_verbs')),
          ),
        ],
      ),
    );
  }
}
