part of lingora_frontend;

extension _LessonWidgets on _HomeScreenState {
  Widget levelTab(String level, String label, bool selected) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 18),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFF1232B6) : Colors.transparent,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Column(
          children: [
            Text(
              level,
              style: TextStyle(
                color: selected ? Colors.white : Colors.black,
                fontSize: 24 / 1.2,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              style: TextStyle(
                color: selected ? const Color(0xFFDDE5FF) : const Color(0xFF1A1D23),
                fontSize: 19,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget lessonItem({
    required String number,
    required String title,
    required String desc,
    required bool active,
  }) {
    final titleColor = active ? const Color(0xFF1550B0) : const Color(0xFF8D9097);
    final bodyColor = active ? const Color(0xFF21262D) : const Color(0xFFB6B9BF);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 40,
          height: 40,
          margin: const EdgeInsets.only(top: 4),
          decoration: BoxDecoration(
            color: active ? const Color(0xFF1352BB) : const Color(0xFFA9ADB4),
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: Text(
            number,
            style: const TextStyle(
              color: Colors.white,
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
    );
  }

}
