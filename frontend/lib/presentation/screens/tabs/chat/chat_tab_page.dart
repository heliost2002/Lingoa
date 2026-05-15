import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lingora_frontend/core/localization/app_strings.dart';
import 'package:lingora_frontend/core/providers/me_provider.dart';
import 'package:lingora_frontend/data/models/topic_data.dart';
import 'package:lingora_frontend/presentation/screens/tabs/chat/conversation_detail_screen.dart';

class ChatTabPage extends StatefulWidget {
  const ChatTabPage({
    super.key,
    required this.nativeLanguage,
  });

  final String nativeLanguage;

  @override
  State<ChatTabPage> createState() => _ChatTabPageState();
}

class _ChatTabPageState extends State<ChatTabPage> {
  Topic? _selectedTopic;

  String t(String key) => AppStrings.of(widget.nativeLanguage, key);

  @override
  Widget build(BuildContext context) {
    final me = context.watch<MeController>();
    final selectedTopicTitle =
        _selectedTopic == null ? null : t(_selectedTopic!.titleKey);

    return ConversationDetailScreen(
      key: ValueKey<String>(_selectedTopic?.id ?? 'topic:none'),
      title: selectedTopicTitle ?? t('tab_conversation'),
      speaker: 'Tutor',
      placeholder: t('chat_placeholder'),
      userName: me.username ?? t('loading'),
      nativeLanguage: widget.nativeLanguage,
      targetLanguage: me.targetLanguage ?? 'en',
      token: me.token,
      topic: _selectedTopic?.id,
      showBackButton: false,
      selectedTopic: _selectedTopic,
      onTopicSelected: (topic) {
        setState(() => _selectedTopic = topic);
      },
    );
  }
}
