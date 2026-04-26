from datetime import datetime
import json
import re

import httpx
from fastapi import APIRouter, Depends, HTTPException
from pydantic import BaseModel
from sqlalchemy import (
    Boolean,
    Column,
    DateTime,
    Integer,
    String,
    Text,
    func,
)
from sqlalchemy.orm import Mapped, Session, mapped_column

from ....shared.auth import get_current_user
from ....shared.config import settings
from ....shared.db.base import Base
from ....shared.db.session import get_db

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

_LEVEL_WORDS = {
    "A1": (100, 250),
    "A2": (200, 400),
    "B1": (350, 600),
    "B2": (500, 800),
    "C1": (700, 1100),
}

_LEVEL_BLURB = {
    "A1": "very simple vocabulary, only present tense, short sentences, the 500 most common words",
    "A2": "basic vocabulary, simple past/future, short concrete sentences, 1500 most common words",
    "B1": "everyday vocabulary with moderate complexity, 3000 common words",
    "B2": "varied vocabulary with complex structures including conditionals, passive voice",
    "C1": "advanced vocabulary, nuanced expressions, idioms, sophisticated grammar",
}

_GENRE_HINT = {
    "fantasy": "a fantasy tale with magic, creatures, or heroes",
    "mystery": "a mystery with clues, suspense, and a satisfying reveal",
    "romance": "a warm, lighthearted romance",
    "scifi": "a science fiction story with technology or future themes",
    "slice_of_life": "an everyday slice-of-life scenario",
    "adventure": "an exciting adventure with travel and challenges",
}


class StoryModel(Base):
    __tablename__ = "story_sessions"

    id: Mapped[int] = mapped_column(Integer, primary_key=True, autoincrement=True)
    username: Mapped[str] = mapped_column(String(50), nullable=False, index=True)
    target_language: Mapped[str] = mapped_column(String(30), default="en")
    native_language: Mapped[str] = mapped_column(String(30), default="en")
    level: Mapped[str] = mapped_column(String(10), default="A2")
    genre: Mapped[str] = mapped_column(String(30), default="fantasy")
    title: Mapped[str] = mapped_column(String(255), default="")
    author: Mapped[str] = mapped_column(String(100), default="")
    full_text: Mapped[str] = mapped_column(Text, default="")
    word_count: Mapped[int] = mapped_column(Integer, default=0)
    is_public: Mapped[bool] = mapped_column(Boolean, default=False)
    created_at = Column(DateTime, server_default=func.now())
    updated_at = Column(DateTime, server_default=func.now(), onupdate=func.now())


class GenerateStoryRequest(BaseModel):
    prompt: str | None = None
    genre: str = "fantasy"
    level: str = "A2"
    target_language: str | None = None
    native_language: str | None = None
    is_public: bool = False


class StorySummary(BaseModel):
    id: int
    title: str
    author: str
    genre: str
    level: str
    target_language: str
    word_count: int
    is_public: bool
    updated_at: datetime | None

    class Config:
        from_attributes = True


class StoryFull(BaseModel):
    id: int
    title: str
    author: str
    genre: str
    level: str
    target_language: str
    native_language: str
    content: str
    word_count: int
    is_public: bool

    class Config:
        from_attributes = True


async def _ollama_chat(
    messages: list[dict],
    max_tokens: int,
    retries: int = 2,
    per_attempt_timeout: int | None = None,
) -> str:
    base_url = settings.llm_base_url.rstrip("/")
    url = f"{base_url}/api/chat"
    body = {
        "model": settings.llm_model,
        "messages": messages,
        "stream": False,
        "options": {"num_predict": max_tokens},
    }
    timeout = per_attempt_timeout or settings.llm_timeout_seconds
    last_exc: Exception | None = None
    for _ in range(retries):
        try:
            async with httpx.AsyncClient(timeout=timeout) as client:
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


