from sqlalchemy import select
from sqlalchemy.exc import IntegrityError
from sqlalchemy.orm import Session

from ..domain.errors import UserAlreadyExistsError
from ..domain.models import User
from .models import UserModel


class SqlUserRepository:
    def __init__(self, db: Session) -> None:
        self._db = db

    def get_by_username(self, username: str) -> User | None:
        stmt = select(UserModel).where(UserModel.username == username)
        row = self._db.execute(stmt).scalar_one_or_none()
        if row is None:
            return None
        return User(
            username=row.username,
            email=row.email,
            password_hash=row.password_hash,
            native_language=row.native_language,
            target_language=row.target_language,
            is_onboarded=row.is_onboarded,
        )

    def get_by_email(self, email: str) -> User | None:
        stmt = select(UserModel).where(UserModel.email == email)
        row = self._db.execute(stmt).scalar_one_or_none()
        if row is None:
            return None
        return User(
            username=row.username,
            email=row.email,
            password_hash=row.password_hash,
            native_language=row.native_language,
            target_language=row.target_language,
            is_onboarded=row.is_onboarded,
        )

    def create(self, user: User) -> User:
        model = UserModel(
            username=user.username,
            email=user.email,
            password_hash=user.password_hash,
            native_language=user.native_language,
            target_language=user.target_language,
            is_onboarded=user.is_onboarded,
        )
        self._db.add(model)
        try:
            self._db.commit()
        except IntegrityError as exc:
            self._db.rollback()
            raise UserAlreadyExistsError("User already exists") from exc
        return user

    def update_password(self, username: str, new_hash: str) -> None:
        stmt = select(UserModel).where(UserModel.username == username)
        row = self._db.execute(stmt).scalar_one_or_none()
        if row is None:
            return
        row.password_hash = new_hash
        self._db.commit()

    def update_languages(
        self, username: str, native_language: str, target_language: str
    ) -> None:
        stmt = select(UserModel).where(UserModel.username == username)
        row = self._db.execute(stmt).scalar_one_or_none()
        if row is None:
            return
        row.native_language = native_language
        row.target_language = target_language
        row.is_onboarded = True
        self._db.commit()

    def delete(self, username: str) -> None:
        stmt = select(UserModel).where(UserModel.username == username)
        row = self._db.execute(stmt).scalar_one_or_none()
        if row is None:
            return
        self._db.delete(row)
        self._db.commit()
