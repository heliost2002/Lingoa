import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lingora_frontend/core/localization/app_strings.dart';
import 'package:lingora_frontend/core/providers/me_provider.dart';
import 'package:lingora_frontend/data/repositories/lingora_repository.dart';
import 'package:lingora_frontend/presentation/screens/tabs/story/story_reader_screen.dart';

class StoryTabPage extends StatefulWidget {
  const StoryTabPage({
    super.key,
    required this.nativeLanguage,
  });

  final String nativeLanguage;

  @override
  State<StoryTabPage> createState() => _StoryTabPageState();
}

class _StoryTabPageState extends State<StoryTabPage> {
  final LingoraRepository _repository = LingoraRepository();
  List<Map<String, dynamic>> _sessions = [];
  bool _loading = true;
  String _level = 'A2';

  static const _levels = ['A1', 'A2', 'B1', 'B2', 'C1'];

  static const _genres = [
    _GenreData('fantasy', 'genre_fantasy', Icons.castle_rounded,
        [Color(0xFF9C27B0), Color(0xFF673AB7)]),
    _GenreData('mystery', 'genre_mystery', Icons.search_rounded,
        [Color(0xFF455A64), Color(0xFF263238)]),
    _GenreData('romance', 'genre_romance', Icons.favorite_rounded,
        [Color(0xFFEC407A), Color(0xFFD81B60)]),
    _GenreData('scifi', 'genre_scifi', Icons.rocket_launch_rounded,
        [Color(0xFF00BCD4), Color(0xFF006064)]),
    _GenreData('slice_of_life', 'genre_slice_of_life', Icons.local_cafe_rounded,
        [Color(0xFFFFA726), Color(0xFFEF6C00)]),
    _GenreData('adventure', 'genre_adventure', Icons.terrain_rounded,
        [Color(0xFF43A047), Color(0xFF1B5E20)]),
  ];

  String t(String key) => AppStrings.of(widget.nativeLanguage, key);

  @override
  void initState() {
    super.initState();
    _loadSessions();
  }

  Future<void> _loadSessions() async {
    final me = context.read<MeController>();
    try {
      final raw = await _repository.getStorySessions(token: me.token);
      if (mounted) {
        setState(() {
          _sessions =
              raw.map((e) => Map<String, dynamic>.from(e as Map)).toList();
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _startNewStory(_GenreData genre) async {
    final me = context.read<MeController>();
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );
    try {
      final data = await _repository.startStory(
        genre: genre.code,
        level: _level,
        targetLanguage: me.targetLanguage ?? 'en',
        nativeLanguage: widget.nativeLanguage,
        token: me.token,
      );
      if (!mounted) return;
      Navigator.of(context).pop();
      final sessionId = data['session_id'] as int;
      final title = data['title']?.toString() ?? '';
      final scene = data['scene'] as Map<String, dynamic>;
      me.setStoryTabTitle(title);
      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => StoryReaderScreen(
            sessionId: sessionId,
            title: title,
            nativeLanguage: widget.nativeLanguage,
            targetLanguage: me.targetLanguage ?? 'en',
            genreColors: genre.colors,
            initialScene: scene,
            setting: data['setting']?.toString(),
          ),
        ),
      );
      if (mounted) _loadSessions();
    } catch (e) {
      if (!mounted) return;
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('$e')));
    }
  }

  Future<void> _resumeSession(Map<String, dynamic> session) async {
    final me = context.read<MeController>();
    final title = session['title']?.toString() ?? '';
    final genre = session['genre']?.toString() ?? 'fantasy';
    final colors = _genres.firstWhere(
      (g) => g.code == genre,
      orElse: () => _genres.first,
    ).colors;
    me.setStoryTabTitle(title);
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => StoryReaderScreen(
          sessionId: session['id'] as int,
          title: title,
          nativeLanguage: widget.nativeLanguage,
          targetLanguage: me.targetLanguage ?? 'en',
          genreColors: colors,
          resume: true,
        ),
      ),
    );
    if (mounted) _loadSessions();
  }

  Future<void> _deleteSession(int id) async {
    final me = context.read<MeController>();
    try {
      await _repository.deleteStorySession(sessionId: id, token: me.token);
      if (mounted) setState(() => _sessions.removeWhere((s) => s['id'] == id));
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Container(
      color: cs.surface,
      child: RefreshIndicator(
        onRefresh: _loadSessions,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 140),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                t('story_mode'),
                style: TextStyle(
                  color: cs.onSurface,
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                t('choose_genre'),
                style: TextStyle(color: cs.onSurfaceVariant, fontSize: 14),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Text(t('story_level'),
                      style: TextStyle(
                          fontWeight: FontWeight.w600, color: cs.onSurface)),
                  const SizedBox(width: 12),
                  DropdownButton<String>(
                    value: _level,
                    onChanged: (v) => setState(() => _level = v ?? 'A2'),
                    items: _levels
                        .map((l) =>
                            DropdownMenuItem(value: l, child: Text(l)))
                        .toList(),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              LayoutBuilder(
                builder: (context, constraints) {
                  final width = constraints.maxWidth;
                  final cols = width >= 800
                      ? 3
                      : width >= 500
                          ? 3
                          : 2;
                  return GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: cols,
                    mainAxisSpacing: 14,
                    crossAxisSpacing: 14,
                    childAspectRatio: 1.0,
                    children:
                        _genres.map((g) => _buildGenreCard(g)).toList(),
                  );
                },
              ),
              const SizedBox(height: 28),
              Text(
                t('continue_story'),
                style: TextStyle(
                  color: cs.onSurface,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),
              if (_loading)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: CircularProgressIndicator(),
                  ),
                )
              else if (_sessions.isEmpty)
                Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      t('no_saved_stories'),
                      style:
                          TextStyle(color: cs.onSurfaceVariant, fontSize: 14),
                    ),
                  ),
                )
              else
                ..._sessions.map(_buildSessionCard),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGenreCard(_GenreData g) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => _startNewStory(g),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: g.colors,
            ),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: g.colors[1].withValues(alpha: 0.3),
                blurRadius: 10,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(g.icon, color: Colors.white, size: 32),
              Text(
                t(g.nameKey),
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  fontSize: 16,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSessionCard(Map<String, dynamic> session) {
    final cs = Theme.of(context).colorScheme;
    final id = session['id'] as int;
    final title = session['title']?.toString() ?? '';
    final genre = session['genre']?.toString() ?? '';
    final level = session['level']?.toString() ?? '';
    return Dismissible(
      key: ValueKey(id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: cs.errorContainer,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(Icons.delete_rounded, color: cs.onErrorContainer),
      ),
      onDismissed: (_) => _deleteSession(id),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: cs.surfaceContainer,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.4)),
        ),
        child: ListTile(
          leading: Icon(Icons.auto_stories_rounded, color: cs.primary),
          title: Text(title,
              style:
                  TextStyle(fontWeight: FontWeight.w700, color: cs.onSurface)),
          subtitle: Text('$genre · $level',
              style: TextStyle(color: cs.onSurfaceVariant, fontSize: 12)),
          trailing:
              Icon(Icons.chevron_right_rounded, color: cs.onSurfaceVariant),
          onTap: () => _resumeSession(session),
        ),
      ),
    );
  }
}

class _GenreData {
  const _GenreData(this.code, this.nameKey, this.icon, this.colors);
  final String code;
  final String nameKey;
  final IconData icon;
  final List<Color> colors;
}
