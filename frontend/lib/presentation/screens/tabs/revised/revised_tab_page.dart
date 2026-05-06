import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lingora_frontend/core/localization/app_strings.dart';
import 'package:lingora_frontend/core/providers/me_provider.dart';
import 'package:lingora_frontend/data/repositories/lingora_repository.dart';
import 'package:lingora_frontend/presentation/screens/tabs/revised/flashcard_screen.dart';
import 'package:lingora_frontend/presentation/screens/tabs/revised/quick_quiz_screen.dart';
import 'package:lingora_frontend/presentation/widgets/common/dictionary_sheet.dart';

class RevisedTabPage extends StatefulWidget {
  const RevisedTabPage({
    super.key,
    required this.nativeLanguage,
    this.isActive = false,
  });

  final String nativeLanguage;
  final bool isActive;

  @override
  State<RevisedTabPage> createState() => _RevisedTabPageState();
}

class _RevisedTabPageState extends State<RevisedTabPage> {
  final LingoraRepository _repository = LingoraRepository();
  List<Map<String, dynamic>> _words = [];
  bool _loading = true;
  bool _busy = false;

  String t(String key) => AppStrings.of(widget.nativeLanguage, key);

  @override
  void initState() {
    super.initState();
    _loadWords(showLoading: true);
  }

