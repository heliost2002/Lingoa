from typing import Protocol

from ....shared.auth import hash_password, verify_password
from ..domain.errors import UserAlreadyExistsError
from ..domain.models import User


class UserRepository(Protocol):
    def get_by_username(self, username: str) -> User | None:
        ...

    def get_by_email(self, email: str) -> User | None:
        ...

    def create(self, user: User) -> User:
        ...

    def update_password(self, username: str, new_hash: str) -> None:
        ...

    def update_languages(
        self, username: str, native_language: str, target_language: str
    ) -> None:
        ...

    def delete(self, username: str) -> None:
        ...


class AuthService:
    def __init__(self, repo: UserRepository) -> None:
        self._repo = repo

    def register(self, username: str, email: str, password: str) -> User:
        existing = self._repo.get_by_username(username)
        if existing is not None:
            raise UserAlreadyExistsError("Username already exists")

        existing_email = self._repo.get_by_email(email)
        if existing_email is not None:
            raise UserAlreadyExistsError("Email already exists")

        user = User(
            username=username,
            email=email,
            password_hash=hash_password(password),
        )
        return self._repo.create(user)

    def authenticate(self, username: str, password: str) -> User | None:
        user = self._repo.get_by_username(username)
        if user is None:
            return None
        if not verify_password(password, user.password_hash):
            return None
        return user

    def change_password(self, username: str, current: str, new: str) -> None:
        user = self._repo.get_by_username(username)
        if user is None or not verify_password(current, user.password_hash):
            raise ValueError("Invalid current password")
        new_hash = hash_password(new)
        self._repo.update_password(username, new_hash)

    def set_languages(self, username: str, native: str, target: str) -> None:
        user = self._repo.get_by_username(username)
        if user is None:
            raise ValueError("User not found")
        self._repo.update_languages(username, native, target)

    def delete_account(self, username: str) -> None:
        user = self._repo.get_by_username(username)
        if user is None:
            raise ValueError("User not found")
        self._repo.delete(username)
