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
          const SizedBox(height: 80),
        ],
      ),
    );
  }
}
