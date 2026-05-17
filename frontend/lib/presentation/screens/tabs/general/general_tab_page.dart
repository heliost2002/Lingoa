import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:lingora_frontend/core/providers/me_provider.dart';
import 'package:lingora_frontend/core/providers/language_prefs.dart';
import 'package:lingora_frontend/core/localization/app_strings.dart';
import 'package:lingora_frontend/data/repositories/lingora_repository.dart';
import 'package:lingora_frontend/presentation/widgets/common/common.dart';
import 'dart:async';

class GeneralTabPage extends StatefulWidget {
  const GeneralTabPage({
    super.key,
    required this.token,
    required this.nativeLanguage,
    required this.onLogout,
    required this.onNativeLanguageChanged,
    required this.themeMode,
    required this.onThemeModeChanged,
  });

  final String? token;
  final String nativeLanguage;
  final VoidCallback onLogout;
  final ValueChanged<String> onNativeLanguageChanged;
  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onThemeModeChanged;

  @override
  State<GeneralTabPage> createState() => _GeneralTabPageState();
}

class _GeneralTabPageState extends State<GeneralTabPage> {
  int _tabIndex = 0;
  bool _didLoadMe = false;
  final _repository = LingoraRepository();

  final _renameController = TextEditingController();

  final _oldPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _showResetPassword = false;
  bool _changingPassword = false;
  bool _deletingAccount = false;
  String? _changePasswordError;
  String? _changePasswordSuccess;

  String uiT(String key) => AppStrings.of(widget.nativeLanguage, key);

