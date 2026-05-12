import 'package:flutter/material.dart';
import 'package:lingora_frontend/data/models/character_data.dart';
import 'package:lingora_frontend/presentation/screens/chat/conversation_detail_screen.dart';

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Select a Tutor'),
      ),
      body: GridView.builder(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 0.8,
        ),
        itemCount: characters.length,
        itemBuilder: (context, index) {
          final character = characters[index];
          return GestureDetector(
            onTap: () {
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
            },
            child: Card(
              child: Column(
                children: [
                  Expanded(
                    child: Image.asset(
                      character.assetPath,
                      fit: BoxFit.cover,
                    ),
                  ),
                  Text(character.name),
                  Text(character.voice),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
