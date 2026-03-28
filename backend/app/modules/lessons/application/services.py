from typing import Protocol

from ..domain.models import Lesson


class LessonRepository(Protocol):
    def list_lessons(self) -> list[Lesson]:
        ...

    def get_lesson(self, lesson_id: int) -> Lesson | None:
        ...


class LessonService:
    def __init__(self, repo: LessonRepository) -> None:
        self._repo = repo

    def list_lessons(self) -> list[Lesson]:
        return self._repo.list_lessons()

    def get_lesson(self, lesson_id: int) -> Lesson | None:
        return self._repo.get_lesson(lesson_id)
