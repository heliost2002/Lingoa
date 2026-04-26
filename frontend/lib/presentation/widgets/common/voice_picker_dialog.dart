import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:provider/provider.dart';
import 'package:lingora_frontend/core/providers/voice_prefs.dart';

const _ttsLocaleMap = {
  'en': 'en',
  'ja': 'ja',
  'ko': 'ko',
  'zh-Hant': 'zh',
  'fr': 'fr',
  'de': 'de',
  'es': 'es',
};

const _rates = [0.6, 0.8, 1.0, 1.2, 1.5, 2.0];

/// `rate` values are stored in 0.0-2.0 scale (flutter_tts convention).
/// Display label multiplies by 1.0 (so 1.0 == "1X").
Future<void> showVoicePickerDialog({
  required BuildContext context,
  required String targetLanguage,
  required String Function(String) tNative,
}) async {
  final tts = FlutterTts();
  final prefs = context.read<VoicePrefs>();

  List<Map<String, dynamic>> voices = [];
  try {
    final raw = await tts.getVoices;
    if (raw is List) {
      final prefix = _ttsLocaleMap[targetLanguage] ?? targetLanguage;
      for (final v in raw) {
        if (v is Map) {
          final locale = (v['locale'] ?? v['localeID'] ?? '').toString();
          if (locale.toLowerCase().startsWith(prefix.toLowerCase())) {
            voices.add(Map<String, dynamic>.from(v));
          }
        }
      }
    }
  } catch (_) {
    voices = [];
  }

  // Release TTS instance used only to enumerate voices
  try {
    await tts.stop();
  } catch (_) {}

  if (!context.mounted) return;
  await showDialog(
    context: context,
    builder: (ctx) => _VoicePickerDialog(
      voices: voices,
      initialVoice: prefs.voiceName,
      initialRate: prefs.rate,
      targetLanguage: targetLanguage,
      tNative: tNative,
    ),
  );
}

class _VoicePickerDialog extends StatefulWidget {
  const _VoicePickerDialog({
    required this.voices,
    required this.initialVoice,
    required this.initialRate,
    required this.targetLanguage,
    required this.tNative,
  });

  final List<Map<String, dynamic>> voices;
  final String? initialVoice;
  final double initialRate;
  final String targetLanguage;
  final String Function(String) tNative;

  @override
  State<_VoicePickerDialog> createState() => _VoicePickerDialogState();
}

class _VoicePickerDialogState extends State<_VoicePickerDialog> {
  late String? _voiceName;
  late double _rate;

  @override
  void initState() {
    super.initState();
    _voiceName = widget.initialVoice;
    _rate = widget.initialRate;
    // Ensure default voice exists in current list
    if (_voiceName != null &&
        !widget.voices.any((v) => v['name'] == _voiceName)) {
      _voiceName = widget.voices.isNotEmpty
          ? widget.voices.first['name']?.toString()
          : null;
    } else if (_voiceName == null && widget.voices.isNotEmpty) {
      _voiceName = widget.voices.first['name']?.toString();
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final t = widget.tNative;

    return AlertDialog(
      title: Text(t('select_voice')),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              t('available_voices'),
              style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant),
            ),
            const SizedBox(height: 8),
            if (widget.voices.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: cs.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text('Default system voice'),
              )
            else
              DropdownButtonFormField<String>(
                isExpanded: true,
                initialValue: _voiceName,
                items: widget.voices.map((v) {
                  final name = v['name']?.toString() ?? '';
                  final locale = v['locale']?.toString() ?? '';
                  return DropdownMenuItem(
                    value: name,
                    child: Text('$name ($locale)',
                        overflow: TextOverflow.ellipsis),
                  );
                }).toList(),
                onChanged: (val) => setState(() => _voiceName = val),
              ),
            const SizedBox(height: 16),
            Row(
              children: [
                Text('${t('voice_rate')}:',
                    style: TextStyle(color: cs.onSurface)),
                const SizedBox(width: 12),
                Expanded(
                  child: Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: _rates.map((r) {
                      final selected = (r - _rate).abs() < 0.01;
                      final label =
                          r == 1.0 ? '1X' : '${r.toStringAsFixed(1)}X';
                      return ChoiceChip(
                        label: Text(label),
                        selected: selected,
                        onSelected: (_) => setState(() => _rate = r),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      actions: [
        FilledButton(
          onPressed: () async {
            final prefs = context.read<VoicePrefs>();
            final locale = widget.voices.firstWhere(
              (v) => v['name']?.toString() == _voiceName,
              orElse: () => {},
            )['locale']?.toString();
            await prefs.setVoice(name: _voiceName, locale: locale);
            await prefs.setRate(_rate);
            if (context.mounted) Navigator.of(context).pop();
          },
          child: Text(t('continue_label')),
        ),
      ],
    );
  }
}
