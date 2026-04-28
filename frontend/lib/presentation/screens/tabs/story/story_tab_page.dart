import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lingora_frontend/core/localization/app_strings.dart';
import 'package:lingora_frontend/core/providers/me_provider.dart';
import 'package:lingora_frontend/data/repositories/lingora_repository.dart';
import 'package:lingora_frontend/presentation/screens/tabs/story/story_reader_screen.dart';

class StoryTabPage extends StatefulWidget {
  const StoryTabPage({super.key, required this.nativeLanguage});
  final String nativeLanguage;

  @override
  State<StoryTabPage> createState() => _StoryTabPageState();
}

class _StoryTabPageState extends State<StoryTabPage> {
  final LingoraRepository _repository = LingoraRepository();
  List<Map<String, dynamic>> _publicStories = [];
  List<Map<String, dynamic>> _myStories = [];
  bool _loading = true;
  bool _generating = false;
  int _tabIndex = 0;
  String _search = '';
  final _searchController = TextEditingController();

  String t(String key) => AppStrings.of(widget.nativeLanguage, key);

  @override
  void initState() {
    super.initState();
    _loadAll();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadAll() async {
    final me = context.read<MeController>();
    setState(() => _loading = true);
    try {
      final target = me.targetLanguage;
      final pub = await _repository.getPublicStories(
          targetLanguage: target, token: me.token);
      final mine = await _repository.getMyStories(token: me.token);
      if (!mounted) return;
      setState(() {
        _publicStories =
            pub.map((e) => Map<String, dynamic>.from(e as Map)).toList();
        _myStories =
            mine.map((e) => Map<String, dynamic>.from(e as Map)).toList();
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      final msg = e is ApiException ? e.message : 'Failed to load stories';
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
    }
  }

  Future<void> _openStory(Map<String, dynamic> summary) async {
    final me = context.read<MeController>();
    try {
      final full = await _repository.getStoryById(
          id: summary['id'] as int, token: me.token);
      me.setStoryTabTitle(full['title']?.toString() ?? '');
      if (!mounted) return;
      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => StoryReaderScreen(
            storyId: full['id'] as int,
            title: full['title']?.toString() ?? '',
            author: full['author']?.toString() ?? '',
            content: full['content']?.toString() ?? '',
            targetLanguage: full['target_language']?.toString() ??
                me.targetLanguage ?? 'en',
            nativeLanguage: full['native_language']?.toString() ??
                widget.nativeLanguage,
            token: me.token,
          ),
        ),
      );
      if (mounted) _loadAll();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('$e')));
    }
  }

  Future<void> _deleteMyStory(int id) async {
    final me = context.read<MeController>();
    try {
      await _repository.deleteStory(id: id, token: me.token);
      if (!mounted) return;
      setState(() => _myStories.removeWhere((s) => s['id'] == id));
    } catch (_) {}
  }

  Future<void> _openGenerateDialog() async {
    if (_generating) return;
    final me = context.read<MeController>();
    final result = await showDialog<_GenerateResult>(
      context: context,
      builder: (_) => _GenerateStoryDialog(tNative: t),
    );
    if (result == null || !mounted) return;

    _generating = true;
    final startTs = DateTime.now();
    // Progress dialog with elapsed timer
    final progressCtl = _ProgressController();
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => _GeneratingDialog(
        tNative: t,
        startTs: startTs,
        controller: progressCtl,
      ),
    );
    try {
      final data = await _repository.generateStory(
        prompt: result.prompt,
        genre: result.genre,
        level: result.level,
        targetLanguage: me.targetLanguage ?? 'en',
        nativeLanguage: widget.nativeLanguage,
        isPublic: result.isPublic,
        token: me.token,
      );
      if (!mounted) return;
      Navigator.of(context).pop(); // close loading dialog
      me.setStoryTabTitle(data['title']?.toString() ?? '');
      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => StoryReaderScreen(
            storyId: data['id'] as int,
            title: data['title']?.toString() ?? '',
            author: data['author']?.toString() ?? '',
            content: data['content']?.toString() ?? '',
            targetLanguage: data['target_language']?.toString() ??
                me.targetLanguage ??
                'en',
            nativeLanguage: data['native_language']?.toString() ??
                widget.nativeLanguage,
            token: me.token,
          ),
        ),
      );
      if (mounted) _loadAll();
    } catch (e) {
      if (!mounted) return;
      Navigator.of(context).pop();
      final msg = e is ApiException ? e.message : 'Generation failed';
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
    } finally {
      _generating = false;
    }
  }

  List<Map<String, dynamic>> get _filteredList {
    final list = _tabIndex == 0 ? _publicStories : _myStories;
    if (_search.trim().isEmpty) return list;
    final q = _search.toLowerCase();
    return list.where((s) {
      final title = (s['title'] ?? '').toString().toLowerCase();
      final author = (s['author'] ?? '').toString().toLowerCase();
      return title.contains(q) || author.contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Container(
      color: cs.surface,
      child: RefreshIndicator(
        onRefresh: _loadAll,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 140),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Text(
                      t('library'),
                      style: TextStyle(
                        color: cs.onSurface,
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  FilledButton.icon(
                    onPressed: _openGenerateDialog,
                    icon: const Icon(Icons.auto_awesome_rounded, size: 18),
                    label: Text(t('generate_story')),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  _tabBtn(0, t('public_texts')),
                  const SizedBox(width: 8),
                  _tabBtn(1, t('my_texts')),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _searchController,
                onChanged: (v) => setState(() => _search = v),
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.search_rounded),
                  hintText: t('search_stories'),
                  isDense: true,
                  filled: true,
                  fillColor:
                      cs.surfaceContainerHighest.withValues(alpha: 0.6),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              if (_loading)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(32),
                    child: CircularProgressIndicator(),
                  ),
                )
              else if (_filteredList.isEmpty)
                Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Text(
                      t('no_saved_stories'),
                      style: TextStyle(color: cs.onSurfaceVariant),
                    ),
                  ),
                )
              else
                ..._filteredList.map(_buildStoryCard),
            ],
          ),
        ),
      ),
    );
  }

  Widget _tabBtn(int index, String label) {
    final cs = Theme.of(context).colorScheme;
    final selected = _tabIndex == index;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _tabIndex = index),
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: selected ? cs.primaryContainer : cs.surfaceContainer,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: selected ? cs.primary : cs.outlineVariant,
            ),
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                color: selected ? cs.onPrimaryContainer : cs.onSurfaceVariant,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStoryCard(Map<String, dynamic> s) {
    final cs = Theme.of(context).colorScheme;
    final id = s['id'] as int;
    final title = s['title']?.toString() ?? '';
    final author = s['author']?.toString() ?? '';
    final genre = s['genre']?.toString() ?? '';
    final level = s['level']?.toString() ?? '';
    final wordCount = s['word_count'] ?? 0;
    final isMine = _tabIndex == 1;

    final card = Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: cs.surfaceContainer,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.4)),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () => _openStory(s),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: cs.primaryContainer,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(Icons.menu_book_rounded,
                      color: cs.onPrimaryContainer, size: 30),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: cs.onSurface,
                          fontSize: 15,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        author.isEmpty ? '—' : author,
                        style: TextStyle(
                          color: cs.primary,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          _chip(cs, genre),
                          const SizedBox(width: 6),
                          _chip(cs, level),
                          const SizedBox(width: 6),
                          Text(
                            '$wordCount ${t('word_count_suffix')}',
                            style: TextStyle(
                              fontSize: 11,
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                if (isMine)
                  Material(
                    color: const Color(0xFFE53935),
                    shape: const CircleBorder(),
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: () => _confirmDeleteStory(id, title),
                      child: const Padding(
                        padding: EdgeInsets.all(8),
                        child: Icon(
                          Icons.delete_rounded,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                    ),
                  )
                else
                  Icon(Icons.chevron_right_rounded,
                      color: cs.onSurfaceVariant),
              ],
            ),
          ),
        ),
      ),
    );

    return card;
  }

  Future<void> _confirmDeleteStory(int id, String title) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(t('delete_story_title')),
        content: Text(t('delete_story_message').replaceAll('{title}', title)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(t('cancel')),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(ctx).colorScheme.error,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(t('confirm_delete')),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await _deleteMyStory(id);
    }
  }

  Widget _chip(ColorScheme cs, String text) {
    if (text.isEmpty) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: cs.secondaryContainer,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 11,
          color: cs.onSecondaryContainer,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _GenerateResult {
  const _GenerateResult({
    required this.prompt,
    required this.genre,
    required this.level,
    required this.isPublic,
  });
  final String prompt;
  final String genre;
  final String level;
  final bool isPublic;
}

class _ProgressController {
  bool cancelled = false;
}

class _GeneratingDialog extends StatefulWidget {
  const _GeneratingDialog({
    required this.tNative,
    required this.startTs,
    required this.controller,
  });
  final String Function(String) tNative;
  final DateTime startTs;
  final _ProgressController controller;

  @override
  State<_GeneratingDialog> createState() => _GeneratingDialogState();
}

class _GeneratingDialogState extends State<_GeneratingDialog> {
  Duration _elapsed = Duration.zero;
  late final Stream<Duration> _ticker;

  @override
  void initState() {
    super.initState();
    _ticker = Stream.periodic(const Duration(seconds: 1), (_) {
      return DateTime.now().difference(widget.startTs);
    });
    _ticker.listen((d) {
      if (mounted) setState(() => _elapsed = d);
    });
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final secs = _elapsed.inSeconds;
    return AlertDialog(
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 8),
          SizedBox(
            width: 48,
            height: 48,
            child: CircularProgressIndicator(color: cs.primary, strokeWidth: 3),
          ),
          const SizedBox(height: 20),
          Text(
            widget.tNative('generate_story'),
            style: TextStyle(
                fontWeight: FontWeight.w700, color: cs.onSurface),
          ),
          const SizedBox(height: 6),
          Text(
            '${secs}s',
            style: TextStyle(color: cs.onSurfaceVariant, fontSize: 13),
          ),
        ],
      ),
    );
  }
}

