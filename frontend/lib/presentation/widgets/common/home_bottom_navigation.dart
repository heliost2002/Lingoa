import 'package:flutter/material.dart';

class HomeBottomNavigation extends StatelessWidget {
  const HomeBottomNavigation({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.translate,
    required this.currentLessonTitle,
    required this.academicTabTitle,
    required this.learnTabTitle,
    required this.hideFeedback,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;
  final String Function(String key) translate;
  final String? currentLessonTitle;
  final String? academicTabTitle;
  final String? learnTabTitle;
  final bool hideFeedback;

  @override
  Widget build(BuildContext context) {
    final isNotCourseTab = currentIndex == 4 || currentIndex == 3;
    final cs = Theme.of(context).colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: cs.surface,
        border: Border(top: BorderSide(color: cs.outlineVariant)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (!hideFeedback && !isNotCourseTab) ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
                child: Container(
                  width: double.infinity,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    gradient: const LinearGradient(
                      colors: [Color(0xFF3169EA), Color(0xFF1E50C5)],
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        switch (currentIndex) {
                          0 =>
                            currentLessonTitle ?? translate('current_lesson'),
                          1 => academicTabTitle ?? translate('tab_academic'),
                          2 => learnTabTitle ?? translate('tab_learn'),
                          _ => '',
                        },
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const Icon(Icons.play_arrow, color: Colors.white),
                    ],
                  ),
                ),
              )
            ],
            BottomNavigationBar(
              currentIndex: currentIndex,
              onTap: onTap,
              type: BottomNavigationBarType.fixed,
              showUnselectedLabels: true,
              selectedItemColor: cs.primary,
              unselectedItemColor: cs.onSurfaceVariant,
              backgroundColor: cs.surface,
              elevation: 0,
              items: [
                BottomNavigationBarItem(
                  icon: const Icon(Icons.chat_bubble_outline),
                  activeIcon: const Icon(Icons.chat_bubble),
                  label: translate('tab_conversation'),
                ),
                BottomNavigationBarItem(
                  icon: const Icon(Icons.school_outlined),
                  activeIcon: const Icon(Icons.school),
                  label: translate('tab_academic'),
                ),
                BottomNavigationBarItem(
                  icon: const Icon(Icons.person_outline),
                  activeIcon: const Icon(Icons.person),
                  label: translate('tab_learn'),
                ),
                BottomNavigationBarItem(
                  icon: const Icon(Icons.auto_fix_high_outlined),
                  activeIcon: const Icon(Icons.auto_fix_high),
                  label: translate('tab_revised'),
                ),
                BottomNavigationBarItem(
                  icon: const Icon(Icons.account_circle_outlined),
                  activeIcon: const Icon(Icons.account_circle),
                  label: translate('tab_general'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
