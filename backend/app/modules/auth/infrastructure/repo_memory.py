from ..domain.models import User
from ..domain.errors import UserAlreadyExistsError


class InMemoryUserRepository:
    def __init__(self) -> None:
        self._users: dict[str, User] = {}

    def get_by_username(self, username: str) -> User | None:
        return self._users.get(username)

    def get_by_email(self, email: str) -> User | None:
        for user in self._users.values():
            if user.email == email:
                return user
        return None

    def create(self, user: User) -> User:
        if user.username in self._users:
            raise UserAlreadyExistsError("Username already exists")
        if self.get_by_email(user.email) is not None:
            raise UserAlreadyExistsError("Email already exists")
        self._users[user.username] = user
        return user
