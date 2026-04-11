import 'package:flutter/material.dart';
import 'package:lingora_frontend/core/localization/app_strings.dart';

class GeneralTabPage extends StatefulWidget {
  const GeneralTabPage({
    super.key,
    required this.nativeLanguage,
    required this.onLogout,
  });

  final String nativeLanguage;
  final VoidCallback onLogout;

  @override
  State<GeneralTabPage> createState() => _GeneralTabPageState();
}

class _GeneralTabPageState extends State<GeneralTabPage> {
  int _tabIndex = 0;

  String t(String key) => AppStrings.of(widget.nativeLanguage, key);

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final horizontal = width < 360 ? 14.0 : width < 480 ? 18.0 : 24.0;

        return Container(
          color: Colors.white,
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(horizontal, 12, horizontal, 140),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    _profileTab(t('general'), 0),
                    _profileTab(t('account'), 1),
                  ],
                ),
                const SizedBox(height: 18),
                _tabIndex == 1 ? _accountTab() : _generalTab(),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _profileTab(String label, int index) {
    final selected = _tabIndex == index;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _tabIndex = index),
        child: Column(
          children: [
            Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color:
                    selected ? const Color(0xFF2B66D9) : const Color(0xFF8C95A5),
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

  Widget _generalTab() {
    return _sectionCard(
      title: t('general'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Lingora',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1E2A3A),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'App language: ${widget.nativeLanguage}',
            style: const TextStyle(color: Color(0xFF5A6575)),
          ),
        ],
      ),
    );
  }

  Widget _accountTab() {
    return _sectionCard(
      title: t('account'),
      child: Column(
        children: [
          _actionRow(
            icon: Icons.logout_rounded,
            color: const Color(0xFF2C7CFF),
            title: t('logout'),
            subtitle: t('logout_desc'),
            onTap: widget.onLogout,
          ),
        ],
      ),
    );
  }

  Widget _sectionCard({required String title, required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE6E8EF)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              color: Color(0xFF1E2A3A),
            ),
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }

  Widget _actionRow({
    required IconData icon,
    required Color color,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Row(
        children: [
          Icon(icon, color: color),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(color: Color(0xFF8C95A5), fontSize: 12),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded, color: Color(0xFF9AA3B2)),
        ],
      ),
    );
  }
}
