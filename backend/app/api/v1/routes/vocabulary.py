from datetime import datetime

from fastapi import APIRouter, Depends, HTTPException
from pydantic import BaseModel
from sqlalchemy import Column, DateTime, Integer, String, func
from sqlalchemy.orm import Mapped, Session, mapped_column

from ....shared.auth import get_current_user
from ....shared.db.base import Base
from ....shared.db.session import get_db

router = APIRouter()


class SavedWordModel(Base):
    __tablename__ = "saved_words"

    id: Mapped[int] = mapped_column(Integer, primary_key=True, autoincrement=True)
    username: Mapped[str] = mapped_column(String(50), nullable=False, index=True)
    word: Mapped[str] = mapped_column(String(255), nullable=False)
    translation: Mapped[str] = mapped_column(String(500), nullable=False)
    part_of_speech: Mapped[str] = mapped_column(String(50), default="")
    example_sentence: Mapped[str | None] = mapped_column(String(1000), nullable=True)
    example_translation: Mapped[str | None] = mapped_column(String(1000), nullable=True)
    target_language: Mapped[str] = mapped_column(String(30), default="en")
    native_language: Mapped[str] = mapped_column(String(30), default="en")
    created_at = Column(DateTime, server_default=func.now())


class SaveWordRequest(BaseModel):
    word: str
    translation: str
    part_of_speech: str = ""
    example_sentence: str | None = None
    example_translation: str | None = None
    target_language: str = "en"
    native_language: str = "en"


class SavedWordResponse(BaseModel):
    id: int
    word: str
    translation: str
    part_of_speech: str
    example_sentence: str | None
    example_translation: str | None
    target_language: str
    native_language: str
    created_at: datetime | None

    class Config:
        from_attributes = True


@router.post("/vocabulary", response_model=SavedWordResponse)
def save_word(
    payload: SaveWordRequest,
    current_user: str = Depends(get_current_user),
    db: Session = Depends(get_db),
) -> SavedWordResponse:
    if not payload.word.strip():
        raise HTTPException(status_code=400, detail="Word is empty")

    row = SavedWordModel(
        username=current_user,
        word=payload.word.strip(),
        translation=payload.translation.strip(),
        part_of_speech=payload.part_of_speech.strip(),
        example_sentence=payload.example_sentence,
        example_translation=payload.example_translation,
        target_language=payload.target_language,
        native_language=payload.native_language,
    )
    db.add(row)
    db.commit()
    db.refresh(row)
    return SavedWordResponse.model_validate(row)


@router.get("/vocabulary", response_model=list[SavedWordResponse])
def get_saved_words(
    current_user: str = Depends(get_current_user),
    db: Session = Depends(get_db),
) -> list[SavedWordResponse]:
    rows = (
        db.query(SavedWordModel)
        .filter(SavedWordModel.username == current_user)
        .order_by(SavedWordModel.created_at.desc())
        .all()
    )
    return [SavedWordResponse.model_validate(r) for r in rows]


@router.delete("/vocabulary/{word_id}")
def delete_word(
    word_id: int,
    current_user: str = Depends(get_current_user),
    db: Session = Depends(get_db),
) -> dict:
    row = (
        db.query(SavedWordModel)
        .filter(SavedWordModel.id == word_id, SavedWordModel.username == current_user)
        .first()
    )
    if row is None:
        raise HTTPException(status_code=404, detail="Word not found")
    db.delete(row)
    db.commit()
    return {"status": "deleted"}
