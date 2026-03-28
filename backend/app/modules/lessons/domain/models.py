from dataclasses import dataclass


@dataclass(frozen=True)
class Lesson:
    id: int
    title: str
    description: str
    level: str
    is_active: bool = True
