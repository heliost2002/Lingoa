from fastapi import APIRouter

from ....modules.lessons.interfaces.http import router as lessons_router

router = APIRouter()
router.include_router(lessons_router, prefix="/lessons", tags=["lessons"])
