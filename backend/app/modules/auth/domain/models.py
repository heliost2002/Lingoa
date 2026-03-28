from dataclasses import dataclass


@dataclass(frozen=True)
class User:
    username: str
    email: str
    password_hash: str
    native_language: str | None = None
    target_language: str | None = None
    is_onboarded: bool = False
