import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:provider/provider.dart';
import 'package:lingora_frontend/core/localization/app_strings.dart';
import 'package:lingora_frontend/core/providers/me_provider.dart';
import 'package:lingora_frontend/core/providers/voice_prefs.dart';
import 'package:lingora_frontend/data/repositories/lingora_repository.dart';
import 'package:lingora_frontend/presentation/widgets/common/dictionary_sheet.dart';
import 'package:lingora_frontend/presentation/widgets/common/voice_picker_dialog.dart';

const _ttsLangMap = {
  'en': 'en-US',
  'ja': 'ja-JP',
  'ko': 'ko-KR',
  'zh-Hant': 'zh-TW',
  'fr': 'fr-FR',
  'de': 'de-DE',
  'es': 'es-ES',
};

class StoryReaderScreen extends StatefulWidget {
  const StoryReaderScreen({
    super.key,
    required this.storyId,
    required this.title,
    required this.author,
    required this.content,
    required this.targetLanguage,
    required this.nativeLanguage,
  });

  final int storyId;
  final String title;
  final String author;
  final String content;
  final String targetLanguage;
  final String nativeLanguage;

  @override
  State<StoryReaderScreen> createState() => _StoryReaderScreenState();
}

class _StoryReaderScreenState extends State<StoryReaderScreen> {
  final LingoraRepository _repository = LingoraRepository();
  final FlutterTts _tts = FlutterTts();
  final ScrollController _scrollCtl = ScrollController();
  final List<GlobalKey> _sentenceKeys = [];

  late List<String> _sentences;
  int _currentIdx = 0;
  bool _playing = false;

  String _tNative(String key) => AppStrings.of(widget.nativeLanguage, key);

  @override
  void initState() {
    super.initState();
    _sentences = _splitIntoSentences(widget.content);
    _sentenceKeys
        .addAll(List.generate(_sentences.length, (_) => GlobalKey()));
    _tts.setCompletionHandler(_onTtsComplete);
  }

  bool _disposed = false;

  @override
  void dispose() {
    _disposed = true;
    _tts.setCompletionHandler(() {});
    _tts.stop();
    _scrollCtl.dispose();
    super.dispose();
  }

  List<String> _splitIntoSentences(String content) {
    // Keep paragraphs + split by sentence punctuation (including CJK)
    final text = content.trim();
    if (text.isEmpty) return [];
    final pieces = <String>[];
    final buf = StringBuffer();
    final enders = {'.', '!', '?', '。', '！', '？', '\n'};
    for (var i = 0; i < text.length; i++) {
      final ch = text[i];
      buf.write(ch);
      if (enders.contains(ch)) {
        // Consume any following ending punctuation / newlines together
        while (i + 1 < text.length && enders.contains(text[i + 1])) {
          buf.write(text[i + 1]);
          i++;
        }
        final trimmed = buf.toString().trim();
        if (trimmed.isNotEmpty) pieces.add(trimmed);
        buf.clear();
      }
    }
    final rest = buf.toString().trim();
    if (rest.isNotEmpty) pieces.add(rest);
    return pieces;
  }

  Future<void> _applyVoice() async {
    final prefs = context.read<VoicePrefs>();
    final lang = _ttsLangMap[widget.targetLanguage] ?? 'en-US';
    await _tts.setLanguage(lang);
    await _tts.setSpeechRate(prefs.rate);
    await _tts.setPitch(1.0);
    final name = prefs.voiceName;
    final locale = prefs.voiceLocale ?? lang;
    if (name != null && name.isNotEmpty) {
      try {
        await _tts.setVoice({'name': name, 'locale': locale});
      } catch (_) {}
    }
  }

  Future<void> _speakCurrent() async {
    if (_sentences.isEmpty) return;
    await _applyVoice();
    await _tts.speak(_sentences[_currentIdx]);
  }

  void _onTtsComplete() {
    if (_disposed || !_playing) return;
    if (_currentIdx < _sentences.length - 1) {
      setState(() => _currentIdx++);
      _scrollToCurrent();
      _speakCurrent();
    } else {
      setState(() => _playing = false);
    }
  }

  bool _busy = false;

  Future<void> _togglePlay() async {
    if (_busy) return;
    _busy = true;
    try {
      if (_playing) {
        await _tts.stop();
        if (!mounted) return;
        setState(() => _playing = false);
      } else {
        setState(() => _playing = true);
        await _speakCurrent();
      }
    } finally {
      _busy = false;
    }
  }

