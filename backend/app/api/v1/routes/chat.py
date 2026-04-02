from typing import Literal

import httpx
from fastapi import APIRouter, HTTPException
from pydantic import BaseModel

from ....shared.config import settings

router = APIRouter()


class ChatMessage(BaseModel):
    role: Literal["user", "assistant", "system"]
    content: str


class ChatRequest(BaseModel):
    prompt: str
    history: list[ChatMessage] = []


class ChatResponse(BaseModel):
    reply: str


@router.post("/chat", response_model=ChatResponse)
async def chat(payload: ChatRequest) -> ChatResponse:
    if not payload.prompt.strip():
        raise HTTPException(status_code=400, detail="Prompt is empty")

    messages = []
    if settings.llm_system_prompt.strip():
        messages.append(
            {"role": "system", "content": settings.llm_system_prompt.strip()}
        )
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