  @override
  void dispose() {
    _renameController.dispose();
    _oldPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _openRenameDialog(MeController me) async {
    if (me.loading) {
      return;
    }

    _renameController.text = (me.username ?? '').trim();
    _renameController.selection = TextSelection(
      baseOffset: 0,
      extentOffset: _renameController.text.length,
    );

    final nextName = await showDialog<String>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(uiT('username')),
          content: TextField(
            controller: _renameController,
            autofocus: true,
            textInputAction: TextInputAction.done,
            decoration: InputDecoration(
              labelText: uiT('username'),
              border: const OutlineInputBorder(),
              isDense: true,
            ),
            onSubmitted: (_) {
              Navigator.of(context).pop(_renameController.text);
            },
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(null),
              child: Text(uiT('cancel')),
            ),
            ElevatedButton(
              onPressed: () =>
                  Navigator.of(context).pop(_renameController.text),
              child: Text(uiT('confirm')),
            ),
          ],
        );
      },
    );

    final trimmed = nextName?.trim();
    if (trimmed == null || trimmed.isEmpty) {
      return;
    }

    me.setUsernameLocal(trimmed);
  }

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
                    _settingsTab(uiT('general'), 0),
                    _settingsTab(uiT('account'), 1),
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
    final selection = await Navigator.of(context).push<LanguageSelectionResult>(
      MaterialPageRoute(
        builder: (_) => LanguageSelectionPage(
          token: widget.token,
          initialNative: me.nativeLanguage,
          initialTarget: me.targetLanguage,
        ),
      ),
    );

    if (selection != null && mounted) {
      await AppStrings.ensureLanguageLoaded(selection.targetLanguage);
      if (!mounted) {
        return;
      }
      me.setTargetLanguage(selection.targetLanguage);

      // Persist target language locally.
      context.read<LanguagePrefs>().setTargetLanguage(selection.targetLanguage);

      await AppStrings.ensureLanguageLoaded(selection.nativeLanguage);
      if (!mounted) {
        return;
      }

      // Keep MeController's language in sync for labels.
      me.setNativeLanguage(selection.nativeLanguage);
      widget.onNativeLanguageChanged(selection.nativeLanguage);
    }
  }

  String _themeModeLabel(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return uiT('theme_light');
      case ThemeMode.dark:
        return uiT('theme_dark');
      case ThemeMode.system:
        return uiT('theme_system');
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
                title: Text(uiT('theme_system')),
                trailing: current == ThemeMode.system
                    ? const Icon(Icons.check, color: Color(0xFF2F66EE))
                    : null,
                onTap: () => Navigator.of(context).pop(ThemeMode.system),
              ),
              ListTile(
                title: Text(uiT('theme_light')),
                trailing: current == ThemeMode.light
                    ? const Icon(Icons.check, color: Color(0xFF2F66EE))
                    : null,
                onTap: () => Navigator.of(context).pop(ThemeMode.light),
              ),
              ListTile(
                title: Text(uiT('theme_dark')),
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

  Widget _settingsTab(String label, int index) {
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
                    ? Theme.of(context).colorScheme.primary
                    : Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              height: 3,
              width: 44,
              decoration: BoxDecoration(
                color: selected
                    ? Theme.of(context).colorScheme.primary
                    : Colors.transparent,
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
    final username = me.username ?? uiT('loading');
    final email = me.email ?? uiT('loading');
    return Column(
      children: [
        _profileSectionCard(
          context: context,
          title: uiT('personal_info'),
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () => _openRenameDialog(me),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 左邊大頭照 icon
                const CircleAvatar(
                  radius: 28,
                  child: Icon(Icons.person, size: 32),
                ),
                const SizedBox(width: 16),
                // 右邊名字大、郵件小
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              me.loading ? uiT('loading') : username,
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium, // 名字大字
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Icon(
                            Icons.edit_rounded,
                            size: 18,
                            color: Color(0xFF8A93A3),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        me.loading ? uiT('loading') : email,
                        style: Theme.of(context).textTheme.bodySmall, // 郵件小字
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        _profileSectionCard(
          context: context,
          title: uiT('security'),
          child: Column(
            children: [
              _profileRowItem(
                icon: Icons.logout_rounded,
                color: const Color(0xFF2C7CFF),
                title: uiT('logout'),
                subtitle: uiT('logout_desc'),
                onTap: widget.onLogout,
              ),
              const Divider(height: 24, color: Color(0xFFE6E8EF)),
              _profileRowItem(
                icon: Icons.lock_reset_rounded,
                color: const Color(0xFF2C7CFF),
                title: uiT('reset_password'),
                subtitle: uiT('reset_password_desc'),
                onTap: () {
                  setState(() {
                    _showResetPassword = !_showResetPassword;
                    _changePasswordError = null;
                    _changePasswordSuccess = null;
                  });
                },
              ),
              if (_showResetPassword) ...[
                const SizedBox(height: 14),
                _buildResetPasswordForm(),
              ],
              const Divider(height: 24, color: Color(0xFFE6E8EF)),
              _profileRowItem(
                icon: Icons.delete_forever_rounded,
                color: const Color(0xFFE04A4A),
                title: uiT('delete_account'),
                subtitle: uiT('delete_account_desc'),
                onTap: _confirmDeleteAccount,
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

  Widget _buildResetPasswordForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: _oldPasswordController,
          obscureText: true,
          decoration: InputDecoration(
            labelText: uiT('current_password'),
            border: const OutlineInputBorder(),
            isDense: true,
          ),
        ),
        const SizedBox(height: 10),
        TextField(
          controller: _newPasswordController,
          obscureText: true,
          decoration: InputDecoration(
            labelText: uiT('new_password'),
            border: const OutlineInputBorder(),
            isDense: true,
          ),
        ),
        const SizedBox(height: 10),
        TextField(
          controller: _confirmPasswordController,
          obscureText: true,
          decoration: InputDecoration(
            labelText: uiT('confirm_new_password'),
            border: const OutlineInputBorder(),
            isDense: true,
          ),
        ),
        if (_changePasswordError != null) ...[
          const SizedBox(height: 10),
          Text(
            _changePasswordError!,
            style: const TextStyle(color: Color(0xFFD73A49)),
          ),
        ],
        if (_changePasswordSuccess != null) ...[
          const SizedBox(height: 10),
          Text(
            _changePasswordSuccess!,
            style: const TextStyle(color: Color(0xFF2E7D32)),
          ),
        ],
        const SizedBox(height: 12),
        Row(
          children: [
            TextButton(
              onPressed: _changingPassword
                  ? null
                  : () {
                      setState(() {
                        _showResetPassword = false;
                        _changePasswordError = null;
                        _changePasswordSuccess = null;
                      });
                    },
              child: Text(uiT('cancel')),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: ElevatedButton(
                onPressed: _changingPassword ? null : _submitChangePassword,
                child: _changingPassword
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(uiT('change_password')),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Future<void> _submitChangePassword() async {
    final token = widget.token;
    if (token == null || token.isEmpty) {
      setState(() => _changePasswordError = uiT('not_authenticated'));
      return;
    }
    if (_newPasswordController.text != _confirmPasswordController.text) {
      setState(() => _changePasswordError = uiT('password_mismatch'));
      return;
    }

    setState(() {
      _changingPassword = true;
      _changePasswordError = null;
      _changePasswordSuccess = null;
    });

    try {
      await _repository.changePassword(
        token: token,
        currentPassword: _oldPasswordController.text,
        newPassword: _newPasswordController.text,
      );
      if (!mounted) {
        return;
      }
      setState(() {
        _changePasswordSuccess = uiT('password_updated');
        _oldPasswordController.clear();
        _newPasswordController.clear();
        _confirmPasswordController.clear();
        _showResetPassword = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(uiT('password_updated'))),
      );
    } on ApiException catch (exc) {
      if (!mounted) {
        return;
      }
      setState(() => _changePasswordError = exc.message);
    } catch (exc) {
      if (!mounted) {
        return;
      }
      setState(() => _changePasswordError = exc.toString());
    } finally {
      if (mounted) {
        setState(() => _changingPassword = false);
      }
    }
  }

  Future<void> _confirmDeleteAccount() async {
    if (_deletingAccount) {
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(uiT('delete_account_title')),
          content: Text(uiT('delete_account_message')),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(uiT('cancel')),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(true),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFE04A4A),
              ),
              child: Text(uiT('confirm_delete'),
                  style: const TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      await _deleteAccount();
    }
  }

  Future<void> _deleteAccount() async {
    final token = widget.token;
    if (token == null || token.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(uiT('not_authenticated'))),
      );
      return;
    }

    setState(() => _deletingAccount = true);
    try {
      await _repository.deleteAccount(token);
      if (!mounted) {
        return;
      }
      widget.onLogout();
    } on ApiException catch (exc) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(exc.message)),
      );
    } catch (exc) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(exc.toString())),
      );
    } finally {
      if (mounted) {
        setState(() => _deletingAccount = false);
      }
    }
  }

  Future<void> _openSupport() async {
    final Uri supportUri = Uri.parse('https://flutter.dev');
    if (!await launchUrl(
      supportUri,
      mode: LaunchMode.externalApplication,
    )) {
      throw Exception('Could not launch $supportUri');
    }
  }

  // General Tab settings
  Widget _generalTab() {
    final me = context.watch<MeController>();
    final targetLabel = me.languageLabel(me.targetLanguage) ?? uiT('loading');
    final nativeLabel = me.languageLabel(me.nativeLanguage) ?? uiT('loading');

    void openLanguageSelection() {
      _openLanguageSelection(me);
    }

    return Column(
      children: [
        _profileSectionCard(
          context: context,
          title: 'Lingoa',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${uiT('version')}: 1.0.0',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 4),
              Text(
                uiT('coach_tip'),
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
              ),
            ],
          ),
        ),
        _settingsRow(
          label: uiT('you_are_studying'),
          value: targetLabel,
          onTap: openLanguageSelection,
          trailing:
              const Icon(Icons.chevron_right_rounded, color: Color(0xFF9AA3B2)),
        ),
        _settingsRow(
          label: uiT('main_language'),
          value: nativeLabel,
          onTap: openLanguageSelection,
          trailing:
              const Icon(Icons.chevron_right_rounded, color: Color(0xFF9AA3B2)),
        ),
        _settingsRow(
          label: uiT('theme_mode'),
          value: _themeModeLabel(widget.themeMode),
          onTap: _openThemeModePicker,
          trailing:
              const Icon(Icons.chevron_right_rounded, color: Color(0xFF9AA3B2)),
        ),
        _settingsToggleRow(
          label: uiT('hide_feedback'),
          value: me.hideFeedback,
          onChanged: me.setHideFeedback,
        ),
        const SizedBox(height: 14),
        _settingsRow(
          label: uiT('support'),
          trailing:
              const Icon(Icons.open_in_new_rounded, color: Color(0xFF9AA3B2)),
          onTap: _openSupport,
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
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(color: Color(0xFFE6E8EF)),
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
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(color: Color(0xFFE6E8EF)),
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
            activeTrackColor:
                Theme.of(context).colorScheme.primary.withValues(alpha: 0.24),
            activeThumbColor: Theme.of(context).colorScheme.primary,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}
