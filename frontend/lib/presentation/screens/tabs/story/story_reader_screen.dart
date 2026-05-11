import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:provider/provider.dart';
import 'package:lingora_frontend/core/localization/app_strings.dart';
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
    required this.token,
  });

  final int storyId;
  final String title;
  final String author;
  final String content;
  final String targetLanguage;
  final String nativeLanguage;
  final String? token;

  @override
  State<StoryReaderScreen> createState() => _StoryReaderScreenState();
}

class _StoryReaderScreenState extends State<StoryReaderScreen> {
  final LingoraRepository _repository = LingoraRepository();
  final FlutterTts _tts = FlutterTts();
  final ScrollController _scrollCtl = ScrollController();
  final List<GlobalKey> _sentenceKeys = [];

  late List<_StorySentence> _sentences;
  int _currentIdx = 0;
  bool _playing = false;
  List<String> _pendingVocabTokens = [];

  static final _cjkOrJapanese = RegExp(r'[぀-ヿ一-鿿豈-﫿가-힯]');

  void _onWordTapVocab(String word) {
    final isCjk = _cjkOrJapanese.hasMatch(word);
    if (_pendingVocabTokens.isEmpty) {
      setState(() => _pendingVocabTokens = [word]);
      return;
    }
    if (_pendingVocabTokens.last == word) {
      if (isCjk && _pendingVocabTokens.length >= 2) {
        final phrase = _pendingVocabTokens.join('');
        setState(() => _pendingVocabTokens = []);
        _onWordTap(phrase);
      } else {
        setState(() => _pendingVocabTokens = []);
      }
      return;
    }
    if (isCjk) {
      setState(() => _pendingVocabTokens = [..._pendingVocabTokens, word]);
    } else {
      final phrase = [..._pendingVocabTokens, word].join(' ');
      setState(() => _pendingVocabTokens = []);
      _onWordTap(phrase);
    }
  }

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

  List<_StorySentence> _splitIntoSentences(String content) {
    // Keep paragraphs + split by sentence punctuation (including CJK)
    final text = content.trim();
    if (text.isEmpty) return [];
    final pieces = <_StorySentence>[];
    final buf = StringBuffer();
    final enders = {'.', '!', '?', '。', '！', '？', '\n'};
    for (var i = 0; i < text.length; i++) {
      final ch = text[i];
      buf.write(ch);
      if (enders.contains(ch)) {
        while (i + 1 < text.length && enders.contains(text[i + 1])) {
          buf.write(text[i + 1]);
          i++;
        }
        final trimmed = buf.toString().trim();
        if (trimmed.isNotEmpty) pieces.add(_StorySentence(text: trimmed));
        buf.clear();
      }
    }
    final rest = buf.toString().trim();
    if (rest.isNotEmpty) pieces.add(_StorySentence(text: rest));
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
    await _tts.speak(_sentences[_currentIdx].text);
  }

  Future<void> _speakOne(String text) async {
    await _tts.stop();
    await _applyVoice();
    await _tts.speak(text);
  }

  Future<void> _translateSentence(int i) async {
    if (i < 0 || i >= _sentences.length) return;
    final s = _sentences[i];
    if (s.translating || (s.translation != null && s.translation!.isNotEmpty)) {
      return;
    }
    setState(() => s.translating = true);
    try {
      final data = await _repository.translateSentence(
        text: s.text,
        nativeLanguage: widget.nativeLanguage,
        targetLanguage: widget.targetLanguage,
        token: widget.token,
      );
      if (!mounted) return;
      setState(() {
        s.translation = data['translation']?.toString() ?? '';
        s.phonetic = data['phonetic']?.toString() ?? '';
        s.translating = false;
      });
    } catch (e) {
      if (mounted) {
        setState(() => s.translating = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString())),
        );
      }
    }
  }

  void _onTtsComplete() {
    if (_disposed || !_playing) return;
    if (_currentIdx < _sentences.length - 1) {
      setState(() => _currentIdx++);
      _scrollToCurrent();
      Future.microtask(() {
        if (!_disposed && _playing) _speakCurrent();
      });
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
    showDictionarySheet(
      context: context,
      word: word,
      repository: _repository,
      nativeLanguage: widget.nativeLanguage,
      targetLanguage: widget.targetLanguage,
      token: widget.token,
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
                    final s = _sentences[i];
                    return Container(
                      key: _sentenceKeys[i],
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 6),
                      decoration: active
                          ? BoxDecoration(
                              color: cs.primaryContainer
                                  .withValues(alpha: 0.35),
                              borderRadius: BorderRadius.circular(6),
                            )
                          : null,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          buildTappableText(
                            text: s.text,
                            textColor: cs.onSurface,
                            onTapWord: _onWordTapVocab,
                            fontSize: 16,
                            pendingTokens: _pendingVocabTokens,
                            pendingColor: cs.primary,
                          ),
                          if (s.phonetic != null && s.phonetic!.isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Text(
                              s.phonetic!,
                              style: TextStyle(
                                fontSize: 13,
                                color: cs.onSurfaceVariant,
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                          ],
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              GestureDetector(
                                onTap: () => _speakOne(s.text),
                                child: Icon(
                                  Icons.volume_up_rounded,
                                  size: 18,
                                  color: cs.onSurfaceVariant,
                                ),
                              ),
                              const Spacer(),
                              GestureDetector(
                                onTap: s.translating
                                    ? null
                                    : () => _translateSentence(i),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.g_translate_rounded,
                                      size: 14,
                                      color: cs.primary,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      s.translating
                                          ? _tNative('translating')
                                          : _tNative('translate_sentence'),
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: cs.primary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          if (s.translation != null &&
                              s.translation!.isNotEmpty) ...[
                            const SizedBox(height: 6),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: cs.surfaceContainerHighest
                                    .withValues(alpha: 0.6),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                s.translation!,
                                style: TextStyle(
                                  fontSize: 13,
                                  color: cs.onSurfaceVariant,
                                  height: 1.4,
                                ),
                              ),
                            ),
                          ],
                        ],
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

class _StorySentence {
  _StorySentence({required this.text});

  final String text;
  String? translation;
  String? phonetic;
  bool translating = false;
}
