import 'package:flutter/material.dart';
import 'package:lingora_frontend/core/localization/app_strings.dart';
import 'package:lingora_frontend/data/repositories/lingora_repository.dart';

class LanguageSelectionPage extends StatefulWidget {
  const LanguageSelectionPage({
    super.key,
    required this.token,
    required this.displayLanguage,
    required this.initialNative,
    required this.initialTarget,
  });

  final String? token;
  final String displayLanguage;
  final String? initialNative;
  final String? initialTarget;

  @override
  State<LanguageSelectionPage> createState() => _LanguageSelectionPageState();
}

class _LanguageSelectionPageState extends State<LanguageSelectionPage> {
  final LingoraRepository _repository = LingoraRepository();

  String? _native;
  String? _target;
  bool _saving = false;
  String? _error;

  String t(String key) => AppStrings.of(widget.displayLanguage, key);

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
        Navigator.of(context).pop(_native);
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
    return Scaffold(
      appBar: AppBar(
        title: Text(t('general')),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF1E2A3A),
        elevation: 0,
      ),
      backgroundColor: Colors.white,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 20),
          children: [
            Text(
              t('you_are_studying'),
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: Color(0xFF1E2A3A),
              ),
            ),
            const SizedBox(height: 8),
            RadioGroup<String>(
              groupValue: _target,
              onChanged: (v) => setState(() => _target = v),
              child: Column(
                children: _languageCodes
                    .map(
                      (code) => RadioListTile<String>(
                        value: code,
                        activeColor: const Color(0xFF2F66EE),
                        title: Text(_labelFor(code)),
                        contentPadding: EdgeInsets.zero,
                      ),
                    )
                    .toList(),
              ),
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
            RadioGroup<String>(
              groupValue: _native,
              onChanged: (v) => setState(() => _native = v),
              child: Column(
                children: _languageCodes
                    .map(
                      (code) => RadioListTile<String>(
                        value: code,
                        activeColor: const Color(0xFF2F66EE),
                        title: Text(_labelFor(code)),
                        contentPadding: EdgeInsets.zero,
                      ),
                    )
                    .toList(),
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: 8),
              Text(
                _error!,
                style: const TextStyle(color: Color(0xFFE04A4A)),
              ),
            ],
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _saving ? null : _save,
                style: ElevatedButton.styleFrom(
                  foregroundColor: Colors.white,
                  backgroundColor: const Color(0xFF2F66EE),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: Text(_saving ? t('saving') : t('confirm')),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
