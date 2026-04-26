import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lingora_frontend/core/localization/app_strings.dart';
import 'package:lingora_frontend/core/providers/me_provider.dart';

class AcademicTabPage extends StatefulWidget {
  const AcademicTabPage({
    super.key,
    required this.nativeLanguage,
    this.onOpenAcademicLesson,
  });

  final String nativeLanguage;
  final void Function(String title, String skill)? onOpenAcademicLesson;

  @override
  State<AcademicTabPage> createState() => _AcademicTabPageState();
}

class _AcademicTabPageState extends State<AcademicTabPage> {
  String t(String key) => AppStrings.of(widget.nativeLanguage, key);
  final List<_AcademicLessonData> _items = const [
    _AcademicLessonData(
      titleKey: 'academic_writing',
      skill: 'academic_writing',
      icon: Icons.edit_note_rounded,
    ),
    _AcademicLessonData(
      titleKey: 'research_methods',
      skill: 'research_methods',
      icon: Icons.science_rounded,
    ),
    _AcademicLessonData(
      titleKey: 'presentation_skills',
      skill: 'presentation_skills',
      icon: Icons.co_present_rounded,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            decoration: BoxDecoration(
              color: cs.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(18),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 7),
            child: Text(
              t('tab_academic'),
              style: TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 20,
                color: cs.onSurface,
              ),
            ),
          ),
          const SizedBox(height: 16),
          ..._items.map(
            (item) => ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(item.icon, color: cs.primary),
              title: Text(
                t(item.titleKey),
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: cs.onSurface,
                ),
              ),
              trailing: Icon(
                Icons.chevron_right_rounded,
                color: cs.onSurfaceVariant,
              ),
              onTap: () {
                final title = t(item.titleKey);
                context.read<MeController>().setAcademicTabTitle(title);
                widget.onOpenAcademicLesson?.call(title, item.skill);
              },
            ),
          ),
          const SizedBox(height: 80),
        ],
      ),
    );
  }
}

class _AcademicLessonData {
  const _AcademicLessonData({
    required this.titleKey,
    required this.skill,
    required this.icon,
  });

  final String titleKey;
  final String skill;
  final IconData icon;
}
