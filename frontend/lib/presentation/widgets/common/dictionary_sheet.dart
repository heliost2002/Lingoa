import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:lingora_frontend/data/repositories/lingora_repository.dart';

const _ttsLangMap = {
  'en': 'en-US',
  'ja': 'ja-JP',
  'ko': 'ko-KR',
  'zh-Hant': 'zh-TW',
  'fr': 'fr-FR',
  'de': 'de-DE',
  'es': 'es-ES',
};

const _compoundPrefixes = {
  'in',
  'on',
  'at',
  'to',
  'of',
  'by',
  'up',
  'an',
  'am',
  'im',
  'um',
  'the',
  'der',
  'die',
  'das',
  'den',
  'dem',
  'des',
  'ein',
  'eine',
  'einem',
  'einen',
  'le',
  'la',
  'les',
  'un',
  'une',
  'el',
  'los',
  'las',
  'del',
  'no',
  'の',
  'を',
  'に',
  'は',
  'が',
  'で',
  'と',
  'も',
  'へ',
};

/// Split text into "tappable units" for dictionary lookup.
/// CJK = split by character; Korean = split by whitespace; Latin = whitespace
/// with common articles/prepositions merged into compound units.
List<String> splitWordsForLookup(String text) {
  final cjkPattern = RegExp(r'[一-鿿぀-ゟ゠-ヿ]');
  if (cjkPattern.hasMatch(text)) {
    return text.split('').where((c) => c.trim().isNotEmpty).toList();
  }
  final koreanPattern = RegExp(r'[가-힯]');
  if (koreanPattern.hasMatch(text)) {
    return text.split(RegExp(r'\s+')).where((s) => s.isNotEmpty).toList();
  }
  final raw = text.split(RegExp(r'\s+')).where((s) => s.isNotEmpty).toList();
  final result = <String>[];
  for (var i = 0; i < raw.length; i++) {
    if (_compoundPrefixes.contains(raw[i].toLowerCase()) &&
        i + 1 < raw.length) {
      result.add('${raw[i]} ${raw[i + 1]}');
      i++;
    } else {
      result.add(raw[i]);
    }
  }
  return result;
}

/// Render `text` as Wrap of tappable words, each opening Dictionary on tap.
Widget buildTappableText({
  required String text,
  required Color textColor,
  required void Function(String word) onTapWord,
  double fontSize = 15,
  double height = 1.45,
}) {
  final words = splitWordsForLookup(text);
  final cjkOrKoreanPattern = RegExp(r'[一-鿿぀-ゟ゠-ヿ가-힯]');
  final isCjkOrKorean = cjkOrKoreanPattern.hasMatch(text);

  final tappablePattern = RegExp(r'[一-鿿぀-ゟ゠-ヿ가-힯A-Za-z0-9]+');
  final tappableStyle = TextStyle(
    color: textColor,
    fontSize: fontSize,
    height: height,
    decoration: TextDecoration.underline,
    decorationColor: textColor.withValues(alpha: 0.3),
    decorationStyle: TextDecorationStyle.dotted,
  );
  final plainStyle = TextStyle(
    color: textColor,
    fontSize: fontSize,
    height: height,
  );

  final children = <Widget>[];
  for (var i = 0; i < words.length; i++) {
    final token = words[i];
    if (token.trim().isEmpty) continue;

    var cursor = 0;
    var hadTappable = false;
    for (final match in tappablePattern.allMatches(token)) {
      hadTappable = true;
      if (match.start > cursor) {
        children.add(
          Text(token.substring(cursor, match.start), style: plainStyle),
        );
      }
      final tappableText = match.group(0)!.trim();
      if (tappableText.isNotEmpty) {
        children.add(
          GestureDetector(
            onTap: () => onTapWord(tappableText),
            child: Text(match.group(0)!, style: tappableStyle),
          ),
        );
      } else {
        children.add(Text(match.group(0)!, style: plainStyle));
      }
      cursor = match.end;
    }

    if (hadTappable) {
      if (cursor < token.length) {
        children.add(Text(token.substring(cursor), style: plainStyle));
      }
    } else {
      children.add(Text(token, style: plainStyle));
    }

    if (!isCjkOrKorean && i < words.length - 1) {
      children.add(Text(' ', style: plainStyle));
    }
  }
  return Wrap(children: children);
}

/// Open the shared Dictionary bottom sheet.
Future<void> showDictionarySheet({
  required BuildContext context,
  required String word,
  required LingoraRepository repository,
  required String nativeLanguage,
  required String targetLanguage,
  required String? token,
  required String Function(String) tNative,
  bool initiallySaved = false,
  int? savedWordId,
}) {
  if (word.trim().isEmpty) return Future.value();
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    builder: (ctx) => DictionarySheet(
      word: word.trim(),
      repository: repository,
      nativeLanguage: nativeLanguage,
      targetLanguage: targetLanguage,
      token: token,
      tNative: tNative,
      initiallySaved: initiallySaved,
      savedWordId: savedWordId,
    ),
  );
}

class DictionarySheet extends StatefulWidget {
  const DictionarySheet({
    super.key,
    required this.word,
    required this.repository,
    required this.nativeLanguage,
    required this.targetLanguage,
    required this.token,
    required this.tNative,
    this.initiallySaved = false,
    this.savedWordId,
  });

  final String word;
  final LingoraRepository repository;
  final String nativeLanguage;
  final String targetLanguage;
  final String? token;
  final String Function(String) tNative;
  final bool initiallySaved;
  final int? savedWordId;

  @override
  State<DictionarySheet> createState() => _DictionarySheetState();
}

