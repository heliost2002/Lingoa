import 'package:flutter/material.dart';
import 'package:lingora_frontend/core/localization/app_strings.dart';
import 'package:lingora_frontend/data/repositories/lingora_repository.dart';

class LanguageSelectionResult {
  const LanguageSelectionResult({
    required this.nativeLanguage,
    required this.targetLanguage,
  });

  final String nativeLanguage;
  final String targetLanguage;
}

class LanguageSelectionPage extends StatefulWidget {
  const LanguageSelectionPage({
    super.key,
    required this.token,
    required this.displayLanguage,
    required this.initialNative,
    required this.initialTarget,
    this.onCompleted,
    this.showAppBar = true,
    this.lockBack = false,
  });

  final String? token;
  final String displayLanguage;
  final String? initialNative;
  final String? initialTarget;
  final ValueChanged<LanguageSelectionResult>? onCompleted;
  final bool showAppBar;
  final bool lockBack;

  @override
  State<LanguageSelectionPage> createState() => _LanguageSelectionPageState();
}

class _LanguageSelectionPageState extends State<LanguageSelectionPage> {
  final LingoraRepository _repository = LingoraRepository();

  String? _native;
  String? _target;
  bool _saving = false;
  String? _error;

  String get _activeDisplayLanguage => _native ?? widget.displayLanguage;

  String t(String key) => AppStrings.of(_activeDisplayLanguage, key);

  static const List<String> _languageCodes = [
    'en',
    'zh-Hant',
    'ja',
    'ko',
    'fr',
    'de',
    'es',
  ];

  @override
  void initState() {
    super.initState();
    _native = widget.initialNative;
    _target = widget.initialTarget;
  }

  String _labelFor(String code) {
    switch (code) {
      case 'en':
        return t('lang_english');
      case 'zh-Hant':
        return t('lang_zh_hant');
      case 'ja':
        return t('lang_japanese');
      case 'ko':
        return t('lang_korean');
      case 'fr':
        return t('lang_french');
      case 'de':
        return t('lang_german');
      case 'es':
        return t('lang_spanish');
      default:
        return code;
    }
  }

  String _flagFor(String code) {
    switch (code) {
      case 'en':
        return '🇺🇸';
      case 'zh-Hant':
        return '🇹🇼';
      case 'ja':
        return '🇯🇵';
      case 'ko':
        return '🇰🇷';
      case 'fr':
        return '🇫🇷';
      case 'de':
        return '🇩🇪';
      case 'es':
        return '🇪🇸';
      default:
        return '🌐';
    }
  }

  Future<void> _save() async {
    final token = widget.token;
    if (token == null || token.isEmpty) {
      setState(() => _error = t('not_authenticated'));
      return;
    }
    if (_native == null || _target == null) {
      setState(() => _error = t('failed'));
      return;
    }

    setState(() {
      _saving = true;
      _error = null;
    });

    try {
      await _repository.saveLanguage(
        token: token,
        nativeLanguage: _native!,
        targetLanguage: _target!,
      );
      if (mounted) {
        final result = LanguageSelectionResult(
          nativeLanguage: _native!,
          targetLanguage: _target!,
        );
        if (widget.onCompleted != null) {
          widget.onCompleted!(result);
        } else {
          Navigator.of(context).pop(result);
        }
      }
    } on ApiException catch (exc) {
      setState(() => _error = exc.message);
    } catch (exc) {
      setState(() => _error = exc.toString());
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return PopScope(
      canPop: !widget.lockBack,
      child: Scaffold(
        appBar: widget.showAppBar
            ? AppBar(
                title: Text(t('general')),
                backgroundColor: cs.surface,
                foregroundColor: cs.onSurface,
                elevation: 0,
                automaticallyImplyLeading: !widget.lockBack,
              )
            : null,
        backgroundColor: cs.surface,
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 20),
            children: [
              Text(
                '${t('you_are_studying')}...',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1E2A3A),
                ),
              ),
              const SizedBox(height: 8),
              Column(
                children: _languageCodes
                    .map(
                      (code) => _buildLanguageOption(
                        code: code,
                        selected: _target == code,
                        onTap: () => setState(() => _target = code),
                      ),
                    )
                    .toList(),
              ),
              const SizedBox(height: 14),
              Text(
                t('main_language'),
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1E2A3A),
                ),
              ),
              const SizedBox(height: 8),
              Column(
                children: _languageCodes
                    .map(
                      (code) => _buildLanguageOption(
                        code: code,
                        selected: _native == code,
                        onTap: () async {
                          await AppStrings.ensureLanguageLoaded(code);
                          if (!mounted) {
                            return;
                          }
                          setState(() => _native = code);
                        },
                      ),
                    )
                    .toList(),
              ),
              if (_error != null) ...[
                const SizedBox(height: 8),
                Text(
                  _error!,
                  style: TextStyle(color: cs.error),
                ),
              ],
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _saving ? null : _save,
                  style: ElevatedButton.styleFrom(
                    foregroundColor: Colors.white,
                    backgroundColor: cs.primary,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: Text(_saving ? t('saving') : t('confirm')),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLanguageOption({
    required String code,
    required bool selected,
    required VoidCallback onTap,
  }) {
    final cs = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            color: selected
                ? cs.primaryContainer.withValues(alpha: 0.6)
                : cs.surfaceContainerLow,
          ),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  gradient: LinearGradient(
                    colors: [
                      cs.surface,
                      cs.surfaceContainerHighest,
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: cs.shadow.withValues(alpha: 0.07),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Text(
                  _flagFor(code),
                  style: const TextStyle(fontSize: 24),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  '${_labelFor(code)} (${(code)})',
                  style: TextStyle(
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                    color: cs.onSurface,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              AnimatedContainer(
                duration: const Duration(milliseconds: 140),
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: selected ? cs.primary : cs.outline,
                    width: 2,
                  ),
                  color: selected ? cs.primary.withValues(alpha: 0.12) : null,
                ),
                child: selected
                    ? Center(
                        child: Container(
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: cs.primary,
                          ),
                        ),
                      )
                    : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
