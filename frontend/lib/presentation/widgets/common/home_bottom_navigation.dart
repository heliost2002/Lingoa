import 'package:flutter/material.dart';

class HomeBottomNavigation extends StatelessWidget {
  const HomeBottomNavigation({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.translate,
    required this.currentLessonTitle,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;
  final String Function(String key) translate;
  final String? currentLessonTitle;

  @override
  Widget build(BuildContext context) {
    final learnMode = currentIndex == 2 || currentIndex == 3;
    final isGeneralTab = currentIndex == 4;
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
            if (!isGeneralTab)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
                child: Container(
                  width: double.infinity,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    gradient: LinearGradient(
                      colors: learnMode
                          ? const [Color(0xFFE04378), Color(0xFFBF004A)]
                          : const [Color(0xFF3169EA), Color(0xFF1E50C5)],
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        learnMode
                            ? translate('continue_course')
                            : translate('current_lesson'),
                        style: TextStyle(
                          color: learnMode
                              ? const Color(0xFFFFD2E4)
                              : const Color(0xFFBBCCFF),
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        learnMode
                            ? translate('lesson_greetings')
                            : (currentLessonTitle ??
                                translate('talking_hometowns')),
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 20,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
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