def _parse_story_json(raw: str) -> dict:
    # Detect HTML error page (nginx 502/504) bubbling through
    lowered = raw.lstrip().lower()
    if lowered.startswith("<!doctype") or lowered.startswith("<html"):
        raise HTTPException(
            status_code=504,
            detail="Upstream gateway timed out while generating the story. Please try again in a moment.",
        )

    # Strip markdown code fences if present
    cleaned = raw.strip()
    fence = re.match(r"^```(?:json)?\s*([\s\S]*?)\s*```\s*$", cleaned)
    if fence:
        cleaned = fence.group(1).strip()

    m = re.search(r"\{[\s\S]*\}", cleaned)
    if not m:
        # Final fallback: try to extract title from first line + rest as content
        first_line = cleaned.split("\n", 1)
        if len(first_line) == 2:
            return {"title": first_line[0].strip(), "content": first_line[1].strip()}
        raise HTTPException(status_code=502, detail="Invalid story format from LLM")

    snippet = m.group(0)
    try:
        return json.loads(snippet)
    except json.JSONDecodeError:
        pass

    # Escape raw newlines inside string values (common LLM mistake)
    try:
        escaped = _escape_newlines_in_strings(snippet)
        return json.loads(escaped)
    except json.JSONDecodeError:
        pass

    # Last resort: extract title + content via regex tolerant to multiline
    title_match = re.search(r'"title"\s*:\s*"([^"]*)"', snippet)
    content_match = re.search(
        r'"content"\s*:\s*"([\s\S]*?)"\s*[,}]', snippet
    )
    if content_match:
        return {
            "title": title_match.group(1) if title_match else "",
            "content": content_match.group(1).replace('\\"', '"').replace("\\n", "\n"),
        }
    raise HTTPException(status_code=502, detail="Malformed story JSON")


def _escape_newlines_in_strings(text: str) -> str:
    """Escape literal newlines/tabs inside JSON string values (between quotes)."""
    out = []
    in_str = False
    escape = False
    for ch in text:
        if escape:
            out.append(ch)
            escape = False
            continue
        if ch == "\\":
            out.append(ch)
            escape = True
            continue
        if ch == '"':
            in_str = not in_str
            out.append(ch)
            continue
        if in_str and ch == "\n":
            out.append("\\n")
            continue
        if in_str and ch == "\r":
            out.append("\\r")
            continue
        if in_str and ch == "\t":
            out.append("\\t")
            continue
        out.append(ch)
    return "".join(out)


_UNICODE_ESCAPE_RE = re.compile(r"\\u([0-9a-fA-F]{4})")


def _decode_unicode_escapes(text: str) -> str:
    """Replace literal \\uXXXX sequences with real Unicode characters."""
    if "\\u" not in text:
        return text

    def replace(match: re.Match) -> str:
        try:
            return chr(int(match.group(1), 16))
        except (ValueError, OverflowError):
            return match.group(0)

    return _UNICODE_ESCAPE_RE.sub(replace, text)


def _count_words(text: str, lang: str) -> int:
    # CJK: count characters; Latin/Korean: count whitespace tokens
    if lang in ("zh-Hant", "ja"):
        return len([c for c in text if c.strip()])
    return len([w for w in text.split() if w.strip()])


