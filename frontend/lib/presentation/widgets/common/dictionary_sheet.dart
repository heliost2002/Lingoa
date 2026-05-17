import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:lingora_frontend/data/repositories/lingora_repository.dart';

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

/// Render `text` as selectable text that allows multi-word lookup.
Widget buildTappableText({
  required String text,
  required Color textColor,
  required void Function(String word) onTapWord,
  double fontSize = 15,
  double height = 1.45,
}) {
  return _SelectableTextWrapper(
    text: text,
    textColor: textColor,
    fontSize: fontSize,
    height: height,
    onTapWord: onTapWord,
  );
}

class _SelectableTextWrapper extends StatefulWidget {
  const _SelectableTextWrapper({
    required this.text,
    required this.textColor,
    required this.fontSize,
    required this.height,
    required this.onTapWord,
  });

  final String text;
  final Color textColor;
  final double fontSize;
  final double height;
  final Function(String) onTapWord;

  @override
  State<_SelectableTextWrapper> createState() => _SelectableTextWrapperState();
}

class _SelectableTextWrapperState extends State<_SelectableTextWrapper> {
  late TextEditingController _controller;
  late FocusNode _focusNode;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.text);
    _focusNode = FocusNode();
    _controller.addListener(_onSelectionChanged);
  }

  @override
  void dispose() {
    _controller.removeListener(_onSelectionChanged);
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _onSelectionChanged() {
    setState(() {
      // Rebuild to show/hide button based on selection
    });
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final hasSelection = _controller.selection.start < _controller.selection.end;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        TextField(
          controller: _controller,
          focusNode: _focusNode,
          readOnly: true,
          maxLines: null,
          expands: false,
          style: TextStyle(
            color: widget.textColor,
            fontSize: widget.fontSize,
            height: widget.height,
          ),
          decoration: const InputDecoration(
            border: InputBorder.none,
            contentPadding: EdgeInsets.zero,
            isDense: true,
          ),
          enableInteractiveSelection: true,
        ),
        if (hasSelection)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _lookupSelection,
                icon: const Icon(Icons.search),
                label: const Text('Look up selected'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: cs.primary,
                  foregroundColor: cs.onPrimary,
                ),
              ),
            ),
          ),
      ],
    );
  }

  void _lookupSelection() {
    final selection = _controller.selection;
    if (selection.start < selection.end) {
      final selectedText = widget.text.substring(selection.start, selection.end).trim();
      if (selectedText.isNotEmpty) {
        widget.onTapWord(selectedText);
      }
    }
  }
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
                    Text(
                      ex['translation'] ?? '',
                      style: TextStyle(
                        fontSize: 13,
                        color: cs.onSurfaceVariant,
                        height: 1.4,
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
