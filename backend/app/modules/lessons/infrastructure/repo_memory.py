from ..domain.models import Lesson


class InMemoryLessonRepository:
    def __init__(self) -> None:
        self._items = [
            Lesson(
                id=1,
                title="Greetings and Introductions",
                description=(
                    "Welcome to our German lesson on Greetings and Introductions! "
                    "Mastering these basic expressions will help you start conversations naturally."
                ),
                level="A1",
                is_active=True,
            ),
            Lesson(
                id=2,
                title="Personal Pronouns",
                description=(
                    "In this German lesson, English speakers will learn about personal pronouns "
                    "such as ich, du, er and how they are used in everyday speech."
                ),
                level="A1",
                is_active=True,
            ),
            Lesson(
                id=3,
                title="Present Tense Verbs",
                description=(
                    "Master the art of expressing actions and states in the present moment "
                    "with our German present tense verbs lesson."
                ),
                level="A1",
                is_active=False,
            ),
        ]

    def list_lessons(self) -> list[Lesson]:
        return list(self._items)

    def get_lesson(self, lesson_id: int) -> Lesson | None:
        for lesson in self._items:
            if lesson.id == lesson_id:
                return lesson
        return None
