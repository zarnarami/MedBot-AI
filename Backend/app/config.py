from pathlib import Path
from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    app_name: str = "MedBot-AI API"
    app_env: str = "development"
    host: str = "127.0.0.1"
    port: int = 8000
    cors_origins: str = "http://localhost:4200,http://127.0.0.1:4200,http://localhost:8080"

    firebase_credentials_path: str = ""
    firebase_storage_bucket: str = ""

    gemini_api_key: str = ""
    gemini_model: str = "gemini-3.5-flash-lite"

    model_config = SettingsConfigDict(
        env_file=".env",
        env_file_encoding="utf-8",
        extra="ignore",
    )

    @property
    def cors_origin_list(self) -> list[str]:
        return [o.strip() for o in self.cors_origins.split(",") if o.strip()]

    @property
    def is_firebase_configured(self) -> bool:
        return bool(
            self.firebase_credentials_path
            and Path(self.firebase_credentials_path).is_file()
        )

    @property
    def is_ai_configured(self) -> bool:
        return bool(self.gemini_api_key.strip())


settings = Settings()
