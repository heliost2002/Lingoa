import 'package:flutter/material.dart';
import 'package:lingora_frontend/core/localization/app_strings.dart';

class RevisedTabPage extends StatelessWidget {
  const RevisedTabPage({
    super.key,
    required this.nativeLanguage,
  });

  final String nativeLanguage;

  String t(String key) => AppStrings.of(nativeLanguage, key);

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 140),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _revisedCard(
                  title: t('quick_answer'),
                  subtitle: t('multiple_choice'),
                  icon: Icons.help_outline_rounded,
                  color: const Color(0xFF2F66EE),
                ),
                const SizedBox(width: 14),
                _revisedCard(
                  title: t('flashcards'),
                  subtitle: t('spelling_practice'),
                  icon: Icons.keyboard_rounded,
                  color: const Color(0xFFED8B2A),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Text(
              t('vocabulary_list'),
              style: const TextStyle(
                color: Color(0xFF6B7280),
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 10),
            _revisedListRow(title: 'router', subtitle: 'router'),
            const Divider(height: 26, color: Color(0xFFE6E8EF)),
            _revisedListRow(
              title: t('one_word'),
              subtitle: '',
              trailing: const Icon(
                Icons.chevron_right_rounded,
                color: Color(0xFF9AA3B2),
              ),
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
}