  @override
  void didUpdateWidget(covariant RevisedTabPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!oldWidget.isActive && widget.isActive) {
      _loadWords(showLoading: false);
    }
  }

  Future<void> _loadWords({required bool showLoading}) async {
    if (_busy) return;
    _busy = true;
    final me = context.read<MeController>();
    if (showLoading && mounted) {
      setState(() => _loading = true);
    }
    try {
      final raw = await _repository.getSavedWords(token: me.token);
      if (mounted) {
        setState(() {
          _words = raw.map((e) => Map<String, dynamic>.from(e as Map)).toList();
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    } finally {
      _busy = false;
    }
  }

  Future<void> _deleteWord(int id) async {
    final me = context.read<MeController>();
    try {
      await _repository.deleteWord(id: id, token: me.token);
      if (mounted) {
        setState(() => _words.removeWhere((w) => w['id'] == id));
      }
    } catch (_) {}
  }

  Future<void> _openDictionary(Map<String, dynamic> w) async {
    final me = context.read<MeController>();
    final word = w['word']?.toString() ?? '';
    final target = w['target_language']?.toString() ?? '';
    final id = w['id'];
    if (word.trim().isEmpty) return;
    await showDictionarySheet(
      context: context,
      word: word,
      repository: _repository,
      nativeLanguage: widget.nativeLanguage,
      targetLanguage: target.isNotEmpty ? target : 'en',
      token: me.token,
      tNative: t,
      initiallySaved: true,
      savedWordId: id is int ? id : int.tryParse(id?.toString() ?? ''),
    );

    if (mounted) {
      await _loadWords(showLoading: false);
    }
  }

  void _showDeleteMenu(BuildContext ctx, int id) {
    showModalBottomSheet(
      context: ctx,
      builder: (c) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: ListTile(
            leading: Icon(Icons.delete_rounded,
                color: Theme.of(c).colorScheme.error),
            title: Text(t('confirm_delete')),
            onTap: () {
              Navigator.of(c).pop();
              _deleteWord(id);
            },
          ),
        ),
      ),
    );
  }

  void _showDeleteContextMenu(BuildContext ctx, Offset position, int id) async {
    final result = await showMenu<String>(
      context: ctx,
      position: RelativeRect.fromLTRB(
          position.dx, position.dy, position.dx, position.dy),
      items: [
        PopupMenuItem(value: 'delete', child: Text(t('confirm_delete'))),
      ],
    );
    if (result == 'delete') _deleteWord(id);
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Container(
      color: cs.surface,
      child: RefreshIndicator(
        onRefresh: () => _loadWords(showLoading: false),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 140),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                t('tab_revised'),
                style: TextStyle(
                  color: cs.onSurface,
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                t('lesson_list'),
                style: TextStyle(
                  color: cs.onSurfaceVariant,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  _revisedCard(
                    context: context,
                    title: t('flashcards'),
                    subtitle:
                        '${_words.length} ${t('vocabulary_list').toLowerCase()}',
                    icon: Icons.style_rounded,
                    color: const Color(0xFFED8B2A),
                    onTap: _words.isEmpty
                        ? null
                        : () => Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => FlashcardScreen(
                                  words: _words,
                                  nativeLanguage: widget.nativeLanguage,
                                ),
                              ),
                            ),
                  ),
                  const SizedBox(width: 14),
                  _revisedCard(
                    context: context,
                    title: t('quick_answer'),
                    subtitle: t('multiple_choice'),
                    icon: Icons.help_outline_rounded,
                    color: const Color(0xFF2F66EE),
                    onTap: _words.isEmpty
                        ? null
                        : () => Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => QuickQuizScreen(
                                  words: _words,
                                  nativeLanguage: widget.nativeLanguage,
                                ),
                              ),
                            ),
                  ),
                ],
              ),
              const SizedBox(height: 22),
              Text(
                t('vocabulary_list'),
                style: TextStyle(
                  color: cs.onSurface,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              if (_loading)
                const Center(
                    child: Padding(
                  padding: EdgeInsets.all(32),
                  child: CircularProgressIndicator(),
                ))
              else if (_words.isEmpty)
                Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      children: [
                        Icon(Icons.bookmark_border_rounded,
                            size: 48, color: cs.outlineVariant),
                        const SizedBox(height: 12),
                        Text(
                          t('no_saved_words'),
                          style: TextStyle(
                              color: cs.onSurfaceVariant, fontSize: 15),
                        ),
                      ],
                    ),
                  ),
                )
              else
                Builder(
                  builder: (_) {
                    final dividerColor =
                        cs.outlineVariant.withValues(alpha: 0.55);
                    return Column(
                      children: [
                        Divider(height: 1, color: dividerColor),
                        ...List.generate(_words.length, (i) {
                          final w = _words[i];
                          final id = w['id'] as int;
                          final word = w['word']?.toString() ?? '';
                          final translation =
                              w['translation']?.toString() ?? '';

                          return Dismissible(
                            key: ValueKey(id),
                            direction: DismissDirection.endToStart,
                            background: Container(
                              alignment: Alignment.centerRight,
                              padding: const EdgeInsets.only(right: 16),
                              color: cs.errorContainer,
                              child: Icon(
                                Icons.delete_rounded,
                                color: cs.onErrorContainer,
                              ),
                            ),
                            onDismissed: (_) => _deleteWord(id),
                            child: GestureDetector(
                              onTap: () => _openDictionary(w),
                              onLongPress: () => _showDeleteMenu(context, id),
                              onSecondaryTapUp: (details) =>
                                  _showDeleteContextMenu(
                                context,
                                details.globalPosition,
                                id,
                              ),
                              child: Container(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 12),
                                decoration: BoxDecoration(
                                  border: Border(
                                    bottom: BorderSide(color: dividerColor),
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      flex: 4,
                                      child: Text(
                                        word,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w700,
                                          color: cs.primary,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      flex: 5,
                                      child: Text(
                                        translation,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: cs.onSurfaceVariant,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Icon(
                                      Icons.chevron_right_rounded,
                                      color: cs.onSurfaceVariant,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        }),
                      ],
                    );
                  },
                ),
              if (!_loading)
                Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      '${t('vocabulary_list')}: ${_words.length}',
                      style: TextStyle(
                        color: cs.onSurfaceVariant,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _revisedCard({
    required BuildContext context,
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    VoidCallback? onTap,
  }) {
    final cs = Theme.of(context).colorScheme;
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          height: 120,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: color.withValues(alpha: 0.2)),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: color, size: 28),
              const SizedBox(height: 10),
              Text(
                title,
                style: TextStyle(
                  color: cs.onSurface,
                  fontWeight: FontWeight.w700,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: TextStyle(
                  color: cs.onSurfaceVariant,
                  fontSize: 12,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
