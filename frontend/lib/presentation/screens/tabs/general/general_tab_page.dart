part of lingora_frontend;

class GeneralTabPage extends StatelessWidget {
  const GeneralTabPage({super.key, required this.state});

  final _HomeScreenState state;

  @override
  Widget build(BuildContext context) => state._buildProfilePage();
}

extension _GeneralTabMethods on _HomeScreenState {
Widget _buildProfilePage() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final horizontal =
            width < 360 ? 14.0 : width < 480 ? 18.0 : 24.0;
        final maxWidth = width < 600 ? width : 560.0;

        return Container(
          color: Colors.white,
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(horizontal, 12, horizontal, 140),
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: maxWidth),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 6),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        _profileTab(t('general'), 0),
                        _profileTab(t('account'), 1),
                      ],
                    ),
                    const SizedBox(height: 18),
                    _showResetPassword
                        ? _buildResetPasswordPage()
                        : _profileTabIndex == 1
                            ? _buildAccountTab()
                            : _buildGeneralTab(),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _profileTab(String label, int index) {
    final selected = _profileTabIndex == index;
    return Expanded(
      child: InkWell(
        onTap: () => updateState(() => _profileTabIndex = index),
        child: Column(
          children: [
            Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: selected ? const Color(0xFF2B66D9) : const Color(0xFF8C95A5),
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

  Widget _buildAccountTab() {
    final username = _meUsername ?? t('loading');
    final email = _meEmail ?? t('loading');
    return Column(
      children: [
        _profileSectionCard(
          context: context,
          title: t('personal_info'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (_meError != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    _meError!,
                    style: const TextStyle(color: Color(0xFFE04A4A)),
                  ),
                ),
              Text(
                t('username'),
                style: TextStyle(color: Color(0xFF5A6575)),
              ),
              const SizedBox(height: 8),
              _profileTextField(context, _meLoading ? t('loading') : username),
              const SizedBox(height: 14),
              Text(
                t('email_cannot_change'),
                style: TextStyle(color: Color(0xFF5A6575)),
              ),
              const SizedBox(height: 8),
              _profileTextField(context, _meLoading ? t('loading') : email),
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
                onTap: () => updateState(() => _showResetPassword = true),
              ),
              const Divider(height: 24, color: Color(0xFFE6E8EF)),
              _profileRowItem(
                icon: Icons.delete_forever_rounded,
                color: const Color(0xFFE04A4A),
                title: t('delete_account'),
                subtitle: t('delete_account_desc'),
                onTap: _confirmDeleteAccount,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildResetPasswordPage() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextButton.icon(
          onPressed: () => updateState(() => _showResetPassword = false),
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 16),
          label: Text(t('back')),
        ),
        const SizedBox(height: 8),
        Text(
          t('change_password'),
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: Color(0xFF1E2A3A),
          ),
        ),
        const SizedBox(height: 16),
        _profileInputField(
          label: t('current_password'),
          controller: _oldPasswordController,
          obscure: true,
        ),
        const SizedBox(height: 12),
        _profileInputField(
          label: t('new_password'),
          controller: _newPasswordController,
          obscure: true,
        ),
        const SizedBox(height: 12),
        _profileInputField(
          label: t('confirm_new_password'),
          controller: _confirmPasswordController,
          obscure: true,
        ),
        if (_changePasswordError != null) ...[
          const SizedBox(height: 12),
          Text(
            _changePasswordError!,
            style: const TextStyle(color: Color(0xFFE04A4A)),
          ),
        ],
        if (_changePasswordSuccess != null) ...[
          const SizedBox(height: 12),
          Text(
            _changePasswordSuccess!,
            style: const TextStyle(color: Color(0xFF1F9D55)),
          ),
        ],
        const SizedBox(height: 18),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: _changingPassword ? null : _submitChangePassword,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF2F66EE),
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: Text(
              _changingPassword ? t('saving') : t('confirm'),
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _submitChangePassword() async {
    final token = widget.token;
    if (token == null || token.isEmpty) {
      updateState(() => _changePasswordError = t('not_authenticated'));
      return;
    }
    if (_newPasswordController.text != _confirmPasswordController.text) {
      updateState(() => _changePasswordError = t('password_mismatch'));
      return;
    }
    updateState(() {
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
      updateState(() {
        _changePasswordSuccess = t('password_updated');
        _oldPasswordController.clear();
        _newPasswordController.clear();
        _confirmPasswordController.clear();
        _showResetPassword = false;
      });
    } on ApiException catch (exc) {
      updateState(() => _changePasswordError = exc.message);
    } catch (exc) {
      updateState(() => _changePasswordError = exc.toString());
    } finally {
      if (mounted) {
        updateState(() => _changingPassword = false);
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
          title: Text(t('delete_account_title')),
          content: Text(t('delete_account_message')),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(t('cancel')),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(true),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFE04A4A),
              ),
              child: Text(t('confirm_delete')),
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
        SnackBar(content: Text(t('not_authenticated'))),
      );
      return;
    }

    updateState(() => _deletingAccount = true);
    try {
      await _repository.deleteAccount(token);
      widget.onLogout();
    } on ApiException catch (exc) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(exc.message)),
      );
    } catch (exc) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(exc.toString())),
      );
    } finally {
      if (mounted) {
        updateState(() => _deletingAccount = false);
      }
    }
  }

  Widget _buildGeneralTab() {
    final targetLabel = _languageLabel(_meTargetLanguage) ?? t('loading');
    final nativeLabel = _languageLabel(_meNativeLanguage) ?? t('loading');
    return Column(
      children: [
        _settingsRow(
          label: t('you_are_studying'),
          value: targetLabel,
          trailing: const Icon(Icons.chevron_right_rounded,
              color: Color(0xFF9AA3B2)),
        ),
        _settingsRow(
          label: t('main_language'),
          value: nativeLabel,
          trailing: const Icon(Icons.chevron_right_rounded,
              color: Color(0xFF9AA3B2)),
        ),
        _settingsRow(
          label: t('language_level'),
          value: t('level_a1'),
          trailing: const Icon(Icons.chevron_right_rounded,
              color: Color(0xFF9AA3B2)),
        ),
        _settingsRow(
          label: t('voice_speed'),
          customTrailing: _voiceSpeedControl(),
        ),
        _settingsToggleRow(
          label: t('review_before_sending'),
          value: _reviewBeforeSend,
          onChanged: (v) => updateState(() => _reviewBeforeSend = v),
        ),
        _settingsToggleRow(
          label: t('hide_feedback'),
          value: _hideFeedback,
          onChanged: (v) => updateState(() => _hideFeedback = v),
        ),
        _settingsToggleRow(
          label: t('tutorial'),
          value: _tutorial,
          onChanged: (v) => updateState(() => _tutorial = v),
        ),
        const SizedBox(height: 14),
        _settingsRow(
          label: t('support'),
          trailing: const Icon(Icons.open_in_new_rounded,
              color: Color(0xFF9AA3B2)),
        ),
      ],
    );
  }

  Widget _settingsRow({
    required String label,
    String? value,
    Widget? trailing,
    Widget? customTrailing,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(color: Color(0xFFE9ECF2)),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                color: Color(0xFF2B323A),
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
                style: const TextStyle(color: Color(0xFF8C95A5)),
              ),
            ),
          ],
          if (customTrailing != null) customTrailing,
          if (customTrailing == null && trailing != null) trailing,
        ],
      ),
    );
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
          bottom: BorderSide(color: Color(0xFFE9ECF2)),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                color: Color(0xFF2B323A),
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

  Widget _voiceSpeedControl() {
    return Row(
      children: [
        Container(
          width: 26,
          height: 26,
          decoration: BoxDecoration(
            color: const Color(0xFF1F4EA8),
            borderRadius: BorderRadius.circular(7),
          ),
          alignment: Alignment.center,
          child: const Icon(
            Icons.chevron_left_rounded,
            color: Colors.white,
            size: 18,
          ),
        ),
        const SizedBox(width: 10),
        Text(
          t('voice_normal'),
          style: const TextStyle(color: Color(0xFF2B323A)),
        ),
        const SizedBox(width: 10),
        Container(
          width: 26,
          height: 26,
          decoration: BoxDecoration(
            color: const Color(0xFF1F4EA8),
            borderRadius: BorderRadius.circular(7),
          ),
          alignment: Alignment.center,
          child: const Icon(
            Icons.chevron_right_rounded,
            color: Colors.white,
            size: 18,
          ),
        ),
      ],
    );
  }

  Widget _profileSectionCard({
    required BuildContext context,
    required String title,
    required Widget child,
  }) {
    final width = MediaQuery.of(context).size.width;
    final padding = width < 360 ? 12.0 : 16.0;
    final titleSize = width < 360 ? 16.0 : 18.0;
    return Container(
      padding: EdgeInsets.all(padding),
      decoration: BoxDecoration(
        color: const Color(0xFFF7F8FB),
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0F000000),
            blurRadius: 10,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: titleSize,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF1E2A3A),
            ),
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }

  Widget _profileTextField(BuildContext context, String value) {
    final width = MediaQuery.of(context).size.width;
    final horizontal = width < 360 ? 10.0 : 14.0;
    final fontSize = width < 360 ? 13.0 : 14.0;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: horizontal, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE0E4EC)),
      ),
      child: Text(
        value,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(color: const Color(0xFF1E2A3A), fontSize: fontSize),
      ),
    );
  }

  Widget _profileInputField({
    required String label,
    required TextEditingController controller,
    bool obscure = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(color: Color(0xFF5A6575)),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          obscureText: obscure,
          decoration: InputDecoration(
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFE0E4EC)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFE0E4EC)),
            ),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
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
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1E2A3A),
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
}



