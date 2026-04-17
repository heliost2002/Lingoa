import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:lingora_frontend/core/localization/app_strings.dart';

class FlashcardScreen extends StatefulWidget {
  const FlashcardScreen({
    super.key,
    required this.words,
    required this.nativeLanguage,
  });

  final List<Map<String, dynamic>> words;
  final String nativeLanguage;

  @override
  State<FlashcardScreen> createState() => _FlashcardScreenState();
}

class _FlashcardScreenState extends State<FlashcardScreen>
    with SingleTickerProviderStateMixin {
  final FlutterTts _tts = FlutterTts();
  late List<Map<String, dynamic>> _deck;
  int _currentIndex = 0;
  bool _isFlipped = false;
  int _knownCount = 0;
  bool _completed = false;

  late AnimationController _flipController;
  late Animation<double> _flipAnimation;

  static const _ttsLangMap = {
    'en': 'en-US', 'ja': 'ja-JP', 'ko': 'ko-KR',
    'zh-Hant': 'zh-TW', 'fr': 'fr-FR', 'de': 'de-DE', 'es': 'es-ES',
  };

  String t(String key) => AppStrings.of(widget.nativeLanguage, key);

  @override
  void initState() {
    super.initState();
    _deck = List.from(widget.words)..shuffle();
    _flipController = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );
    _flipAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _flipController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _flipController.dispose();
    _tts.stop();
    super.dispose();
  }

  void _flipCard() {
    if (_isFlipped) {
      _flipController.reverse();
    } else {
      _flipController.forward();
    }
    setState(() => _isFlipped = !_isFlipped);
  }

  void _nextCard({required bool known}) {
    if (known) _knownCount++;

    if (_currentIndex >= _deck.length - 1) {
      setState(() => _completed = true);
      return;
    }

    _flipController.reset();
    setState(() {
      _isFlipped = false;
      _currentIndex++;
    });
  }

  void _restart() {
    _flipController.reset();
    setState(() {
      _deck.shuffle();
      _currentIndex = 0;
      _isFlipped = false;
      _knownCount = 0;
      _completed = false;
    });
  }

  Future<void> _speak(String text, String langCode) async {
    final lang = _ttsLangMap[langCode] ?? 'en-US';
    await _tts.setLanguage(lang);
    await _tts.setSpeechRate(0.5);
    await _tts.setPitch(1.0);
    await _tts.speak(text);
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: cs.surface,
      appBar: AppBar(
        backgroundColor: cs.surface,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded, color: cs.onSurface),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          t('flashcards'),
          style: TextStyle(fontWeight: FontWeight.w700, color: cs.onSurface),
        ),
      ),
      body: SafeArea(
        child: _completed ? _buildCompleted(cs) : _buildCard(cs),
      ),
    );
  }

  Widget _buildCompleted(ColorScheme cs) {
    final pct = _deck.isEmpty ? 0 : (_knownCount * 100 ~/ _deck.length);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.celebration_rounded, size: 64, color: cs.primary),
            const SizedBox(height: 20),
            Text(
              t('cards_completed'),
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: cs.onSurface,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Text(
              '$_knownCount / ${_deck.length} ($pct%)',
              style: TextStyle(fontSize: 18, color: cs.primary),
            ),
            const SizedBox(height: 32),
            FilledButton.icon(
              onPressed: _restart,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Restart'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCard(ColorScheme cs) {
    final word = _deck[_currentIndex];
    final progress = (_currentIndex + 1) / _deck.length;
    final targetLang = word['target_language']?.toString() ?? 'en';

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
          child: Row(
            children: [
              Text(
                '${_currentIndex + 1} / ${_deck.length}',
                style: TextStyle(
                  color: cs.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              Text(
                '$_knownCount ${t('know_it')}',
                style: TextStyle(color: cs.primary, fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 6,
              backgroundColor: cs.surfaceContainerHighest,
              valueColor: AlwaysStoppedAnimation(cs.primary),
            ),
          ),
        ),
        Expanded(
          child: GestureDetector(
            onTap: _flipCard,
            child: AnimatedBuilder2(
              listenable: _flipAnimation,
              builder: (context, child) {
                final angle = _flipAnimation.value * pi;
                final isFront = angle < pi / 2;
                return Transform(
                  alignment: Alignment.center,
                  transform: Matrix4.identity()
                    ..setEntry(3, 2, 0.001)
                    ..rotateY(angle),
                  child: isFront
                      ? _buildFrontFace(cs, word, targetLang)
                      : Transform(
                          alignment: Alignment.center,
                          transform: Matrix4.identity()..rotateY(pi),
                          child: _buildBackFace(cs, word, targetLang),
                        ),
                );
              },
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _nextCard(known: false),
                  icon: const Icon(Icons.close_rounded),
                  label: Text(t('dont_know')),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: cs.error,
                    side: BorderSide(color: cs.error),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: FilledButton.icon(
                  onPressed: () => _nextCard(known: true),
                  icon: const Icon(Icons.check_rounded),
                  label: Text(t('know_it')),
                  style: FilledButton.styleFrom(
                    backgroundColor: cs.primary,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFrontFace(ColorScheme cs, Map<String, dynamic> word, String lang) {
    final w = word['word']?.toString() ?? '';
    final pos = word['part_of_speech']?.toString() ?? '';

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [cs.primaryContainer, cs.surface],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: cs.shadow.withValues(alpha: 0.12),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        children: [
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  w,
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.w800,
                    color: cs.onSurface,
                  ),
                  textAlign: TextAlign.center,
                ),
                if (pos.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Chip(
                    label: Text(pos),
                    labelStyle: TextStyle(fontSize: 13, color: cs.onSecondaryContainer),
                    backgroundColor: cs.secondaryContainer,
                    side: BorderSide.none,
                  ),
                ],
                const SizedBox(height: 16),
                IconButton(
                  onPressed: () => _speak(w, lang),
                  icon: Icon(Icons.volume_up_rounded, size: 28, color: cs.primary),
                ),
              ],
            ),
          ),
          Positioned(
            bottom: 16,
            left: 0,
            right: 0,
            child: Center(
              child: Text(
                'Tap to flip',
                style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBackFace(ColorScheme cs, Map<String, dynamic> word, String lang) {
    final translation = word['translation']?.toString() ?? '';
    final exSentence = word['example_sentence']?.toString() ?? '';
    final exTranslation = word['example_translation']?.toString() ?? '';

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [cs.tertiaryContainer, cs.surface],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: cs.shadow.withValues(alpha: 0.12),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            translation,
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w700,
              color: cs.onSurface,
            ),
            textAlign: TextAlign.center,
          ),
          if (exSentence.isNotEmpty) ...[
            const SizedBox(height: 24),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: cs.surface.withValues(alpha: 0.7),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      GestureDetector(
                        onTap: () => _speak(exSentence, lang),
                        child: Icon(Icons.volume_up_rounded, size: 18, color: cs.primary),
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          exSentence,
                          style: TextStyle(
                            fontSize: 15,
                            color: cs.primary,
                            fontWeight: FontWeight.w500,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ],
                  ),
                  if (exTranslation.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      exTranslation,
                      style: TextStyle(
                        fontSize: 13,
                        color: cs.onSurfaceVariant,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ],
              ),
            ),
          ],
          const SizedBox(height: 16),
          Text(
            'Tap to flip',
            style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

class AnimatedBuilder2 extends AnimatedWidget {
  const AnimatedBuilder2({
    super.key,
    required super.listenable,
    required this.builder,
  });

  final Widget Function(BuildContext context, Widget? child) builder;

  @override
  Widget build(BuildContext context) => builder(context, null);
}
