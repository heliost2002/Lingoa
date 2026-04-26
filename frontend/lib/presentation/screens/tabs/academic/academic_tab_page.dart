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
  final void Function(String title, String skill, String topicKey)?
      onOpenAcademicLesson;

  @override
  State<AcademicTabPage> createState() => _AcademicTabPageState();
}

class _AcademicTabPageState extends State<AcademicTabPage> {
  String t(String key) => AppStrings.of(widget.nativeLanguage, key);

  static const List<_AcademicSectionData> _sections = [
    _AcademicSectionData(
      titleKey: 'academic_writing',
      skill: 'academic_writing',
      icon: Icons.edit_note_rounded,
      topicKeys: [
        'academic_writing_business_case',
        'academic_writing_engineering_report',
        'academic_writing_computer_science_proposal',
        'academic_writing_medical_case',
        'academic_writing_education_study',
        'academic_writing_psychology_review',
        'academic_writing_economics_brief',
        'academic_writing_environmental_report',
        'academic_writing_legal_memo',
        'academic_writing_tourism_report',
      ],
    ),
    _AcademicSectionData(
      titleKey: 'academic_reading',
      skill: 'academic_reading',
      icon: Icons.menu_book_rounded,
      topicKeys: [
        'academic_reading_business_article',
        'academic_reading_engineering_standard',
        'academic_reading_computer_science_paper',
        'academic_reading_medical_abstract',
        'academic_reading_education_article',
        'academic_reading_psychology_report',
        'academic_reading_economics_commentary',
        'academic_reading_environmental_assessment',
        'academic_reading_legal_case',
        'academic_reading_tourism_market',
      ],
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
          ..._sections.map(_buildSection),
          const SizedBox(height: 96),
        ],
      ),
    );
  }

  Widget _buildSection(_AcademicSectionData section) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.only(bottom: 18),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cs.surfaceContainer,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: cs.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(section.icon, color: cs.primary),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  t(section.titleKey),
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: cs.onSurface,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Divider(height: 1, color: cs.outlineVariant),
          const SizedBox(height: 8),
          ...section.topicKeys.map(
            (topicKey) => ListTile(
              contentPadding: EdgeInsets.zero,
              dense: true,
              title: Text(
                t(topicKey),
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
                final title = t(topicKey);
                context.read<MeController>().setAcademicTabTitle(title);
                widget.onOpenAcademicLesson?.call(
                  title,
                  section.skill,
                  topicKey,
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _AcademicSectionData {
  const _AcademicSectionData({
    required this.titleKey,
    required this.skill,
    required this.icon,
    required this.topicKeys,
  });

  final String titleKey;
  final String skill;
  final IconData icon;
  final List<String> topicKeys;
}
