import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lingora_frontend/core/localization/app_strings.dart';
import 'package:lingora_frontend/core/providers/me_provider.dart';
import 'package:lingora_frontend/data/repositories/lingora_repository.dart';
import 'package:lingora_frontend/presentation/screens/tabs/revised/flashcard_screen.dart';

class RevisedTabPage extends StatefulWidget {
  const RevisedTabPage({
    super.key,
    required this.nativeLanguage,
  });

  final String nativeLanguage;

  @override
  State<RevisedTabPage> createState() => _RevisedTabPageState();
}

class _RevisedTabPageState extends State<RevisedTabPage> {
  final LingoraRepository _repository = LingoraRepository();
  List<Map<String, dynamic>> _words = [];
  bool _loading = true;

  String t(String key) => AppStrings.of(widget.nativeLanguage, key);

  @override
  void initState() {
    super.initState();
    _loadWords();
  }

  Future<void> _loadWords() async {
    final me = context.read<MeController>();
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
        onRefresh: _loadWords,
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
                    onTap: null,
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
                ...List.generate(_words.length, (i) {
                  final w = _words[i];
                  return Dismissible(
                    key: ValueKey(w['id']),
                    direction: DismissDirection.endToStart,
                    background: Container(
                      alignment: Alignment.centerRight,
                      padding: const EdgeInsets.only(right: 20),
                      decoration: BoxDecoration(
                        color: cs.errorContainer,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(Icons.delete_rounded,
                          color: cs.onErrorContainer),
                    ),
                    onDismissed: (_) => _deleteWord(w['id'] as int),
                    child: GestureDetector(
                      onLongPress: () =>
                          _showDeleteMenu(context, w['id'] as int),
                      onSecondaryTapUp: (details) => _showDeleteContextMenu(
                          context, details.globalPosition, w['id'] as int),
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: cs.surfaceContainer,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                              color: cs.outlineVariant.withValues(alpha: 0.4)),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    w['word']?.toString() ?? '',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                      color: cs.primary,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    w['translation']?.toString() ?? '',
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: cs.onSurfaceVariant,
                                    ),
                                  ),
                                  if (w['part_of_speech'] != null &&
                                      (w['part_of_speech'] as String)
                                          .isNotEmpty)
                                    Padding(
                                      padding: const EdgeInsets.only(top: 4),
                                      child: Text(
                                        w['part_of_speech'].toString(),
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: cs.onSurfaceVariant,
                                          fontStyle: FontStyle.italic,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            Icon(Icons.chevron_right_rounded,
                                color: cs.onSurfaceVariant),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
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
