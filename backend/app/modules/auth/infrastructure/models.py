from sqlalchemy import String
from sqlalchemy import Boolean
from sqlalchemy.orm import Mapped, mapped_column

from ....shared.db.base import Base


class UserModel(Base):
    __tablename__ = "users"

    username: Mapped[str] = mapped_column(String(50), primary_key=True)
    email: Mapped[str] = mapped_column(String(255), unique=True, nullable=False)
    password_hash: Mapped[str] = mapped_column(String(255), nullable=False)
    native_language: Mapped[str | None] = mapped_column(String(30), nullable=True)
    target_language: Mapped[str | None] = mapped_column(String(30), nullable=True)
    is_onboarded: Mapped[bool] = mapped_column(Boolean, default=False)
