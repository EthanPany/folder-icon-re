"""Main FastAPI application for folder icon backend."""

import os
import tempfile
from contextlib import asynccontextmanager
from pathlib import Path

from fastapi import FastAPI, HTTPException
from fastapi.middleware.cors import CORSMiddleware

from .file_parser import FileParser
from .image_service import ImageService
from .llm_service import LLMService
from .models import (
    FolderAnalysisRequest,
    FolderAnalysisResponse,
    HealthResponse,
    IconGenerationRequest,
    IconGenerationResponse,
)


@asynccontextmanager
async def lifespan(app: FastAPI):
    """Lifespan context manager for startup and shutdown."""
    # Startup
    print("🚀 Folder Icon AI Backend starting...")
    yield
    # Shutdown
    print("👋 Folder Icon AI Backend shutting down...")


app = FastAPI(
    title="Folder Icon AI Backend",
    description="Backend service for AI-powered folder icon generation",
    version="0.1.0",
    lifespan=lifespan,
)

# Add CORS middleware to allow requests from Swift app
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],  # In production, restrict this
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)


@app.get("/", response_model=HealthResponse)
async def root():
    """Root endpoint - health check."""
    return HealthResponse(status="healthy", version="0.1.0")


@app.get("/health", response_model=HealthResponse)
async def health_check():
    """Health check endpoint."""
    return HealthResponse(status="healthy", version="0.1.0")


@app.post("/analyze", response_model=FolderAnalysisResponse)
async def analyze_folder(request: FolderAnalysisRequest):
    """Analyze a folder and suggest emojis.

    This endpoint:
    1. Parses files in the folder using MarkItDown
    2. Uses LLM to analyze contents and suggest emojis
    3. Returns summary and emoji suggestions
    """
    try:
        # Validate folder exists
        if not os.path.exists(request.folder_path) or not os.path.isdir(
            request.folder_path
        ):
            raise HTTPException(status_code=400, detail="Invalid folder path")

        # Parse folder contents
        parser = FileParser()
        folder_stats = parser.get_folder_stats(request.folder_path)
        folder_content = parser.get_folder_summary_text(request.folder_path)

        # Analyze with LLM
        llm_service = LLMService(api_key=request.api_key)
        summary, emoji_suggestions = llm_service.analyze_folder(
            folder_content=folder_content,
            folder_name=folder_stats["name"],
            file_count=folder_stats["file_count"],
        )

        return FolderAnalysisResponse(
            summary=summary,
            suggested_emojis=emoji_suggestions,
            folder_name=folder_stats["name"],
            file_count=folder_stats["file_count"],
        )

    except HTTPException:
        raise
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Analysis failed: {str(e)}")


@app.post("/generate", response_model=IconGenerationResponse)
async def generate_icon(request: IconGenerationRequest):
    """Generate a folder icon using DALL-E.

    This endpoint:
    1. Creates an optimized prompt using LLM
    2. Generates icon image using DALL-E 3
    3. Returns the icon file path
    """
    try:
        # Generate optimized prompt
        llm_service = LLMService(api_key=request.api_key)
        prompt = llm_service.generate_icon_prompt(
            summary=request.summary,
            folder_name=request.folder_name,
            emoji=request.emoji,
            text=request.text,
            color=request.color,
            style=request.style,
            style_preference=request.style_preference,
        )

        # Generate icon
        image_service = ImageService(api_key=request.api_key)

        # Create output path in temp directory
        output_dir = Path(tempfile.gettempdir()) / "folder_icons"
        output_dir.mkdir(exist_ok=True)
        output_path = output_dir / f"{request.folder_name}_icon.png"

        icon_path = image_service.generate_icon(prompt=prompt, output_path=str(output_path))

        return IconGenerationResponse(image_url=icon_path, prompt_used=prompt)

    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Icon generation failed: {str(e)}")


if __name__ == "__main__":
    import uvicorn

    from .config import settings

    uvicorn.run(
        "folder_icon_backend.main:app",
        host=settings.host,
        port=settings.port,
        reload=True,
        log_level="info",
    )
