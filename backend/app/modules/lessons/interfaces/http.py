from fastapi import APIRouter, Depends, HTTPException

from ..application.dtos import LessonDTO
from ..application.services import LessonService
from ..infrastructure.repo_memory import InMemoryLessonRepository
from ....shared.auth import get_current_user

router = APIRouter()
_service = LessonService(InMemoryLessonRepository())


@router.get("/", response_model=list[LessonDTO])
def list_lessons(current_user: str = Depends(get_current_user)) -> list[LessonDTO]:
    lessons = _service.list_lessons()
    return [
        LessonDTO(
            id=lesson.id,
            title=lesson.title,
            description=lesson.description,
            level=lesson.level,
            is_active=lesson.is_active,
        )
        for lesson in lessons
    ]


@router.get("/{lesson_id}", response_model=LessonDTO)
def get_lesson(
    lesson_id: int, current_user: str = Depends(get_current_user)
) -> LessonDTO:
    lesson = _service.get_lesson(lesson_id)
    if lesson is None:
        raise HTTPException(status_code=404, detail="Lesson not found")

    return LessonDTO(
        id=lesson.id,
        title=lesson.title,
        description=lesson.description,
        level=lesson.level,
        is_active=lesson.is_active,
    )