  Future<void> _jumpTo(int idx) async {
    if (_busy) return;
    if (idx < 0 || idx >= _sentences.length) return;
    _busy = true;
    try {
      setState(() => _currentIdx = idx);
      _scrollToCurrent();
      if (_playing) {
        await _tts.stop();
        if (_disposed) return;
        await _speakCurrent();
      }
    } finally {
      _busy = false;
    }
  }

  void _scrollToCurrent() {
    final key = _sentenceKeys[_currentIdx];
    final ctx = key.currentContext;
    if (ctx != null) {
      Scrollable.ensureVisible(
        ctx,
        duration: const Duration(milliseconds: 350),
        alignment: 0.3,
        curve: Curves.easeInOut,
      );
    }
  }

  void _onWordTap(String word) {
    final me = context.read<MeController>();
    showDictionarySheet(
      context: context,
      word: word,
      repository: _repository,
      nativeLanguage: widget.nativeLanguage,
      targetLanguage: widget.targetLanguage,
      token: me.token,
      tNative: _tNative,
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final progress = _sentences.isEmpty
        ? 0.0
        : (_currentIdx + 1) / _sentences.length;

    return Scaffold(
      backgroundColor: cs.surface,
      body: SafeArea(
        child: Column(
          children: [
            // Top bar
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 8, 12, 4),
              child: Row(
                children: [
                  IconButton(
                    icon: Icon(Icons.arrow_back_ios_new_rounded,
                        color: cs.onSurface),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.title,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: cs.onSurface,
                          ),
                        ),
                        if (widget.author.isNotEmpty)
                          Text(
                            widget.author,
                            style: TextStyle(
                              fontSize: 12,
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: _tNative('select_voice'),
                    onPressed: () => showVoicePickerDialog(
                      context: context,
                      targetLanguage: widget.targetLanguage,
                      tNative: _tNative,
                    ),
                    icon: Icon(Icons.tune_rounded, color: cs.onSurfaceVariant),
                  ),
                ],
              ),
            ),
            // Body
            Expanded(
              child: SingleChildScrollView(
                controller: _scrollCtl,
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: List.generate(_sentences.length, (i) {
                    final active = i == _currentIdx;
                    return Container(
                      key: _sentenceKeys[i],
                      margin: const EdgeInsets.only(bottom: 6),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 4),
                      decoration: active
                          ? BoxDecoration(
                              color: cs.primaryContainer
                                  .withValues(alpha: 0.35),
                              borderRadius: BorderRadius.circular(6),
                            )
                          : null,
                      child: buildTappableText(
                        text: _sentences[i],
                        textColor: cs.onSurface,
                        onTapWord: _onWordTap,
                        fontSize: 16,
                      ),
                    );
                  }),
                ),
              ),
            ),
            // Bottom controls
            Container(
              decoration: BoxDecoration(
                color: cs.surfaceContainer,
                border: Border(
                  top: BorderSide(color: cs.outlineVariant),
                ),
              ),
              padding: EdgeInsets.only(
                left: 16,
                right: 16,
                top: 8,
                bottom: 8 + MediaQuery.of(context).viewPadding.bottom,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Text(
                        '${(progress * 100).round()}%',
                        style: TextStyle(
                          color: cs.onSurfaceVariant,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: LinearProgressIndicator(
                          value: progress,
                          minHeight: 4,
                          backgroundColor:
                              cs.surfaceContainerHighest,
                          valueColor:
                              AlwaysStoppedAnimation(cs.primary),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconButton(
                        iconSize: 28,
                        onPressed: _currentIdx > 0
                            ? () => _jumpTo(_currentIdx - 1)
                            : null,
                        icon: const Icon(Icons.skip_previous_rounded),
                      ),
                      const SizedBox(width: 12),
                      IconButton(
                        iconSize: 40,
                        onPressed: _togglePlay,
                        icon: Icon(
                          _playing
                              ? Icons.pause_circle_filled_rounded
                              : Icons.play_circle_filled_rounded,
                          color: cs.primary,
                        ),
                      ),
                      const SizedBox(width: 12),
                      IconButton(
                        iconSize: 28,
                        onPressed: _currentIdx < _sentences.length - 1
                            ? () => _jumpTo(_currentIdx + 1)
                            : null,
                        icon: const Icon(Icons.skip_next_rounded),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
