from pydantic import field_validator
from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    app_name: str = "Lingora API"
    debug: bool = True
    database_url: str = (
        "postgresql+psycopg://lingora:lingora@localhost:5432/lingora"
        "?connect_timeout=3"
    )
    jwt_secret: str = "change_this_secret"
    jwt_algorithm: str = "HS256"
    jwt_expires_minutes: int = 720
    llm_base_url: str = "http://127.0.0.1:11434"
    llm_model: str = "llama3"
    llm_timeout_seconds: int = 90
    llm_system_prompt: str = ""
    llm_max_tokens: int = 256

    model_config = SettingsConfigDict(env_file=".env", env_file_encoding="utf-8")

    @field_validator("database_url", mode="before")
    @classmethod
    def _normalize_database_url(cls, value):
        if not isinstance(value, str):
            return value
        normalized = value.strip().strip('"').strip("'")
        if normalized.startswith("postgresql://"):
            return "postgresql+psycopg://" + normalized[len("postgresql://") :]
        return normalized

    @field_validator("debug", mode="before")
    @classmethod
    def _coerce_debug(cls, value):
        if isinstance(value, bool):
            return value
        if isinstance(value, str):
            lowered = value.strip().lower()
            if lowered in {"release", "prod", "production"}:
                return False
            if lowered in {"debug", "true", "1", "yes", "y"}:
                return True
        return value


settings = Settings()
