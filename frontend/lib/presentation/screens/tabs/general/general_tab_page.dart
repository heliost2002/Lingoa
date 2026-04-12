import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lingora_frontend/core/providers/me_provider.dart';
import 'package:lingora_frontend/core/localization/app_strings.dart';
import 'package:lingora_frontend/presentation/screens/tabs/general/language_selection_page.dart';

class GeneralTabPage extends StatefulWidget {
  const GeneralTabPage({
    super.key,
    required this.token,
    required this.nativeLanguage,
    required this.onLogout,
    required this.onOpenLearnTab,
    required this.onNativeLanguageChanged,
    required this.themeMode,
    required this.onThemeModeChanged,
  });

  final String? token;
  final String nativeLanguage;
  final VoidCallback onLogout;
  final VoidCallback onOpenLearnTab;
  final ValueChanged<String> onNativeLanguageChanged;
  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onThemeModeChanged;

  @override
  State<GeneralTabPage> createState() => _GeneralTabPageState();
}

class _GeneralTabPageState extends State<GeneralTabPage> {
  int _tabIndex = 0;
  bool _didLoadMe = false;

  String t(String key) => AppStrings.of(widget.nativeLanguage, key);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_didLoadMe) {
      return;
    }
    _didLoadMe = true;
    context.read<MeController>().ensureLoaded(widget.token);
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final horizontal = width < 360
            ? 14.0
            : width < 480
                ? 18.0
                : 24.0;

        return Container(
          color: cs.surface,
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

  Future<void> _openLanguageSelection(MeController me) async {
    final selectedNative = await Navigator.of(context).push<String>(
      MaterialPageRoute(
        builder: (_) => LanguageSelectionPage(
          token: widget.token,
          displayLanguage: widget.nativeLanguage,
          initialNative: me.nativeLanguage,
          initialTarget: me.targetLanguage,
        ),
      ),
    );

    if (selectedNative != null && mounted) {
      await context
          .read<MeController>()
          .ensureLoaded(widget.token, force: true);
      widget.onNativeLanguageChanged(selectedNative);
    }
  }

  String _themeModeLabel(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return t('theme_light');
      case ThemeMode.dark:
        return t('theme_dark');
      case ThemeMode.system:
        return t('theme_system');
    }
  }

  String _voiceSpeedLabel(String speed) {
    switch (speed) {
      case 'slow':
        return t('voice_slow');
      case 'fast':
        return t('voice_fast');
      case 'normal':
      default:
        return t('voice_normal');
    }
  }

  Future<void> _openThemeModePicker() async {
    final selected = await showModalBottomSheet<ThemeMode>(
      context: context,
      showDragHandle: true,
      builder: (context) {
        final current = widget.themeMode;
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                title: Text(t('theme_system')),
                trailing: current == ThemeMode.system
                    ? const Icon(Icons.check, color: Color(0xFF2F66EE))
                    : null,
                onTap: () => Navigator.of(context).pop(ThemeMode.system),
              ),
              ListTile(
                title: Text(t('theme_light')),
                trailing: current == ThemeMode.light
                    ? const Icon(Icons.check, color: Color(0xFF2F66EE))
                    : null,
                onTap: () => Navigator.of(context).pop(ThemeMode.light),
              ),
              ListTile(
                title: Text(t('theme_dark')),
                trailing: current == ThemeMode.dark
                    ? const Icon(Icons.check, color: Color(0xFF2F66EE))
                    : null,
                onTap: () => Navigator.of(context).pop(ThemeMode.dark),
              ),
            ],
          ),
        );
      },
    );

    if (selected != null && selected != widget.themeMode) {
      widget.onThemeModeChanged(selected);
    }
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
                color: selected
                    ? const Color(0xFF2B66D9)
                    : const Color(0xFF8C95A5),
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

  // Account Tab settings
  Widget _accountTab() {
    final me = context.watch<MeController>();
    final username = me.username ?? t('loading');
    final email = me.email ?? t('loading');
    return Column(
      children: [
        _profileSectionCard(
          context: context,
          title: t('personal_info'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                t('username'),
                style: const TextStyle(color: Color(0xFF5A6575)),
              ),
              const SizedBox(height: 8),
              _profileTextField(context, me.loading ? t('loading') : username),
              const SizedBox(height: 14),
              Text(
                t('email_cannot_change'),
                style: const TextStyle(color: Color(0xFF5A6575)),
              ),
              const SizedBox(height: 8),
              _profileTextField(context, me.loading ? t('loading') : email),
            ],
          ),
        ),
        const SizedBox(height: 16),
        _profileSectionCard(
          context: context,
          title: t('security'),
          child: Column(
            children: [
              _profileRowItem(
                icon: Icons.logout_rounded,
                color: const Color(0xFF2C7CFF),
                title: t('logout'),
                subtitle: t('logout_desc'),
                onTap: widget.onLogout,
              ),
              const Divider(height: 24, color: Color(0xFFE6E8EF)),
              _profileRowItem(
                icon: Icons.lock_reset_rounded,
                color: const Color(0xFF2C7CFF),
                title: t('reset_password'),
                subtitle: t('reset_password_desc'),
                onTap: () => {
                  // TODO: implement password reset
                },
              ),
              const Divider(height: 24, color: Color(0xFFE6E8EF)),
              _profileRowItem(
                icon: Icons.delete_forever_rounded,
                color: const Color(0xFFE04A4A),
                title: t('delete_account'),
                subtitle: t('delete_account_desc'),
                onTap: () => {
                  // TODO: implement account deletion
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _profileRowItem({
    required IconData icon,
    required Color color,
    required String title,
    required String subtitle,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Row(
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
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: color,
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
      ),
    );
  }

  Widget _profileSectionCard({
    required BuildContext context,
    required String title,
    required Widget child,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      width: double.infinity,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).colorScheme.shadow.withValues(alpha: 0.08),
            blurRadius: 10,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }

  Widget _profileTextField(BuildContext context, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      width: 250,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
      ),
      child: Text(
        value,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: Theme.of(context).colorScheme.onSurface,
          fontSize: 14,
        ),
      ),
    );
  }

  // Gernal Tab settings
  Widget _generalTab() {
    final me = context.watch<MeController>();
    final targetLabel = me.languageLabel(me.targetLanguage) ?? t('loading');
    final nativeLabel = me.languageLabel(me.nativeLanguage) ?? t('loading');

    void openLanguageSelection() {
      _openLanguageSelection(me);
    }

    return Column(
      children: [
        _settingsRow(
          label: t('you_are_studying'),
          value: targetLabel,
          onTap: openLanguageSelection,
          trailing:
              const Icon(Icons.chevron_right_rounded, color: Color(0xFF9AA3B2)),
        ),
        _settingsRow(
          label: t('main_language'),
          value: nativeLabel,
          onTap: openLanguageSelection,
          trailing:
              const Icon(Icons.chevron_right_rounded, color: Color(0xFF9AA3B2)),
        ),
        _settingsRow(
          label: t('language_level'),
          value: t('level_a1'),
          onTap: widget.onOpenLearnTab,
          trailing:
              const Icon(Icons.chevron_right_rounded, color: Color(0xFF9AA3B2)),
        ),
        _settingsRow(
          label: t('voice_speed'),
          value: _voiceSpeedLabel(me.voiceSpeed),
          onTap: () {
            _showSpeedPicker(context, me);
          },
          trailing:
              const Icon(Icons.chevron_right_rounded, color: Color(0xFF9AA3B2)),
        ),
        _settingsRow(
          label: t('theme_mode'),
          value: _themeModeLabel(widget.themeMode),
          onTap: _openThemeModePicker,
          trailing:
              const Icon(Icons.chevron_right_rounded, color: Color(0xFF9AA3B2)),
        ),
        _settingsToggleRow(
          label: t('hide_feedback'),
          value: me.hideFeedback,
          onChanged: me.setHideFeedback,
        ),
        _settingsToggleRow(
          label: t('tutorial'),
          value: me.tutorial,
          onChanged: me.setTutorial,
        ),
        const SizedBox(height: 14),
        _settingsRow(
          label: t('support'),
          trailing:
              const Icon(Icons.open_in_new_rounded, color: Color(0xFF9AA3B2)),
        ),
      ],
    );
  }

  Widget _settingsRow(
      {required String label,
      String? value,
      VoidCallback? onTap,
      Widget? trailing}) {
    final row = Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        border: Border(
          bottom:
              BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurface,
                fontSize: 15,
              ),
            ),
          ),
          if (value != null) ...[
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                value,
                textAlign: TextAlign.right,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurfaceVariant),
              ),
            ),
          ],
          if (trailing != null) ...[
            const SizedBox(width: 8),
            trailing,
          ],
        ],
      ),
    );

    if (onTap == null) {
      return row;
    }
    return InkWell(onTap: onTap, child: row);
  }

  Widget _settingsToggleRow({
    required String label,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        border: Border(
          bottom:
              BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurface,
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

  void _showSpeedPicker(BuildContext context, MeController me) {
    final current = me.voiceSpeed;

    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (_) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: ['slow', 'normal', 'fast'].map((e) {
            final selected = current == e;
            return ListTile(
              title: Text(_voiceSpeedLabel(e)),
              trailing: selected ? const Icon(Icons.check, color: Color(0xFF2F66EE)) : null,
              onTap: () {
                me.setVoiceSpeed(e);
                Navigator.pop(context);
              },
            );
          }).toList(),
        );
      },
    );
  }
}
