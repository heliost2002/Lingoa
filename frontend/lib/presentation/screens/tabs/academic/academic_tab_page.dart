import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lingora_frontend/core/localization/app_strings.dart';
import 'package:lingora_frontend/core/providers/me_provider.dart';

class AcademicTabPage extends StatefulWidget {
  const AcademicTabPage({super.key, required this.nativeLanguage});
  final String nativeLanguage;
  @override
  State<AcademicTabPage> createState() => _AcademicTabPageState();
}

class _AcademicTabPageState extends State<AcademicTabPage> {
  String t(String key) => AppStrings.of(widget.nativeLanguage, key);
  final List<String> _itemKeys = const [
    'academic_writing',
    'research_methods',
    'presentation_skills',
  ];

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Container(
      color: cs.surface,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 140),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              t('tab_academic'),
              style: TextStyle(
                color: cs.onSurface,
                fontSize: 26,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              t('lesson_list'),
              style: TextStyle(
                color: cs.onSurfaceVariant,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 24),
            ..._itemKeys.map(
              (key) => ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  t(key),
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: cs.onSurface,
                  ),
                ),
                trailing: Icon(
                  Icons.chevron_right_rounded,
                  color: cs.onSurfaceVariant,
                ),
                onTap: () =>
                    context.read<MeController>().setAcademicTabTitle(t(key)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
