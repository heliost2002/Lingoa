from datetime import datetime

from fastapi import APIRouter, Depends, HTTPException, Query
from pydantic import BaseModel
from sqlalchemy import Column, DateTime, Integer, String, Text, func
from sqlalchemy.orm import Mapped, Session, mapped_column

from ....shared.auth import get_current_user
from ....shared.db.base import Base
from ....shared.db.session import get_db

router = APIRouter()


class ChatMessageModel(Base):
    __tablename__ = "chat_messages"

    id: Mapped[int] = mapped_column(Integer, primary_key=True, autoincrement=True)
    username: Mapped[str] = mapped_column(String(50), nullable=False, index=True)
    scope_key: Mapped[str] = mapped_column(String(255), nullable=False, index=True)
    role: Mapped[str] = mapped_column(String(20), nullable=False)
    content: Mapped[str] = mapped_column(Text, nullable=False)
    phonetic: Mapped[str | None] = mapped_column(Text, nullable=True)
    translated_content: Mapped[str | None] = mapped_column(Text, nullable=True)
    created_at = Column(DateTime, server_default=func.now())


class ChatHistoryRequest(BaseModel):
    scope_key: str
    role: str
    content: str
    phonetic: str | None = None
    translated_content: str | None = None


class ChatHistoryResponse(BaseModel):
    id: int
    scope_key: str
    role: str
    content: str
    phonetic: str | None
    translated_content: str | None
    created_at: datetime | None

    class Config:
        from_attributes = True


@router.post("/chat-history", response_model=ChatHistoryResponse)
def save_message(
    payload: ChatHistoryRequest,
    current_user: str = Depends(get_current_user),
    db: Session = Depends(get_db),
) -> ChatHistoryResponse:
    if not payload.scope_key.strip() or not payload.content.strip():
        raise HTTPException(status_code=400, detail="scope_key and content required")
    if payload.role not in ("user", "assistant"):
        raise HTTPException(status_code=400, detail="Invalid role")

    row = ChatMessageModel(
        username=current_user,
        scope_key=payload.scope_key.strip(),
        role=payload.role,
        content=payload.content,
        phonetic=payload.phonetic,
        translated_content=payload.translated_content,
    )
    db.add(row)
    db.commit()
    db.refresh(row)
    return ChatHistoryResponse.model_validate(row)


@router.get("/chat-history", response_model=list[ChatHistoryResponse])
def get_history(
    scope: str = Query(..., description="scope_key like 'topic:X' or 'level:A1'"),
    current_user: str = Depends(get_current_user),
    db: Session = Depends(get_db),
) -> list[ChatHistoryResponse]:
    rows = (
        db.query(ChatMessageModel)
        .filter(
            ChatMessageModel.username == current_user,
            ChatMessageModel.scope_key == scope,
        )
        .order_by(ChatMessageModel.created_at.asc(), ChatMessageModel.id.asc())
        .all()
    )
    return [ChatHistoryResponse.model_validate(r) for r in rows]


@router.delete("/chat-history")
def clear_history(
    scope: str = Query(...),
    current_user: str = Depends(get_current_user),
    db: Session = Depends(get_db),
) -> dict:
    deleted = (
        db.query(ChatMessageModel)
        .filter(
            ChatMessageModel.username == current_user,
            ChatMessageModel.scope_key == scope,
        )
        .delete()
    )
    db.commit()
    return {"deleted": deleted}