class _GenerateStoryDialog extends StatefulWidget {
  const _GenerateStoryDialog({required this.tNative});
  final String Function(String) tNative;

  @override
  State<_GenerateStoryDialog> createState() => _GenerateStoryDialogState();
}

class _GenerateStoryDialogState extends State<_GenerateStoryDialog> {
  final _promptCtl = TextEditingController();
  String _genre = 'fantasy';
  String _level = 'A2';
  bool _isPublic = false;

  static const _genres = [
    'fantasy',
    'mystery',
    'romance',
    'scifi',
    'slice_of_life',
    'adventure',
  ];
  static const _levels = ['A1', 'A2', 'B1', 'B2', 'C1'];

  @override
  void dispose() {
    _promptCtl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.tNative;
    return AlertDialog(
      title: Text(t('generate_story')),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _promptCtl,
              maxLines: 3,
              decoration: InputDecoration(
                hintText: t('story_prompt_hint'),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: _genre,
                    decoration: const InputDecoration(isDense: true),
                    items: _genres
                        .map((g) => DropdownMenuItem(
                              value: g,
                              child: Text(t('genre_$g')),
                            ))
                        .toList(),
                    onChanged: (v) => setState(() => _genre = v ?? 'fantasy'),
                  ),
                ),
                const SizedBox(width: 12),
                SizedBox(
                  width: 80,
                  child: DropdownButtonFormField<String>(
                    initialValue: _level,
                    decoration: const InputDecoration(isDense: true),
                    items: _levels
                        .map((l) =>
                            DropdownMenuItem(value: l, child: Text(l)))
                        .toList(),
                    onChanged: (v) => setState(() => _level = v ?? 'A2'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(t('make_public')),
              value: _isPublic,
              onChanged: (v) => setState(() => _isPublic = v),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(t('cancel')),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(_GenerateResult(
            prompt: _promptCtl.text.trim(),
            genre: _genre,
            level: _level,
            isPublic: _isPublic,
          )),
          child: Text(t('generate_story')),
        ),
      ],
    );
  }
}
