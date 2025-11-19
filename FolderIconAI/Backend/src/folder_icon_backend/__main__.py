"""Entry point for running the backend as a module."""

import uvicorn

from .config import settings

if __name__ == "__main__":
    uvicorn.run(
        "folder_icon_backend.main:app",
        host=settings.host,
        port=settings.port,
        reload=True,
        log_level="info",
    )
