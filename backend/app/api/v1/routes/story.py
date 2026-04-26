from datetime import datetime
import json
import re

import httpx
from fastapi import APIRouter, Depends, HTTPException
from pydantic import BaseModel
from sqlalchemy import Column, DateTime, Integer, String, func
from sqlalchemy.orm import Mapped, Session, mapped_column

from ....shared.auth import get_current_user
from ....shared.config import settings
from ....shared.db.base import Base
from ....shared.db.session import get_db
from .chat_history import ChatMessageModel

router = APIRouter()


_LANG_LABELS = {
    "en": "English",
    "zh-Hant": "Traditional Chinese",
    "ja": "Japanese",
    "ko": "Korean",
    "fr": "French",
    "de": "German",
    "es": "Spanish",
}

_LEVEL_BLURB = {
    "A1": "very simple vocabulary, only present tense, short sentences, the 500 most common words",
    "A2": "basic vocabulary, simple past/future, short concrete sentences, 1500 most common words",
    "B1": "everyday vocabulary with moderate complexity, 3000 common words, connectors and subordinate clauses",
    "B2": "varied vocabulary with complex structures including conditionals, passive voice, discourse markers",
    "C1": "advanced vocabulary, nuanced expressions, idioms, sophisticated grammar and abstract topics",
}

_GENRE_HINT = {
    "fantasy": "a fantasy world with magic, creatures, knights or wizards",
    "mystery": "a mystery with puzzles, clues, and a detective-style investigation",
    "romance": "a warm, lighthearted romance with believable characters",
    "scifi": "a science fiction setting with space, technology, or near-future themes",
    "slice_of_life": "everyday slice-of-life scenarios in familiar settings",
    "adventure": "an exciting adventure with travel, challenges, and discovery",
}


class StorySessionModel(Base):
    __tablename__ = "story_sessions"

    id: Mapped[int] = mapped_column(Integer, primary_key=True, autoincrement=True)
    username: Mapped[str] = mapped_column(String(50), nullable=False, index=True)
    target_language: Mapped[str] = mapped_column(String(30), default="en")
    native_language: Mapped[str] = mapped_column(String(30), default="en")
    level: Mapped[str] = mapped_column(String(10), default="A2")
    genre: Mapped[str] = mapped_column(String(30), default="fantasy")
    title: Mapped[str] = mapped_column(String(255), default="")
    created_at = Column(DateTime, server_default=func.now())
    updated_at = Column(DateTime, server_default=func.now(), onupdate=func.now())


class StartStoryRequest(BaseModel):
    genre: str = "fantasy"
    level: str = "A2"
    target_language: str | None = None
    native_language: str | None = None


class StoryScene(BaseModel):
    character: str
    dialogue: str
    choices: list[str]
    is_ending: bool = False


class StartStoryResponse(BaseModel):
    session_id: int
    title: str
    setting: str
    scene: StoryScene


class StepStoryRequest(BaseModel):
    session_id: int
    choice_index: int | None = None
    free_text: str | None = None


class StoryListItem(BaseModel):
    id: int
    title: str
    genre: str
    level: str
    target_language: str
    updated_at: datetime | None

    class Config:
        from_attributes = True


async def _ollama_chat(messages: list[dict], max_tokens: int, retries: int = 2) -> str:
    base_url = settings.llm_base_url.rstrip("/")
    url = f"{base_url}/api/chat"
    body = {
        "model": settings.llm_model,
        "messages": messages,
        "stream": False,
        "options": {"num_predict": max_tokens},
    }
    last_exc: Exception | None = None
    for _ in range(retries):
        try:
            async with httpx.AsyncClient(timeout=settings.llm_timeout_seconds) as client:
                response = await client.post(url, json=body)
                response.raise_for_status()
                data = response.json()
        except httpx.HTTPError as exc:
            detail = str(exc)
            if isinstance(exc, httpx.HTTPStatusError):
                detail = exc.response.text or str(exc)
            last_exc = HTTPException(status_code=502, detail=f"LLM error: {detail}")
            continue

        content = data.get("message", {}).get("content") or data.get("response") or ""
        if content.strip():
            return content.strip()
        last_exc = HTTPException(status_code=502, detail="Empty LLM response")
    raise last_exc  # type: ignore[misc]


