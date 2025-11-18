"""Pydantic models for API requests and responses."""

from typing import Literal

from pydantic import BaseModel, Field


class FolderAnalysisRequest(BaseModel):
    """Request model for folder analysis."""

    folder_path: str = Field(..., description="Path to the folder to analyze")
    api_key: str = Field(..., description="OpenAI API key")


class EmojiSuggestion(BaseModel):
    """Emoji suggestion with reasoning."""

    emoji: str = Field(..., description="The emoji character")
    reason: str = Field(..., description="Why this emoji is suggested")


class FolderAnalysisResponse(BaseModel):
    """Response model for folder analysis."""

    summary: str = Field(..., description="Summary of folder contents")
    suggested_emojis: list[EmojiSuggestion] = Field(
        default_factory=list, description="Suggested emojis"
    )
    folder_name: str = Field(..., description="Name of the folder")
    file_count: int = Field(..., description="Number of files analyzed")


class IconGenerationRequest(BaseModel):
    """Request model for icon generation."""

    summary: str = Field(..., description="Folder summary")
    folder_name: str = Field(..., description="Folder name")
    emoji: str | None = Field(None, description="Emoji to include")
    text: str | None = Field(None, description="Text to include")
    color: str | None = Field(None, description="Primary color (hex)")
    style: Literal["simple", "text", "image", "all", "ai"] = Field(
        default="ai", description="Icon style"
    )
    style_preference: str | None = Field(
        None, description="User's style preference description"
    )
    api_key: str = Field(..., description="OpenAI API key")


class IconGenerationResponse(BaseModel):
    """Response model for icon generation."""

    image_url: str = Field(..., description="URL or path to generated icon")
    prompt_used: str = Field(..., description="Prompt used for generation")


class HealthResponse(BaseModel):
    """Health check response."""

    status: str = "healthy"
    version: str = "0.1.0"
