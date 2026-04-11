import 'package:flutter/material.dart';

class AcademicTabPage extends StatefulWidget {
  const AcademicTabPage({super.key});

  @override
  State<AcademicTabPage> createState() => _AcademicTabPageState();
}

class _AcademicTabPageState extends State<AcademicTabPage> {
  final List<String> _items = const [
    'Academic Writing',
    'Research Methods',
    'Presentation Skills',
  ];

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            decoration: BoxDecoration(
              color: const Color(0xFFE9EAEC),
              borderRadius: BorderRadius.circular(18),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 7),
            child: const Text(
              'Academic',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 20),
            ),
          ),
          const SizedBox(height: 16),
          ..._items.map(
            (title) => ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(
                title,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () {},
            ),
          ),
          const SizedBox(height: 80),
        ],
      ),
    );
  }
}
