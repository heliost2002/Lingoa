import 'package:flutter/material.dart';
import 'package:lingora_frontend/data/models/character_data.dart';
import 'package:lingora_frontend/presentation/screens/chat/conversation_detail_screen.dart';

class TopicAllScreen extends StatelessWidget {
  const TopicAllScreen({
    super.key,
    required this.title,
    required this.items,
    this.onSelect,
    required this.placeholder,
    required this.userName,
    required this.nativeLanguage,
    required this.targetLanguage,
    required this.token,
  });

  final String title;
  final List<String> items;
  final ValueChanged<String>? onSelect;
  final String placeholder;
  final String userName;
  final String nativeLanguage;
  final String targetLanguage;
  final String? token;

  static const List<String> _speakerPool = [
    'Leo',
    'Anna',
    'Felix',
    'Sophie',
    'Max',
    'Lena',
    'Jonas',
    'Mia',
    'Noah',
    'Emma',
    'Lea',
    'Ryan',
    'Clara',
    'Ben',
    'Olivia',
  ];

  String _speakerForTitle(String item) {
    final hash = item.runes.fold<int>(0, (sum, c) => sum + c);
    return _speakerPool[hash % _speakerPool.length];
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
          icon: Icon(
            Icons.arrow_back_ios_new_rounded,
            color: cs.onSurface,
          ),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          title,
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: cs.onSurface,
          ),
        ),
      ),
      body: ListView.separated(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        itemCount: items.length,
        separatorBuilder: (_, __) =>
            Divider(height: 28, color: cs.outlineVariant),
        itemBuilder: (context, index) {
          final item = items[index];
          return InkWell(
            onTap: () {
              final speaker = _speakerForTitle(item);
              final character = Character(
                  id: item,
                  name: speaker,
                  assetPath: 'assets/images/characters/skye.png',
                  videoPath: '',
                  voice: 'Standard');
              onSelect?.call(item);
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => ConversationDetailScreen(
                    character: character,
                    userName: userName,
                    nativeLanguage: nativeLanguage,
                    targetLanguage: targetLanguage,
                    token: token,
                    id: item,
                    videoPath: '',
                  ),
                ),
              );
            },
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    item,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: cs.onSurface,
                    ),
                  ),
                ),
                Icon(Icons.star_border_rounded, color: cs.onSurfaceVariant),
                const SizedBox(width: 6),
                Icon(Icons.chevron_right_rounded, color: cs.onSurfaceVariant),
              ],
            ),
          );
        },
      ),
    );
  }
}
