import 'package:flutter/material.dart';
import 'package:lingora_frontend/data/models/topic_data.dart';

class TopicPickerWidget extends StatelessWidget {
  final Function(Topic) onTopicSelected;

  const TopicPickerWidget({super.key, required this.onTopicSelected});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 300,
      child: GridView.builder(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 4,
        ),
        itemCount: topics.length,
        itemBuilder: (context, index) {
          final topic = topics[index];
          return GestureDetector(
            onTap: () => onTopicSelected(topic),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(topic.icon),
                Text(topic.title),
              ],
            ),
          );
        },
      ),
    );
  }
}
