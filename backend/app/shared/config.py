from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    app_name: str = "Lingora API"
    debug: bool = True
    database_url: str = "postgresql+psycopg://lingora:lingora@localhost:5432/lingora"

    model_config = SettingsConfigDict(env_file=".env", env_file_encoding="utf-8")


settings = Settings()
