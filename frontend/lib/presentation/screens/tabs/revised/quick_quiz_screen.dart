import 'dart:math';

import 'package:flutter/material.dart';
import 'package:lingora_frontend/core/localization/app_strings.dart';

class QuickQuizScreen extends StatefulWidget {
  const QuickQuizScreen({
    super.key,
    required this.words,
    required this.nativeLanguage,
  });

  final List<Map<String, dynamic>> words;
  final String nativeLanguage;

  @override
  State<QuickQuizScreen> createState() => _QuickQuizScreenState();
}

class _QuickQuizScreenState extends State<QuickQuizScreen>
    with TickerProviderStateMixin {
  static const int _questionsPerQuiz = 10;

  late final AnimationController _animationController;
  late final Animation<double> _scaleAnimation;

  late final List<Map<String, dynamic>> _pool;
  late List<Map<String, dynamic>> _questions;

  int _currentIndex = 0;
  int _score = 0;
  List<String> _options = [];
  String? _selectedAnswer;
  bool _hasAnswered = false;
  bool _isCorrect = false;

  String t(String key) => AppStrings.of(widget.nativeLanguage, key);

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 260),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.12).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOutBack),
    );

    _pool = widget.words
        .where((w) {
          final word = w['word']?.toString().trim() ?? '';
          final translation = w['translation']?.toString().trim() ?? '';
          return word.isNotEmpty && translation.isNotEmpty;
        })
        .map((w) => Map<String, dynamic>.from(w))
        .toList();

    _startQuiz();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _startQuiz() {
    _questions = List.from(_pool)..shuffle(Random());
    if (_questions.length > _questionsPerQuiz) {
      _questions = _questions.take(_questionsPerQuiz).toList();
    }
    _currentIndex = 0;
    _score = 0;
    _selectedAnswer = null;
    _hasAnswered = false;
    _isCorrect = false;
    _generateOptions();
    setState(() {});
  }

  String _wordAt(int index) => _questions[index]['word']?.toString() ?? '';

  String _translationAt(int index) =>
      _questions[index]['translation']?.toString() ?? '';

  void _generateOptions() {
    if (_questions.isEmpty || _currentIndex >= _questions.length) {
      _options = [];
      return;
    }

    final correct = _translationAt(_currentIndex);
    final wrong = _pool
        .where((w) => w['id'] != _questions[_currentIndex]['id'])
        .map((w) => w['translation']?.toString() ?? '')
        .where((s) => s.trim().isNotEmpty && s != correct)
        .toSet()
        .toList()
      ..shuffle(Random());

    _options = <String>{correct, ...wrong.take(3)}.toList()..shuffle(Random());
  }

  void _selectAnswer(String answer) {
    if (_hasAnswered) return;
    final correct = _translationAt(_currentIndex);
    setState(() {
      _selectedAnswer = answer;
      _hasAnswered = true;
      _isCorrect = answer == correct;
      if (_isCorrect) {
        _score++;
        _animationController.forward().then((_) {
          if (mounted) _animationController.reverse();
        });
      }
    });
  }

  void _nextQuestion() {
    if (_currentIndex < _questions.length - 1) {
      setState(() {
        _currentIndex++;
        _selectedAnswer = null;
        _hasAnswered = false;
        _isCorrect = false;
      });
      _generateOptions();
      return;
    }
    _showResult();
  }

  void _showResult() {
    final cs = Theme.of(context).colorScheme;
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          title: Text(
            t('quiz_finish'),
            style: Theme.of(context).textTheme.titleMedium,
          ),
          content: Text(
            '${t('quiz_score')}: $_score / ${_questions.length}',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                Navigator.of(this.context).pop();
              },
              child: Text(t('back')),
            ),
            FilledButton(
              onPressed: () {
                Navigator.of(context).pop();
                _startQuiz();
              },
              style: FilledButton.styleFrom(backgroundColor: cs.primary),
              child: Text(t('quiz_retry')),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    if (_pool.length < 2 || _questions.isEmpty) {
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
            t('quick_answer'),
            style: TextStyle(fontWeight: FontWeight.w700, color: cs.onSurface),
          ),
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Text(
              t('quiz_not_enough_words'),
              style: TextStyle(color: cs.onSurfaceVariant),
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
    }

    final progress = (_currentIndex + 1) / _questions.length;
    final word = _wordAt(_currentIndex);
    final correct = _translationAt(_currentIndex);
    final dividerColor = cs.outlineVariant.withValues(alpha: 0.55);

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
          t('quick_answer'),
          style: TextStyle(fontWeight: FontWeight.w700, color: cs.onSurface),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    '${_currentIndex + 1} / ${_questions.length}',
                    style: TextStyle(
                      color: cs.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '${t('quiz_score')}: $_score',
                    style: TextStyle(
                      color: cs.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (_hasAnswered) ...[
                    const SizedBox(width: 10),
                    AnimatedBuilder(
                      animation: _scaleAnimation,
                      builder: (context, child) {
                        return Transform.scale(
                          scale: _isCorrect ? _scaleAnimation.value : 1.0,
                          child: Icon(
                            _isCorrect
                                ? Icons.check_circle_rounded
                                : Icons.cancel_rounded,
                            color: _isCorrect ? cs.primary : cs.error,
                            size: 22,
                          ),
                        );
                      },
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 6,
                  backgroundColor: cs.surfaceContainerHighest,
                  valueColor: AlwaysStoppedAnimation(cs.primary),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                t('quiz_select_translation'),
                style: TextStyle(
                  color: cs.onSurfaceVariant,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: cs.surfaceContainerHighest.withValues(alpha: 0.55),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: dividerColor),
                ),
                child: Text(
                  word,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: cs.primary,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 18),
              Expanded(
                child: Column(
                  children: [
                    Divider(height: 1, color: dividerColor),
                    Expanded(
                      child: ListView.builder(
                        itemCount: _options.length,
                        itemBuilder: (context, index) {
                          final option = _options[index];
                          final isCorrect = option == correct;
                          final isSelected = option == _selectedAnswer;

                          Color bg = Colors.transparent;
                          Color fg = cs.onSurface;
                          IconData? trailing;

                          if (_hasAnswered) {
                            if (isCorrect) {
                              bg = cs.primaryContainer;
                              fg = cs.onPrimaryContainer;
                              trailing = Icons.check_rounded;
                            } else if (isSelected) {
                              bg = cs.errorContainer;
                              fg = cs.onErrorContainer;
                              trailing = Icons.close_rounded;
                            } else {
                              fg = cs.onSurfaceVariant;
                            }
                          } else {
                            fg = cs.onSurface;
                          }

                          return InkWell(
                            onTap: () => _selectAnswer(option),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                vertical: 12,
                                horizontal: 8,
                              ),
                              decoration: BoxDecoration(
                                color: bg,
                                border: Border(
                                  bottom: BorderSide(color: dividerColor),
                                ),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      option,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        color: fg,
                                      ),
                                    ),
                                  ),
                                  if (trailing != null)
                                    Icon(trailing, color: fg, size: 18)
                                  else
                                    Icon(
                                      Icons.chevron_right_rounded,
                                      color: cs.onSurfaceVariant,
                                    ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
              if (_hasAnswered) ...[
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _nextQuestion,
                    child: Text(
                      _currentIndex < _questions.length - 1
                          ? t('quiz_next')
                          : t('quiz_finish'),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
