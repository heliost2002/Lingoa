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

    messages = [m.model_dump() for m in payload.history]
    messages.append({"role": "user", "content": payload.prompt})

    url = f"{settings.llm_base_url}/api/chat"
    body = {
        "model": settings.llm_model,
        "messages": messages,
        "stream": False,
    }

    try:
        async with httpx.AsyncClient(timeout=60) as client:
            response = await client.post(url, json=body)
            response.raise_for_status()
            data = response.json()
    except httpx.HTTPError as exc:
        raise HTTPException(
            status_code=502, detail=f"LLM error: {exc}"
        ) from exc

    content = (
        data.get("message", {}).get("content")
        or data.get("response")
        or ""
    )
    if not content:
        raise HTTPException(status_code=502, detail="Empty LLM response")

    return ChatResponse(reply=content)
