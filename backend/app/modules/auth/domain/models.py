from dataclasses import dataclass


@dataclass(frozen=True)
class User:
    username: str
    email: str
    password_hash: str
