from ..domain.models import User


class InMemoryUserRepository:
    def __init__(self) -> None:
        self._users: dict[str, User] = {}

    def get_by_username(self, username: str) -> User | None:
        return self._users.get(username)

    def create(self, user: User) -> User:
        self._users[user.username] = user
        return user
