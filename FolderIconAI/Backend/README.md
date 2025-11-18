# Folder Icon AI - Backend

Python backend service for AI-powered folder icon generation.

## Features

- **File Parsing**: Uses MarkItDown to parse various file formats into markdown
- **Folder Analysis**: GPT-4o-mini analyzes folder contents and suggests emojis
- **Icon Generation**: DALL-E 3 generates custom folder icons
- **FastAPI**: High-performance async API server

## Setup

### Requirements

- Python 3.11+
- uv package manager

### Installation

```bash
# Install dependencies
uv sync

# Copy environment file
cp .env.example .env

# Edit .env and add your OpenAI API key
```

### Running the Server

```bash
# Using uv
uv run python -m folder_icon_backend

# Or with uvicorn directly
uv run uvicorn folder_icon_backend.main:app --reload --host 127.0.0.1 --port 8765
```

## API Endpoints

### POST /analyze

Analyze a folder and get emoji suggestions.

**Request:**
```json
{
  "folder_path": "/path/to/folder",
  "api_key": "sk-..."
}
```

**Response:**
```json
{
  "summary": "Folder contains Python project files...",
  "suggested_emojis": [
    {"emoji": "🐍", "reason": "Contains Python code"},
    {"emoji": "📦", "reason": "Package/module structure"}
  ],
  "folder_name": "my_project",
  "file_count": 15
}
```

### POST /generate

Generate a folder icon.

**Request:**
```json
{
  "summary": "Project folder",
  "folder_name": "my_project",
  "emoji": "🐍",
  "text": "Python",
  "color": "#3776ab",
  "style": "ai",
  "style_preference": "modern, minimal",
  "api_key": "sk-..."
}
```

**Response:**
```json
{
  "image_url": "/tmp/folder_icons/my_project_icon.png",
  "prompt_used": "A modern folder icon..."
}
```

## Development

### Code Quality

```bash
# Format code
uv run ruff format .

# Lint code
uv run ruff check .

# Fix linting issues
uv run ruff check --fix .
```

## Architecture

- `main.py`: FastAPI application and endpoints
- `models.py`: Pydantic models for requests/responses
- `config.py`: Configuration management
- `file_parser.py`: File parsing with MarkItDown
- `llm_service.py`: LLM integration for analysis
- `image_service.py`: DALL-E integration for icon generation
