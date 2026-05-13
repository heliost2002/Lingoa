import 'package:flutter/material.dart';
import 'package:lingora_frontend/core/providers/me_provider.dart';
import 'package:lingora_frontend/presentation/screens/tabs/conversation/character_selection_page.dart';
import 'package:provider/provider.dart';

class ConversationTabPage extends StatelessWidget {
  const ConversationTabPage({
    super.key,
    required this.nativeLanguage,
    required this.targetLanguage,
  });

  final String nativeLanguage;
  final String targetLanguage;

  @override
  Widget build(BuildContext context) {
    final me = context.watch<MeController>();
    return CharacterSelectionPage(
      userName: me.username ?? 'User',
      nativeLanguage: nativeLanguage,
      targetLanguage: targetLanguage,
      token: me.token,
    );
  }
}
