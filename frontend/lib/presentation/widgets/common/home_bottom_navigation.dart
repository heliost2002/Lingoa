import 'package:flutter/material.dart';

class HomeBottomNavigation extends StatelessWidget {
  const HomeBottomNavigation({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.translate,
    required this.hideFeedback,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;
  final String Function(String key) translate;
  final bool hideFeedback;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: cs.surface,
        border: const Border(top: BorderSide(color: Color(0xFFE6E8EF))),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (!hideFeedback)
              Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.orange.shade100,
                ),
                child: Text(
                  switch (currentIndex) {
                    0 => translate('feedback_conversation'),
                    1 => translate('feedback_story'),
                    2 => translate('feedback_learn'),
                    3 => translate('feedback_revised'),
                    4 => translate('feedback_general'),
                    _ => '',
                  },
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.deepOrange.shade700,
                      ),
                ),
              ),
            BottomNavigationBar(
              currentIndex: currentIndex,
              onTap: onTap,
              type: BottomNavigationBarType.fixed,
              showUnselectedLabels: true,
              selectedItemColor: Colors.deepOrange,
              unselectedItemColor: Colors.orange.shade200,
              backgroundColor: Colors.orange.shade50,
              elevation: 0,
              items: [
                BottomNavigationBarItem(
                  icon: const Icon(Icons.chat_bubble_outline),
                  activeIcon: const Icon(Icons.chat_bubble),
                  label: translate('tab_conversation'),
                ),
                BottomNavigationBarItem(
                  icon: const Icon(Icons.auto_stories_outlined),
                  activeIcon: const Icon(Icons.auto_stories),
                  label: translate('tab_story'),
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
