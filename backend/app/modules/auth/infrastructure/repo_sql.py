from sqlalchemy import select
from sqlalchemy.orm import Session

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
        return User(username=row.username, email=row.email, password_hash=row.password_hash)

    def create(self, user: User) -> User:
        model = UserModel(
            username=user.username, email=user.email, password_hash=user.password_hash
        )
        self._db.add(model)
        self._db.commit()
        return user

    def update_password(self, username: str, new_hash: str) -> None:
        stmt = select(UserModel).where(UserModel.username == username)
        row = self._db.execute(stmt).scalar_one_or_none()
        if row is None:
            return
        row.password_hash = new_hash
        self._db.commit()