@router.post("/story/generate", response_model=StoryFull)
async def generate_story(
    payload: GenerateStoryRequest,
    current_user: str = Depends(get_current_user),
    db: Session = Depends(get_db),
) -> StoryFull:
    target = payload.target_language or "en"
    native = payload.native_language or "en"
    level = (payload.level or "A2").upper()
    genre = payload.genre or "fantasy"
    target_label = _LANG_LABELS.get(target, target)
    genre_hint = _GENRE_HINT.get(genre, "an engaging story")
    level_blurb = _LEVEL_BLURB.get(level, _LEVEL_BLURB["A2"])
    low, high = _LEVEL_WORDS.get(level, _LEVEL_WORDS["A2"])

    topic = (payload.prompt or "").strip()
    topic_line = f"The learner wants a story about: {topic}. " if topic else ""

    sys_prompt = (
        f"You are a bilingual graded reader author. Write {genre_hint} as a "
        f"complete short story in {target_label}. "
        f"Use {level_blurb}. "
        f"Target length: between {low} and {high} words. "
        "Make the story engaging with a clear beginning, middle, and end. "
        "Include some dialogue. Do not include choices or branching. "
        f"{topic_line}"
        "Output ONLY a single JSON object. No markdown, no code fences, "
        "no explanations, no text before or after the JSON. "
        "Write all non-ASCII characters (Japanese kanji/kana, Chinese hanzi, "
        "Korean hangul, accented letters) DIRECTLY in the JSON strings. "
        "Do NOT escape them as \\uXXXX sequences. "
        "The JSON must have exactly two fields:\n"
        "  - title: a short catchy title string in the target language (not empty)\n"
        "  - content: the full story text as ONE string, using \\n\\n between paragraphs\n"
        "Example of the EXACT output shape for Japanese:\n"
        '{"title": "カフェの一日", "content": "アンナはカフェに入った。\\n\\nコーヒーを注文した。"}\n'
        "Begin the JSON now:"
    )
    # Allow ~2x tokens per word + JSON wrapper overhead, with a generous minimum.
    predict_budget = max(800, high * 2 + 300)
    raw = await _ollama_chat(
        [
            {"role": "system", "content": sys_prompt},
            {"role": "user", "content": "Write the story JSON now."},
        ],
        max_tokens=predict_budget,
        retries=1,
        per_attempt_timeout=max(180, settings.llm_timeout_seconds),
    )
    data = _parse_story_json(raw)

    title = str(data.get("title", "")).strip()[:255]
    content = str(data.get("content", "")).strip()

    # LLM sometimes emits literal \uXXXX escape sequences (double-escaped)
    # instead of real Unicode characters. Decode them back.
    title = _decode_unicode_escapes(title)
    content = _decode_unicode_escapes(content)

    # Reject if LLM leaked its own instructions/placeholders into title
    if title.startswith("{") or '"title"' in title or "..." in title:
        title = ""

    if not title:
        pretty_genre = genre.replace("_", " ").title()
        title = f"A {level} {pretty_genre} Story"

    if not content or len(content) < 20:
        raise HTTPException(
            status_code=502,
            detail="Story content was empty or too short. Please try again.",
        )

    row = StoryModel(
        username=current_user,
        target_language=target,
        native_language=native,
        level=level,
        genre=genre,
        title=title,
        author=current_user,
        full_text=content,
        word_count=_count_words(content, target),
        is_public=bool(payload.is_public),
    )
    db.add(row)
    db.commit()
    db.refresh(row)
    return StoryFull(
        id=row.id,
        title=row.title,
        author=row.author,
        genre=row.genre,
        level=row.level,
        target_language=row.target_language,
        native_language=row.native_language,
        content=row.full_text,
        word_count=row.word_count,
        is_public=row.is_public,
    )


@router.get("/story/public", response_model=list[StorySummary])
def list_public_stories(
    target_language: str | None = None,
    current_user: str = Depends(get_current_user),
    db: Session = Depends(get_db),
) -> list[StorySummary]:
    q = db.query(StoryModel).filter(StoryModel.is_public.is_(True))
    if target_language:
        q = q.filter(StoryModel.target_language == target_language)
    rows = q.order_by(StoryModel.updated_at.desc()).all()
    return [StorySummary.model_validate(r) for r in rows]


@router.get("/story/mine", response_model=list[StorySummary])
def list_my_stories(
    current_user: str = Depends(get_current_user),
    db: Session = Depends(get_db),
) -> list[StorySummary]:
    rows = (
        db.query(StoryModel)
        .filter(StoryModel.username == current_user)
        .order_by(StoryModel.updated_at.desc())
        .all()
    )
    return [StorySummary.model_validate(r) for r in rows]


@router.get("/story/{story_id}", response_model=StoryFull)
def get_story(
    story_id: int,
    current_user: str = Depends(get_current_user),
    db: Session = Depends(get_db),
) -> StoryFull:
    row = db.query(StoryModel).filter(StoryModel.id == story_id).first()
    if row is None:
        raise HTTPException(status_code=404, detail="Story not found")
    if not row.is_public and row.username != current_user:
        raise HTTPException(status_code=403, detail="Forbidden")
    return StoryFull(
        id=row.id,
        title=row.title,
        author=row.author,
        genre=row.genre,
        level=row.level,
        target_language=row.target_language,
        native_language=row.native_language,
        content=row.full_text,
        word_count=row.word_count,
        is_public=row.is_public,
    )


