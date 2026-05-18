import 'package:flutter/material.dart';
import 'package:lingora_frontend/core/localization/app_strings.dart';
import 'package:lingora_frontend/data/models/topic_data.dart';

Future<void> showTopicPickerSheet({
  required BuildContext context,
  required String nativeLanguage,
  required Topic? selectedTopic,
  required ValueChanged<Topic> onTopicSelected,
  String titleKey = 'learning_topic',
}) {
  final cs = Theme.of(context).colorScheme;
  String t(String key) => AppStrings.of(nativeLanguage, key);

  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: cs.surface,
    builder: (ctx) => DraggableScrollableSheet(
      expand: false,
      maxChildSize: 0.9,
      minChildSize: 0.5,
      builder: (context, scrollController) => Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  t(titleKey),
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: cs.onSurface,
                      ),
                ),
                IconButton(
                  icon: Icon(Icons.close, color: cs.onSurface),
                  onPressed: () => Navigator.pop(ctx),
                ),
              ],
            ),
          ),
          Divider(height: 1, color: cs.outlineVariant.withValues(alpha: 0.5)),
          Expanded(
            child: ListView.builder(
              controller: scrollController,
              itemCount: topicCategories.length,
              itemBuilder: (context, categoryIndex) {
                final category = topicCategories[categoryIndex];

                return Column(
                  children: [
                    ExpansionTile(
                      backgroundColor: cs.surfaceContainerLow,
                      collapsedShape: const RoundedRectangleBorder(
                        side: BorderSide.none,
                      ),
                      shape: const RoundedRectangleBorder(
                        side: BorderSide.none,
                      ),
                      title: Row(
                        children: [
                          Icon(
                            category.icon,
                            color: cs.primary,
                            size: 24,
                          ),
                          const SizedBox(width: 12),
                          Text(
                            t(category.titleKey),
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: cs.onSurface,
                            ),
                          ),
                        ],
                      ),
                      children: [
                        ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: category.topics.length,
                          itemBuilder: (context, topicIndex) {
                            final topic = category.topics[topicIndex];
                            final isSelected = selectedTopic?.id == topic.id;

                            return ListTile(
                              leading: Icon(
                                topic.icon,
                                color: isSelected
                                    ? cs.primary
                                    : cs.onSurfaceVariant,
                                size: 20,
                              ),
                              title: Text(
                                t(topic.titleKey),
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: isSelected
                                      ? FontWeight.w600
                                      : FontWeight.w400,
                                  color:
                                      isSelected ? cs.primary : cs.onSurface,
                                ),
                              ),
                              trailing: isSelected
                                  ? Icon(Icons.check,
                                      color: cs.primary, size: 24)
                                  : null,
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 32,
                                vertical: 8,
                              ),
                              onTap: () {
                                onTopicSelected(topic);
                                Navigator.pop(ctx);
                              },
                            );
                          },
                        ),
                      ],
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    ),
  );
}

class TopicPickerWidget extends StatefulWidget {
  const TopicPickerWidget({
    super.key,
    required this.selectedTopic,
    required this.onTopicSelected,
    required this.nativeLanguage,
  });

  final Topic? selectedTopic;
  final ValueChanged<Topic> onTopicSelected;
  final String nativeLanguage;

  @override
  State<TopicPickerWidget> createState() => _TopicPickerWidgetState();
}

class _TopicPickerWidgetState extends State<TopicPickerWidget> {
  String _t(String key) => AppStrings.of(widget.nativeLanguage, key);

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final topicLabel = widget.selectedTopic == null
        ? 'Select topic'
        : _t(widget.selectedTopic!.titleKey);

    return GestureDetector(
      onTap: () => showTopicPickerSheet(
        context: context,
        nativeLanguage: widget.nativeLanguage,
        selectedTopic: widget.selectedTopic,
        onTopicSelected: widget.onTopicSelected,
      ),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: cs.surfaceContainerLow,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFF8A93A3)),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                topicLabel,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: widget.selectedTopic != null
                      ? cs.onSurface
                      : cs.onSurfaceVariant,
                ),
              ),
            ),
            Icon(
              Icons.expand_more_rounded,
              color: cs.onSurfaceVariant,
              size: 24,
            ),
          ],
        ),
      ),
    );
  }
}