def _parse_scene_json(raw: str) -> dict:
    """Extract JSON object from LLM response, tolerant to extra text."""
    m = re.search(r"\{[\s\S]*\}", raw)
    if not m:
        raise HTTPException(status_code=502, detail="Invalid scene format from LLM")
    try:
        return json.loads(m.group(0))
    except json.JSONDecodeError:
        raise HTTPException(status_code=502, detail="Malformed scene JSON")


def _system_prompt(genre: str, level: str, target_label: str, scene_num: int, total_scenes: int = 12) -> str:
    genre_hint = _GENRE_HINT.get(genre, "an engaging story")
    level_blurb = _LEVEL_BLURB.get(level.upper(), _LEVEL_BLURB["A2"])
    near_end = scene_num >= total_scenes - 2
    ending_hint = (
        "You are approaching the end of the story. Wrap it up in the next 1-2 scenes."
        if near_end else ""
    )
    return (
        f"You are an interactive fiction writer. Write a {genre_hint} in {target_label}. "
        f"Language level: CEFR {level} — use {level_blurb}. "
        "Each scene = 2-4 short sentences of dialogue or narration from ONE character. "
        "After the scene, provide exactly 3 very short action choices (under 8 words each) "
        "for the learner to pick what happens next. "
        f"{ending_hint} "
        "Respond ONLY with a JSON object, no markdown code fences, no extra commentary. "
        "Format: {\"character\": \"name\", \"dialogue\": \"...\", \"choices\": [\"c1\", \"c2\", \"c3\"], "
        "\"is_ending\": false}. "
        "Set is_ending to true ONLY on the final scene (then choices can be [])."
    )


@router.post("/story/start", response_model=StartStoryResponse)
async def start_story(
    payload: StartStoryRequest,
    current_user: str = Depends(get_current_user),
    db: Session = Depends(get_db),
) -> StartStoryResponse:
    target = payload.target_language or "en"
    native = payload.native_language or "en"
    level = (payload.level or "A2").upper()
    genre = payload.genre or "fantasy"
    target_label = _LANG_LABELS.get(target, target)

    sys_prompt = _system_prompt(genre, level, target_label, scene_num=1)
    user_prompt = (
        f"Start a brand new {genre} story. Include: a short title (keep it in {target_label}), "
        "a one-sentence setting description, introduce the main character with a name, "
        "then give the opening scene. "
        "Extend the JSON with extra fields: \"title\", \"setting\". "
        "Final format: {\"title\": \"...\", \"setting\": \"...\", \"character\": \"...\", "
        "\"dialogue\": \"...\", \"choices\": [\"c1\",\"c2\",\"c3\"], \"is_ending\": false}"
    )
    raw = await _ollama_chat(
        [
            {"role": "system", "content": sys_prompt},
            {"role": "user", "content": user_prompt},
        ],
        max_tokens=500,
    )
    data = _parse_scene_json(raw)

    session_row = StorySessionModel(
        username=current_user,
        target_language=target,
        native_language=native,
        level=level,
        genre=genre,
        title=str(data.get("title", "")).strip()[:255] or f"{genre.title()} story",
    )
    db.add(session_row)
    db.commit()
    db.refresh(session_row)

    scope = f"story:{session_row.id}"
    opening_text = (
        f"{data.get('character', '')}: {data.get('dialogue', '')}".strip().lstrip(":")
    )
    db.add(
        ChatMessageModel(
            username=current_user,
            scope_key=scope,
            role="assistant",
            content=opening_text,
        )
    )
    db.commit()

    choices = [str(c) for c in data.get("choices", []) if str(c).strip()][:3]
    return StartStoryResponse(
        session_id=session_row.id,
        title=session_row.title,
        setting=str(data.get("setting", "")),
        scene=StoryScene(
            character=str(data.get("character", "")),
            dialogue=str(data.get("dialogue", "")),
            choices=choices,
            is_ending=bool(data.get("is_ending", False)),
        ),
    )


