from fastapi import FastAPI
from fastapi import HTTPException

from .api.v1.routes.lessons import router as lessons_router
from .shared.config import settings
from .shared.db.session import ping_db

app = FastAPI(title=settings.app_name, debug=settings.debug)
app.include_router(lessons_router, prefix="/api/v1")


@app.get("/health")
def health() -> dict[str, str]:
    return {"status": "ok"}


@app.get("/health/db")
def health_db() -> dict[str, str]:
    try:
        ping_db()
        return {"status": "ok"}
    except Exception as exc:  # pragma: no cover
        raise HTTPException(status_code=500, detail=f"DB error: {exc}") from exc


@app.get("/lessons/today")
def lesson_today() -> dict:
    return {
        "title": "Meeting New People",
        "description": "Discuss how to introduce yourself and ask for someone's name in a conversational setting.",
        "progress": "1/15",
        "next_speaking": "Talking About Hometowns",
    }
