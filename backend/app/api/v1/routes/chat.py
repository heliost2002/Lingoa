from typing import Literal

import httpx
from fastapi import APIRouter, Depends, HTTPException
from pydantic import BaseModel
from sqlalchemy.orm import Session

from ....modules.auth.infrastructure.repo_sql import SqlUserRepository
from ....shared.auth import get_current_user
from ....shared.config import settings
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


class ChatMessage(BaseModel):
    role: Literal["user", "assistant", "system"]
    content: str


class ChatRequest(BaseModel):
    prompt: str
    history: list[ChatMessage] = []
    native_language: str | None = None
    target_language: str | None = None


class ChatResponse(BaseModel):
    reply: str


@router.post("/chat", response_model=ChatResponse)
async def chat(
    payload: ChatRequest,
    current_user: str = Depends(get_current_user),
    db: Session = Depends(get_db),
) -> ChatResponse:
    if not payload.prompt.strip():
        raise HTTPException(status_code=400, detail="Prompt is empty")

    messages = []
    if settings.llm_system_prompt.strip():
        messages.append(
            {"role": "system", "content": settings.llm_system_prompt.strip()}
        )

    user = SqlUserRepository(db).get_by_username(current_user)
    if user is None:
        raise HTTPException(status_code=404, detail="User not found")

    target = user.target_language or payload.target_language or "en"
    native = user.native_language or payload.native_language or "en"
    target_label = _LANG_LABELS.get(target, target)
    native_label = _LANG_LABELS.get(native, native)
    tutor_prompt = (
        "You are a language tutor. "
        f"The learner native language is '{native_label}'. "
        f"The learner target language is '{target_label}'. "
        "For every user input, always answer ONLY in the target language. "
        "First line: rewrite the user's latest message naturally in the target language. "
        "Second line onward: reply to the user in the target language in 1-3 concise sentences. "
        "Do not use other languages."
    )
    messages.append({"role": "system", "content": tutor_prompt})
    messages.extend([m.model_dump() for m in payload.history])
    messages.append({"role": "user", "content": payload.prompt})

    base_url = settings.llm_base_url.rstrip("/")
    url = f"{base_url}/api/chat"
    body = {
        "model": settings.llm_model,
        "messages": messages,
        "stream": False,
        "options": {"num_predict": settings.llm_max_tokens},
    }

    try:
        async with httpx.AsyncClient(
            timeout=settings.llm_timeout_seconds
        ) as client:
            response = await client.post(url, json=body)
            response.raise_for_status()
            data = response.json()
    except httpx.HTTPError as exc:
        detail = str(exc)
        if isinstance(exc, httpx.HTTPStatusError):
            detail = exc.response.text or str(exc)
        raise HTTPException(
            status_code=502, detail=f"LLM error: {detail}"
        ) from exc

    content = (
        data.get("message", {}).get("content")
        or data.get("response")
        or ""
    )
    if not content:
        raise HTTPException(status_code=502, detail="Empty LLM response")

    return ChatResponse(reply=content)
