import 'package:flutter/material.dart';
import 'package:lingora_frontend/data/models/character_data.dart';
import 'package:lingora_frontend/data/models/topic_data.dart';
import 'package:lingora_frontend/presentation/screens/chat/conversation_detail_screen.dart';
import 'package:lingora_frontend/presentation/widgets/common/character_avatar_widget.dart';

class CharacterSelectionPage extends StatelessWidget {
  const CharacterSelectionPage({
    super.key,
    required this.userName,
    required this.nativeLanguage,
    required this.targetLanguage,
    required this.token,
  });

  final String userName;
  final String nativeLanguage;
  final String targetLanguage;
  final String? token;

  void _selectCharacter(BuildContext context, Character character) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ConversationDetailScreen(
          character: character,
          userName: userName,
          nativeLanguage: nativeLanguage,
          targetLanguage: targetLanguage,
          token: token,
        ),
      ),
    );
  }

  Widget _buildCharacterCard(
    BuildContext context,
    Character character,
  ) {
    final cs = Theme.of(context).colorScheme;

    return GestureDetector(
      onTap: () => _selectCharacter(context, character),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: double.infinity,
            height: 160,
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              color: cs.surfaceContainerLow,
              border: Border.all(color: cs.outlineVariant),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.asset(
                character.assetPath,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Center(
                    child: Icon(
                      Icons.person,
                      size: 48,
                      color: cs.onSurfaceVariant,
                    ),
                  );
                },
              ),
            ),
          ),
          Text(
            character.name,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: cs.onSurface,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: cs.primaryContainer.withOpacity(0.5),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              character.voice,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: cs.onPrimaryContainer,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final featuredCharacters = characters.where((c) => c.isFeatured).toList();
    final otherCharacters = characters.where((c) => !c.isFeatured).toList();

    return Scaffold(
      backgroundColor: cs.surface,
      appBar: AppBar(
        backgroundColor: cs.surface,
        elevation: 0,
        centerTitle: true,
        title: Text(
          'Select Your Tutor',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: cs.onSurface,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Featured tutors section
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Row(
                children: [
                  Icon(Icons.star, color: cs.primary, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    'New Tutors',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: cs.onSurface,
                    ),
                  ),
                ],
              ),
            ),
            GridView.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 12,
                childAspectRatio: 0.75,
              ),
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: featuredCharacters.length,
              itemBuilder: (context, index) {
                return _buildCharacterCard(
                  context,
                  featuredCharacters[index],
                );
              },
            ),
            // Other tutors section
            Padding(
              padding: const EdgeInsets.only(top: 24, bottom: 16),
              child: Text(
                'Other Tutors',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: cs.onSurface,
                ),
              ),
            ),
            GridView.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 12,
                childAspectRatio: 0.75,
              ),
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: otherCharacters.length,
              itemBuilder: (context, index) {
                return _buildCharacterCard(
                  context,
                  otherCharacters[index],
                );
              },
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
