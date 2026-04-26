import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:provider/provider.dart';
import 'package:lingora_frontend/core/localization/app_strings.dart';
import 'package:lingora_frontend/core/providers/me_provider.dart';
import 'package:lingora_frontend/data/repositories/lingora_repository.dart';
import 'package:lingora_frontend/presentation/widgets/common/dictionary_sheet.dart';

class StoryReaderScreen extends StatefulWidget {
  const StoryReaderScreen({
    super.key,
    required this.sessionId,
    required this.title,
    required this.nativeLanguage,
    required this.targetLanguage,
    required this.genreColors,
    this.initialScene,
    this.setting,
    this.resume = false,
  });

  final int sessionId;
  final String title;
  final String nativeLanguage;
  final String targetLanguage;
  final List<Color> genreColors;
  final Map<String, dynamic>? initialScene;
  final String? setting;
  final bool resume;

  @override
  State<StoryReaderScreen> createState() => _StoryReaderScreenState();
}

class _StoryReaderScreenState extends State<StoryReaderScreen> {
  final LingoraRepository _repository = LingoraRepository();
  final FlutterTts _tts = FlutterTts();
  final TextEditingController _freeText = TextEditingController();

  String _character = '';
  String _dialogue = '';
  List<String> _choices = [];
  bool _isEnding = false;
  bool _loading = false;
  String? _setting;

  static const _ttsLangMap = {
    'en': 'en-US',
    'ja': 'ja-JP',
    'ko': 'ko-KR',
    'zh-Hant': 'zh-TW',
    'fr': 'fr-FR',
    'de': 'de-DE',
    'es': 'es-ES',
  };

  String _tNative(String key) => AppStrings.of(widget.nativeLanguage, key);

  @override
  void initState() {
    super.initState();
    _setting = widget.setting;
    if (widget.initialScene != null) {
      final scene = widget.initialScene!;
      _character = scene['character']?.toString() ?? '';
      _dialogue = scene['dialogue']?.toString() ?? '';
      _choices = ((scene['choices'] as List?) ?? [])
          .map((e) => e.toString())
          .toList();
      _isEnding = scene['is_ending'] == true;
    } else if (widget.resume) {
      _loadLastScene();
    }
  }

  @override
  void dispose() {
    _tts.stop();
    _freeText.dispose();
    super.dispose();
  }

  Future<void> _loadLastScene() async {
    final me = context.read<MeController>();
    setState(() => _loading = true);
    try {
      final rows = await _repository.getChatHistory(
        scopeKey: 'story:${widget.sessionId}',
        token: me.token,
      );
      if (rows.isEmpty) return;
      final last = rows.last as Map;
      if (last['role'] == 'assistant') {
        final text = last['content']?.toString() ?? '';
        final parts = text.split(':');
        if (parts.length > 1) {
          _character = parts.first.trim();
          _dialogue = parts.sublist(1).join(':').trim();
        } else {
          _character = '';
          _dialogue = text;
        }
      }
      if (mounted) setState(() {});
    } catch (_) {}
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _speak(String text) async {
    final lang = _ttsLangMap[widget.targetLanguage] ?? 'en-US';
    await _tts.setLanguage(lang);
    await _tts.setSpeechRate(0.5);
    await _tts.setPitch(1.0);
    await _tts.speak(text);
  }

  Future<void> _step({int? choiceIndex, String? freeText}) async {
    if (_loading || _isEnding) return;
    final me = context.read<MeController>();
    setState(() => _loading = true);
    try {
      final data = await _repository.stepStory(
        sessionId: widget.sessionId,
        choiceIndex: choiceIndex,
        freeText: freeText,
        token: me.token,
      );
      if (!mounted) return;
      setState(() {
        _character = data['character']?.toString() ?? '';
        _dialogue = data['dialogue']?.toString() ?? '';
        _choices = ((data['choices'] as List?) ?? [])
            .map((e) => e.toString())
            .toList();
        _isEnding = data['is_ending'] == true;
        _loading = false;
      });
      _freeText.clear();
    } catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('$e')));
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
    final dialogueColor = cs.onSurface;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: widget.genreColors,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Top bar
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back_ios_new_rounded,
                          color: Colors.white),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                    Expanded(
                      child: Text(
                        widget.title,
                        textAlign: TextAlign.center,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                        ),
                      ),
                    ),
                    const SizedBox(width: 48),
                  ],
                ),
              ),
              // Setting banner
              if (_setting != null && _setting!.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
                  child: Text(
                    _setting!,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.9),
                      fontStyle: FontStyle.italic,
                      fontSize: 13,
                    ),
                  ),
                ),
              // Character portrait
              Expanded(
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 120,
                        height: 120,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withValues(alpha: 0.18),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.35),
                            width: 3,
                          ),
                        ),
                        child: const Center(
                          child: Icon(Icons.person_rounded,
                              color: Colors.white, size: 72),
                        ),
                      ),
                      const SizedBox(height: 12),
                      if (_character.isNotEmpty)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.35),
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: Text(
                            _character,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 15,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              // Dialogue + choices container
              Container(
                decoration: BoxDecoration(
                  color: cs.surface,
                  borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(24)),
                ),
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    18,
                    18,
                    18,
                    18 + MediaQuery.of(context).padding.bottom,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          GestureDetector(
                            onTap: () => _speak(_dialogue),
                            child: Icon(Icons.volume_up_rounded,
                                size: 22, color: cs.primary),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _loading && _dialogue.isEmpty
                                ? const Padding(
                                    padding: EdgeInsets.symmetric(vertical: 8),
                                    child: LinearProgressIndicator(
                                        minHeight: 3),
                                  )
                                : buildTappableText(
                                    text: _dialogue,
                                    textColor: dialogueColor,
                                    onTapWord: _onWordTap,
                                    fontSize: 16,
                                  ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      if (_isEnding)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          decoration: BoxDecoration(
                            color: cs.primaryContainer,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            _tNative('story_ending'),
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: cs.onPrimaryContainer,
                            ),
                          ),
                        )
                      else ...[
                        ..._choices.asMap().entries.map(
                              (entry) => Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: SizedBox(
                                  width: double.infinity,
                                  child: OutlinedButton(
                                    onPressed: _loading
                                        ? null
                                        : () =>
                                            _step(choiceIndex: entry.key),
                                    style: OutlinedButton.styleFrom(
                                      padding: const EdgeInsets.symmetric(
                                          vertical: 12, horizontal: 14),
                                      side: BorderSide(color: cs.primary),
                                      shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(12),
                                      ),
                                      alignment: Alignment.centerLeft,
                                    ),
                                    child: Text(
                                      '${entry.key + 1}. ${entry.value}',
                                      style: TextStyle(
                                        color: cs.onSurface,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _freeText,
                                enabled: !_loading,
                                decoration: InputDecoration(
                                  hintText: _tNative('story_action_hint'),
                                  isDense: true,
                                  filled: true,
                                  fillColor: cs.surfaceContainerHighest
                                      .withValues(alpha: 0.6),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
                                    borderSide: BorderSide.none,
                                  ),
                                  contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 12, vertical: 10),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            IconButton.filled(
                              onPressed: _loading
                                  ? null
                                  : () {
                                      final t = _freeText.text.trim();
                                      if (t.isNotEmpty) {
                                        _step(freeText: t);
                                      }
                                    },
                              icon: const Icon(Icons.send_rounded, size: 18),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
