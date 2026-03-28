from pydantic import BaseModel


class LessonDTO(BaseModel):
    id: int
    title: str
    description: str
    level: str
    is_active: bool
