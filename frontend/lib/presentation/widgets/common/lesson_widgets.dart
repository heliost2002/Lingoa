import 'package:flutter/material.dart';

Widget levelTab(BuildContext context, String level, String label, bool selected) {
  final cs = Theme.of(context).colorScheme;

  return Expanded(
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 18),
      decoration: BoxDecoration(
        color: selected ? cs.primary : Colors.transparent,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        children: [
          Text(
            level,
            style: TextStyle(
              color: selected ? cs.onPrimary : cs.onSurface,
              fontSize: 24 / 1.2,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: TextStyle(
              color: selected ? cs.onPrimary.withValues(alpha: 0.85) : cs.onSurface,
              fontSize: 19,
            ),
          ),
        ],
      ),
    ),
  );
}

Widget lessonItem({
  required BuildContext context,
  required String number,
  required String title,
  required String desc,
  required bool active,
  VoidCallback? onTap,
}) {
  final cs = Theme.of(context).colorScheme;
  final titleColor = active ? cs.primary : cs.onSurfaceVariant;
  final bodyColor = active ? cs.onSurface : cs.onSurfaceVariant;

  return InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(14),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 40,
          height: 40,
          margin: const EdgeInsets.only(top: 4),
          decoration: BoxDecoration(
            color: active ? cs.primary : cs.outline,
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: Text(
            number,
            style: TextStyle(
              color: cs.onPrimary,
              fontWeight: FontWeight.w700,
              fontSize: 20,
            ),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  color: titleColor,
                  fontSize: 45 / 2,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                desc,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: bodyColor,
                  fontSize: 26 / 1.5,
                  height: 1.34,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
