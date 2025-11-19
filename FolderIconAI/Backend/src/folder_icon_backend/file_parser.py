"""File parsing service using MarkItDown."""

import os
from pathlib import Path

from markitdown import MarkItDown


class FileParser:
    """Parse various file types into markdown using MarkItDown."""

    def __init__(self, max_file_size: int = 10 * 1024 * 1024, max_files: int = 50):
        """Initialize the file parser.

        Args:
            max_file_size: Maximum file size to parse in bytes
            max_files: Maximum number of files to parse
        """
        self.max_file_size = max_file_size
        self.max_files = max_files
        self.markitdown = MarkItDown()

    def parse_folder(self, folder_path: str) -> dict[str, str]:
        """Parse first-level files in a folder.

        Args:
            folder_path: Path to the folder to parse

        Returns:
            Dictionary mapping file names to their markdown content
        """
        folder = Path(folder_path)
        if not folder.exists() or not folder.is_dir():
            raise ValueError(f"Invalid folder path: {folder_path}")

        parsed_files = {}
        file_count = 0

        # Get all files in the folder (first level only)
        for item in sorted(folder.iterdir()):
            if file_count >= self.max_files:
                break

            # Skip hidden files and directories
            if item.name.startswith(".") or item.is_dir():
                continue

            # Skip files that are too large
            if item.stat().st_size > self.max_file_size:
                continue

            try:
                # Use MarkItDown to convert the file
                result = self.markitdown.convert(str(item))
                if result and result.text_content:
                    parsed_files[item.name] = result.text_content
                    file_count += 1
            except Exception as e:
                # Log error but continue processing other files
                print(f"Error parsing {item.name}: {e}")
                continue

        return parsed_files

    def get_folder_summary_text(self, folder_path: str) -> str:
        """Get a combined text summary of folder contents.

        Args:
            folder_path: Path to the folder

        Returns:
            Combined markdown text of all parsed files
        """
        folder = Path(folder_path)
        folder_name = folder.name

        parsed_files = self.parse_folder(folder_path)

        if not parsed_files:
            return f"# {folder_name}\n\nNo parseable files found in this folder."

        # Combine all parsed content
        summary_parts = [f"# Folder: {folder_name}\n"]

        for filename, content in parsed_files.items():
            summary_parts.append(f"## File: {filename}\n")
            # Truncate very long files
            if len(content) > 5000:
                summary_parts.append(content[:5000] + "\n...[truncated]\n")
            else:
                summary_parts.append(content + "\n")

        return "\n".join(summary_parts)

    def get_folder_stats(self, folder_path: str) -> dict:
        """Get basic statistics about a folder.

        Args:
            folder_path: Path to the folder

        Returns:
            Dictionary with folder statistics
        """
        folder = Path(folder_path)
        if not folder.exists() or not folder.is_dir():
            raise ValueError(f"Invalid folder path: {folder_path}")

        file_count = 0
        dir_count = 0
        total_size = 0

        for item in folder.iterdir():
            if item.is_file() and not item.name.startswith("."):
                file_count += 1
                total_size += item.stat().st_size
            elif item.is_dir() and not item.name.startswith("."):
                dir_count += 1

        return {
            "name": folder.name,
            "file_count": file_count,
            "dir_count": dir_count,
            "total_size": total_size,
            "path": str(folder.absolute()),
        }
