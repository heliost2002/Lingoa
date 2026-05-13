import 'package:flutter/material.dart';
import 'package:lingora_frontend/data/models/character_data.dart';
import 'package:provider/provider.dart';
import 'package:lingora_frontend/core/localization/app_strings.dart';
import 'package:lingora_frontend/core/providers/me_provider.dart';
import 'package:lingora_frontend/presentation/screens/chat/conversation_detail_screen.dart';

class LearnTabPage extends StatelessWidget {
  const LearnTabPage({
    super.key,
    required this.nativeLanguage,
  });

  final String nativeLanguage;

  String t(String key) => AppStrings.of(nativeLanguage, key);

  static const _levels = [
    _LevelData('A1', 'level_novice', 'level_a1_desc',
        Icons.auto_awesome_rounded, [Color(0xFF42A5F5), Color(0xFF1E88E5)]),
    _LevelData('A2', 'level_elementary', 'level_a2_desc', Icons.school_rounded,
        [Color(0xFF66BB6A), Color(0xFF43A047)]),
    _LevelData('B1', 'level_intermediate', 'level_b1_desc',
        Icons.trending_up_rounded, [Color(0xFFFFA726), Color(0xFFFB8C00)]),
    _LevelData('B2', 'level_upper_intermediate', 'level_b2_desc',
        Icons.psychology_rounded, [Color(0xFFEF5350), Color(0xFFE53935)]),
    _LevelData(
        'C1',
        'level_advanced',
        'level_c1_desc',
        Icons.workspace_premium_rounded,
        [Color(0xFFAB47BC), Color(0xFF8E24AA)]),
  ];

  void _openLevelChat(BuildContext context, _LevelData level) {
    final me = context.read<MeController>();
    final levelName = t(level.nameKey);
    final title = '${level.code} · $levelName';
    me.setLearnTabTitle(title);

    final tutorCharacter = Character(
        id: level.code,
        name: 'Tutor',
        assetPath: 'assets/images/characters/skye.png',
        videoPath: '',
        voice: 'Standard');
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ConversationDetailScreen(
          character: tutorCharacter,
          userName: me.username ?? t('loading'),
          nativeLanguage: nativeLanguage,
          targetLanguage: me.targetLanguage ?? 'en',
          token: me.token,
          level: level.code,
          id: level.code,
          videoPath: '',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Container(
      color: cs.surface,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 140),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              t('choose_level'),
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
            LayoutBuilder(
              builder: (context, constraints) {
                final width = constraints.maxWidth;
                int cols;
                double aspect;
                if (width >= 1100) {
                  cols = 5;
                  aspect = 0.95;
                } else if (width >= 800) {
                  cols = 3;
                  aspect = 1.0;
                } else if (width >= 500) {
                  cols = 3;
                  aspect = 0.95;
                } else {
                  cols = 2;
                  aspect = 0.92;
                }
                return GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: cols,
                  mainAxisSpacing: 14,
                  crossAxisSpacing: 14,
                  childAspectRatio: aspect,
                  children: _levels
                      .map((lvl) => _buildLevelCard(context, lvl))
                      .toList(),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLevelCard(BuildContext context, _LevelData level) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => _openLevelChat(context, level),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: level.colors,
            ),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: level.colors[1].withValues(alpha: 0.3),
                blurRadius: 12,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.22),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      level.code,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 14,
                      ),
                    ),
                  ),
                  Icon(level.icon, color: Colors.white, size: 22),
                ],
              ),
              const Spacer(),
              Text(
                t(level.nameKey),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                t(level.descKey),
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.9),
                  fontSize: 12,
                  height: 1.3,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Icon(Icons.chat_bubble_rounded,
                      color: Colors.white.withValues(alpha: 0.9), size: 14),
                  const SizedBox(width: 4),
                  Text(
                    t('tab_conversation'),
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.9),
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Spacer(),
                  const Icon(Icons.arrow_forward_rounded,
                      color: Colors.white, size: 16),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LevelData {
  const _LevelData(
      this.code, this.nameKey, this.descKey, this.icon, this.colors);

  final String code;
  final String nameKey;
  final String descKey;
  final IconData icon;
  final List<Color> colors;
}
