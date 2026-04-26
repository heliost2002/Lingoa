import logging

from fastapi import FastAPI
from fastapi import HTTPException
from fastapi.middleware.cors import CORSMiddleware
from sqlalchemy import text

from .api.v1.routes.auth import router as auth_router
from .api.v1.routes.lessons import router as lessons_router
from .api.v1.routes.chat import router as chat_router
from .api.v1.routes.vocabulary import router as vocabulary_router
from .api.v1.routes.chat_history import router as chat_history_router
from .api.v1.routes.story import router as story_router, ensure_seed_stories
from .shared.config import settings
from .shared.db.base import Base
from .shared.db.session import SessionLocal, engine, ping_db

app = FastAPI(title=settings.app_name, debug=settings.debug)
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=False,
    allow_methods=["*"],
    allow_headers=["*"],
)
app.include_router(auth_router, prefix="/api/v1")
app.include_router(lessons_router, prefix="/api/v1")
app.include_router(chat_router, prefix="/api/v1", tags=["chat"])
app.include_router(vocabulary_router, prefix="/api/v1", tags=["vocabulary"])
app.include_router(chat_history_router, prefix="/api/v1", tags=["chat-history"])
app.include_router(story_router, prefix="/api/v1", tags=["story"])


@app.on_event("startup")
def _create_tables() -> None:
    try:
        with engine.connect() as connection:
            connection.execute(text("SELECT 1"))
        Base.metadata.create_all(bind=engine)
        connection.execute(
            text(
                "ALTER TABLE users ADD COLUMN IF NOT EXISTS native_language VARCHAR(30)"
            )
        )
        connection.execute(
            text(
                "ALTER TABLE users ADD COLUMN IF NOT EXISTS target_language VARCHAR(30)"
            )
        )
        connection.execute(
            text(
                "ALTER TABLE users ADD COLUMN IF NOT EXISTS is_onboarded BOOLEAN DEFAULT FALSE"
            )
        )
        connection.execute(
            text(
                "ALTER TABLE story_sessions ADD COLUMN IF NOT EXISTS full_text TEXT DEFAULT ''"
            )
        )
        connection.execute(
            text(
                "ALTER TABLE story_sessions ADD COLUMN IF NOT EXISTS author VARCHAR(100) DEFAULT ''"
            )
        )
        connection.execute(
            text(
                "ALTER TABLE story_sessions ADD COLUMN IF NOT EXISTS word_count INTEGER DEFAULT 0"
            )
        )
        connection.execute(
            text(
                "ALTER TABLE story_sessions ADD COLUMN IF NOT EXISTS is_public BOOLEAN DEFAULT FALSE"
            )
        )
        connection.commit()
    except Exception as exc:
        logging.warning("DB not ready: %s", exc)

    try:
        with SessionLocal() as db:
            ensure_seed_stories(db)
    except Exception as exc:
        logging.warning("Seed stories skipped: %s", exc)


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
