"""Configuration management for the folder icon backend."""

from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    """Application settings."""

    model_config = SettingsConfigDict(
        env_file=".env", env_file_encoding="utf-8", extra="ignore"
    )

    # API Keys
    openai_api_key: str = ""

    # Server settings
    host: str = "127.0.0.1"
    port: int = 8765

    # Model settings
    llm_model: str = "gpt-4o-mini"
    image_model: str = "gpt-image-1"  # gpt-image-1, dall-e-3, dall-e-2
    image_size: str = "1024x1024"
    image_quality: str = "medium"  # For gpt-image-1: low/medium/high

    # Processing settings
    max_file_size: int = 10 * 1024 * 1024  # 10MB
    max_files_to_parse: int = 50


settings = Settings()