@router.post("/story/step", response_model=StoryScene)
async def step_story(
    payload: StepStoryRequest,
    current_user: str = Depends(get_current_user),
    db: Session = Depends(get_db),
) -> StoryScene:
    session_row = (
        db.query(StorySessionModel)
        .filter(
            StorySessionModel.id == payload.session_id,
            StorySessionModel.username == current_user,
        )
        .first()
    )
    if session_row is None:
        raise HTTPException(status_code=404, detail="Story session not found")

    scope = f"story:{session_row.id}"
    history_rows = (
        db.query(ChatMessageModel)
        .filter(
            ChatMessageModel.username == current_user,
            ChatMessageModel.scope_key == scope,
        )
        .order_by(ChatMessageModel.id.asc())
        .all()
    )

    target_label = _LANG_LABELS.get(session_row.target_language, session_row.target_language)
    scene_num = sum(1 for r in history_rows if r.role == "assistant") + 1
    sys_prompt = _system_prompt(
        session_row.genre, session_row.level, target_label, scene_num=scene_num
    )

    messages: list[dict] = [{"role": "system", "content": sys_prompt}]
    for r in history_rows:
        messages.append({"role": r.role, "content": r.content})

    if payload.free_text and payload.free_text.strip():
        user_action = payload.free_text.strip()
    elif payload.choice_index is not None:
        # Inspect last assistant message for its choices — just label by index.
        user_action = f"[Choice {payload.choice_index + 1}]"
    else:
        raise HTTPException(status_code=400, detail="Provide choice_index or free_text")

    messages.append(
        {
            "role": "user",
            "content": (
                f"The learner picks: {user_action}. Continue the story with the next scene. "
                "Respond ONLY with the JSON scene object as instructed."
            ),
        }
    )

    raw = await _ollama_chat(messages, max_tokens=400)
    data = _parse_scene_json(raw)

    # Persist
    db.add(
        ChatMessageModel(
            username=current_user,
            scope_key=scope,
            role="user",
            content=user_action,
        )
    )
    scene_text = (
        f"{data.get('character', '')}: {data.get('dialogue', '')}".strip().lstrip(":")
    )
    db.add(
        ChatMessageModel(
            username=current_user,
            scope_key=scope,
            role="assistant",
            content=scene_text,
        )
    )
    session_row.updated_at = func.now()
    db.commit()

    choices = [str(c) for c in data.get("choices", []) if str(c).strip()][:3]
    is_ending = bool(data.get("is_ending", False))
    return StoryScene(
        character=str(data.get("character", "")),
        dialogue=str(data.get("dialogue", "")),
        choices=[] if is_ending else choices,
        is_ending=is_ending,
    )


@router.get("/story/sessions", response_model=list[StoryListItem])
def list_sessions(
    current_user: str = Depends(get_current_user),
    db: Session = Depends(get_db),
) -> list[StoryListItem]:
    rows = (
        db.query(StorySessionModel)
        .filter(StorySessionModel.username == current_user)
        .order_by(StorySessionModel.updated_at.desc())
        .all()
    )
    return [StoryListItem.model_validate(r) for r in rows]


@router.delete("/story/sessions/{session_id}")
def delete_session(
    session_id: int,
    current_user: str = Depends(get_current_user),
    db: Session = Depends(get_db),
) -> dict:
    row = (
        db.query(StorySessionModel)
        .filter(
            StorySessionModel.id == session_id,
            StorySessionModel.username == current_user,
        )
        .first()
    )
    if row is None:
        raise HTTPException(status_code=404, detail="Story session not found")
    scope = f"story:{row.id}"
    db.query(ChatMessageModel).filter(
        ChatMessageModel.username == current_user,
        ChatMessageModel.scope_key == scope,
    ).delete()
    db.delete(row)
    db.commit()
    return {"status": "deleted"}