@router.delete("/story/{story_id}")
def delete_story(
    story_id: int,
    current_user: str = Depends(get_current_user),
    db: Session = Depends(get_db),
) -> dict:
    row = (
        db.query(StoryModel)
        .filter(StoryModel.id == story_id, StoryModel.username == current_user)
        .first()
    )
    if row is None:
        raise HTTPException(status_code=404, detail="Story not found")
    db.delete(row)
    db.commit()
    return {"status": "deleted"}


# --- Seed data ---

_SEED_STORIES = [
    {
        "title": "The Face That Doesn't Appear",
        "author": "Lingoa",
        "genre": "mystery",
        "level": "A2",
        "target_language": "ja",
        "native_language": "en",
        "full_text": (
            "リナは新しいスマホを買った。\n"
            "カメラがとてもいい。\n\n"
            "リナ：「いっぱい写真とろう。」\n\n"
            "その日、友だちと写真をとった。\n"
            "三人で、ピース。\n"
            "パシャ。\n\n"
            "でも――\n"
            "写真を見て、リナは止まった。\n\n"
            "リナ：「あれ？」\n\n"
            "自分の顔が、写っていない。\n"
            "ほかの二人は、ちゃんと写っている。\n\n"
            "次の日、家でもう一度とった。\n"
            "母と弟と。\n"
            "やっぱり、自分の顔だけない。\n\n"
            "夜、ベッドで、リナは考えた。\n"
            "「新しいスマホ、変なのかな。」\n\n"
            "でも、窓の向こうに、\n"
            "だれかが静かに、こちらを見ていた。"
        ),
    },
    {
        "title": "The Little Robot in the Garden",
        "author": "Lingoa",
        "genre": "slice_of_life",
        "level": "A1",
        "target_language": "en",
        "native_language": "en",
        "full_text": (
            "Mia loves her garden. Every morning she waters the flowers.\n\n"
            "One day she finds a small robot under a rose bush.\n"
            "\"Hello,\" she says. \"Who are you?\"\n\n"
            "The robot blinks blue lights.\n"
            "\"I am Tom,\" it says. \"I help plants.\"\n\n"
            "Mia smiles. She gives Tom a drop of water.\n"
            "\"Can you stay?\" she asks.\n\n"
            "\"Yes,\" Tom says. \"We can be friends.\"\n\n"
            "Now every day Mia and Tom take care of the garden.\n"
            "The flowers are happy, and so are they."
        ),
    },
    {
        "title": "Le café du dimanche",
        "author": "Lingoa",
        "genre": "slice_of_life",
        "level": "A2",
        "target_language": "fr",
        "native_language": "en",
        "full_text": (
            "Chaque dimanche, Claire va au petit café à côté de la gare.\n"
            "Elle commande toujours un café au lait et un croissant.\n\n"
            "Un dimanche, il pleut beaucoup. Le café est presque vide.\n"
            "Un homme entre et s'assoit en face d'elle.\n\n"
            "« Est-ce que je peux lire votre journal ? » demande-t-il.\n"
            "« Bien sûr, » répond Claire.\n\n"
            "Ils parlent pendant une heure. Il s'appelle Paul et il adore les livres.\n"
            "Le dimanche suivant, Paul est là, avec deux cafés au lait.\n"
            "« Cette fois, c'est moi qui invite, » dit-il en souriant."
        ),
    },
]


def ensure_seed_stories(db: Session) -> None:
    """Insert public demo stories if they don't already exist (keyed by title)."""
    existing_titles = {
        t for (t,) in db.query(StoryModel.title)
        .filter(StoryModel.is_public.is_(True))
        .all()
    }
    inserted = False
    for s in _SEED_STORIES:
        if s["title"] in existing_titles:
            continue
        row = StoryModel(
            username="system",
            target_language=s["target_language"],
            native_language=s["native_language"],
            level=s["level"],
            genre=s["genre"],
            title=s["title"],
            author=s["author"],
            full_text=s["full_text"],
            word_count=_count_words(s["full_text"], s["target_language"]),
            is_public=True,
        )
        db.add(row)
        inserted = True
    if inserted:
        db.commit()
