import 'package:flutter/material.dart';
import 'package:lingora_frontend/data/models/character_data.dart';

class CharacterAvatarWidget extends StatelessWidget {
  final Character character;

  const CharacterAvatarWidget({super.key, required this.character});

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      backgroundImage: AssetImage(character.assetPath),
    );
  }
}
