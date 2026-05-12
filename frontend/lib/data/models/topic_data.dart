import 'package:flutter/material.dart';

class Topic {
  final String id;
  final String title;
  final IconData icon;

  Topic({required this.id, required this.title, required this.icon});
}

final List<Topic> topics = [
  Topic(id: 'daily_life', title: 'Daily Life', icon: Icons.person),
  Topic(id: 'travel', title: 'Travel', icon: Icons.airplanemode_active),
  Topic(id: 'work', title: 'Work', icon: Icons.work),
  Topic(id: 'education', title: 'Education', icon: Icons.school),
  Topic(id: 'health', title: 'Health', icon: Icons.favorite),
  Topic(id: 'food', title: 'Food', icon: Icons.restaurant),
  Topic(id: 'shopping', title: 'Shopping', icon: Icons.shopping_cart),
  Topic(id: 'entertainment', title: 'Entertainment', icon: Icons.movie),
  Topic(id: 'technology', title: 'Technology', icon: Icons.devices),
  Topic(id: 'finance', title: 'Finance', icon: Icons.attach_money),
  Topic(id: 'relationships', title: 'Relationships', icon: Icons.group),
  Topic(id: 'art_and_culture', title: 'Art and Culture', icon: Icons.palette),
  Topic(id: 'sports', title: 'Sports', icon: Icons.sports_soccer),
  Topic(id: 'hobbies', title: 'Hobbies', icon: Icons.toys),
  Topic(id: 'social_media', title: 'Social Media', icon: Icons.public),
];
