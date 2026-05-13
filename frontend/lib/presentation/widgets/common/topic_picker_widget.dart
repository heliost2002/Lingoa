import 'package:flutter/material.dart';
import 'package:lingora_frontend/data/models/topic_data.dart';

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
  late final Map<String, bool> _expandedState;

  @override
  void initState() {
    super.initState();
    _expandedState = {for (final cat in topicCategories) cat.id: false};
  }

  void _showTopicPicker() {
    final cs = Theme.of(context).colorScheme;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: cs.surface,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          return DraggableScrollableSheet(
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
                        'Select a Topic',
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
                Divider(height: 1, color: cs.outlineVariant),
                Expanded(
                  child: ListView.builder(
                    controller: scrollController,
                    itemCount: topicCategories.length,
                    itemBuilder: (context, categoryIndex) {
                      final category = topicCategories[categoryIndex];
                      final isExpanded = _expandedState[category.id] ?? false;

                      return Column(
                        children: [
                          ExpansionTile(
                            backgroundColor: cs.surfaceContainerLow,
                            collapsedBackgroundColor: cs.surface,
                            title: Row(
                              children: [
                                Icon(
                                  category.icon,
                                  color: cs.primary,
                                  size: 24,
                                ),
                                const SizedBox(width: 12),
                                Text(
                                  category.title,
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color: cs.onSurface,
                                  ),
                                ),
                              ],
                            ),
                            onExpansionChanged: (expanded) {
                              setSheetState(() {
                                _expandedState[category.id] = expanded;
                              });
                            },
                            children: [
                              ListView.builder(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: category.topics.length,
                                itemBuilder: (context, topicIndex) {
                                  final topic = category.topics[topicIndex];
                                  final isSelected =
                                      widget.selectedTopic?.id == topic.id;

                                  return ListTile(
                                    leading: Icon(
                                      topic.icon,
                                      color: isSelected
                                          ? cs.primary
                                          : cs.onSurfaceVariant,
                                      size: 20,
                                    ),
                                    title: Text(
                                      topic.title,
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: isSelected
                                            ? FontWeight.w600
                                            : FontWeight.w400,
                                        color: isSelected
                                            ? cs.primary
                                            : cs.onSurface,
                                      ),
                                    ),
                                    trailing: isSelected
                                        ? Icon(Icons.check,
                                            color: cs.primary, size: 24)
                                        : null,
                                    contentPadding:
                                        const EdgeInsets.symmetric(
                                      horizontal: 32,
                                      vertical: 8,
                                    ),
                                    onTap: () {
                                      widget.onTopicSelected(topic);
                                      Navigator.pop(ctx);
                                    },
                                  );
                                },
                              ),
                            ],
                          ),
                          if (categoryIndex < topicCategories.length - 1)
                            Divider(
                              height: 1,
                              color: cs.outlineVariant,
                              indent: 16,
                              endIndent: 16,
                            ),
                        ],
                      );
                    },
                  ),
                ),
              ],
            );
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final topicLabel = widget.selectedTopic?.title ?? 'Select topic';

    return GestureDetector(
      onTap: _showTopicPicker,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: cs.surfaceContainerLow,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: cs.outlineVariant),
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