class _DictionarySheetState extends State<DictionarySheet> {
  final FlutterTts _tts = FlutterTts();
  bool _loading = true;
  String _translation = '';
  String _pos = '';
  List<Map<String, String>> _examples = [];
  String? _error;
  bool _saved = false;
  int? _savedWordId;

  Future<void> _speak(String text) async {
    final lang = _ttsLangMap[widget.targetLanguage] ?? 'en-US';
    await _tts.setLanguage(lang);
    await _tts.setSpeechRate(0.5);
    await _tts.setPitch(1.0);
    await _tts.speak(text);
  }

  Future<void> _saveWord() async {
    if (_saved) return;
    try {
      final saved = await widget.repository.saveWord(
        word: widget.word,
        translation: _translation,
        partOfSpeech: _pos,
        exampleSentence: _examples.isNotEmpty ? _examples[0]['sentence'] : null,
        exampleTranslation:
            _examples.isNotEmpty ? _examples[0]['translation'] : null,
        targetLanguage: widget.targetLanguage,
        nativeLanguage: widget.nativeLanguage,
        token: widget.token,
      );
      if (!mounted) return;
      final id = saved['id'];
      setState(() {
        _saved = true;
        if (id is int) {
          _savedWordId = id;
        } else if (id != null) {
          _savedWordId = int.tryParse(id.toString());
        }
      });
    } catch (_) {}
  }

  Future<void> _removeWord() async {
    final id = _savedWordId;
    if (!_saved || id == null) return;
    try {
      await widget.repository.deleteWord(id: id, token: widget.token);
      if (mounted) {
        setState(() {
          _saved = false;
          _savedWordId = null;
        });
      }
    } catch (_) {}
  }

  Future<void> _toggleSaved() async {
    if (_saved) {
      await _removeWord();
    } else {
      await _saveWord();
    }
  }

  @override
  void initState() {
    super.initState();
    _saved = widget.initiallySaved;
    _savedWordId = widget.savedWordId;
    _load();
  }

  @override
  void dispose() {
    _tts.stop();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final data = await widget.repository.translateVocab(
        text: widget.word,
        nativeLanguage: widget.nativeLanguage,
        targetLanguage: widget.targetLanguage,
        token: widget.token,
      );
      if (!mounted) return;
      final rawExamples = data['examples'] as List<dynamic>? ?? [];
      setState(() {
        _translation = data['translation']?.toString() ?? '';
        _pos = data['part_of_speech']?.toString() ?? '';
        _examples = rawExamples
            .map((e) => {
                  'sentence': (e['sentence'] ?? '').toString(),
                  'translation': (e['translation'] ?? '').toString(),
                })
            .toList();
        _loading = false;
      });
    } on ApiException catch (e) {
      if (mounted) {
        setState(() {
          _error = e.message;
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = '$e';
          _loading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final t = widget.tNative;

    if (_loading) {
      return Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              widget.word,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: cs.onSurface,
              ),
            ),
            const SizedBox(height: 20),
            const CircularProgressIndicator(),
            const SizedBox(height: 20),
          ],
        ),
      );
    }

    if (_error != null) {
      return Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Error: $_error', style: TextStyle(color: cs.error)),
            const SizedBox(height: 16),
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: cs.outlineVariant,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Icon(Icons.menu_book_rounded, size: 20, color: cs.primary),
              const SizedBox(width: 8),
              Text(
                t('dictionary'),
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: cs.onSurface,
                ),
              ),
            ],
          ),
          const Divider(height: 20),
          Row(
            children: [
              Expanded(
                child: Text(
                  widget.word,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: cs.onSurface,
                  ),
                ),
              ),
              IconButton(
                onPressed: _toggleSaved,
                icon: Icon(
                  _saved ? Icons.bookmark_rounded : Icons.bookmark_add_outlined,
                  size: 22,
                  color: _saved ? cs.primary : cs.onSurfaceVariant,
                ),
                visualDensity: VisualDensity.compact,
              ),
              IconButton(
                onPressed: () => _speak(widget.word),
                icon:
                    Icon(Icons.volume_up_rounded, size: 22, color: cs.primary),
                visualDensity: VisualDensity.compact,
              ),
            ],
          ),
          if (_pos.isNotEmpty) ...[
            const SizedBox(height: 4),
            Chip(
              label: Text(_pos),
              labelStyle:
                  TextStyle(fontSize: 12, color: cs.onSecondaryContainer),
              backgroundColor: cs.secondaryContainer,
              side: BorderSide.none,
              visualDensity: VisualDensity.compact,
            ),
          ],
          const SizedBox(height: 12),
          Text(
            t('definition'),
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: cs.onSurface,
              decoration: TextDecoration.underline,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            _translation,
            style: TextStyle(fontSize: 15, color: cs.onSurface),
          ),
          if (_examples.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text(
              t('examples'),
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: cs.onSurface,
                decoration: TextDecoration.underline,
              ),
            ),
            const SizedBox(height: 8),
            ..._examples.map(
              (ex) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        GestureDetector(
                          onTap: () => _speak(ex['sentence'] ?? ''),
                          child: Padding(
                            padding: const EdgeInsets.only(top: 2, right: 6),
                            child: Icon(Icons.volume_up_rounded,
                                size: 16, color: cs.primary),
                          ),
                        ),
                        Expanded(
                          child: Text(
                            ex['sentence'] ?? '',
                            style: TextStyle(
                              fontSize: 14,
                              color: cs.primary,
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                    Padding(
                      padding: const EdgeInsets.only(left: 22),
                      child: Text(
                        ex['translation'] ?? '',
                        style: TextStyle(
                          fontSize: 13,
                          color: cs.onSurfaceVariant,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}
