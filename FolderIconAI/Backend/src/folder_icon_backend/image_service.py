"""Image generation service using GPT Image 1 and DALL-E 3."""

import base64
import io
from pathlib import Path

import httpx
from openai import OpenAI
from PIL import Image


class ImageService:
    """Service for generating folder icons using OpenAI image models."""

    def __init__(
        self,
        api_key: str,
        model: str = "gpt-image-1",
        size: str = "1024x1024",
        quality: str = "medium",
    ):
        """Initialize the image service.

        Args:
            api_key: OpenAI API key
            model: Image model to use (gpt-image-1, dall-e-3, dall-e-2)
            size: Image size (1024x1024, 1792x1024, or 1024x1792)
            quality: For gpt-image-1: low/medium/high; For dall-e-3: standard/hd
        """
        self.client = OpenAI(api_key=api_key)
        self.model = model
        self.size = size
        self.quality = quality

    def generate_icon(self, prompt: str, output_path: str | None = None) -> str:
        """Generate a folder icon from a prompt.

        Args:
            prompt: Text prompt for image generation
            output_path: Optional path to save the image

        Returns:
            Path to the saved image file
        """
        try:
            # Generate image based on model type
            if self.model == "gpt-image-1":
                response = self.client.images.generate(
                    model="gpt-image-1",
                    prompt=prompt,
                    size=self.size,
                    quality=self.quality,
                    n=1,
                )
            else:  # dall-e-3 or dall-e-2
                # Map quality for DALL-E (medium -> standard, high -> hd)
                dalle_quality = "hd" if self.quality == "high" else "standard"
                kwargs = {
                    "model": self.model,
                    "prompt": prompt,
                    "size": self.size,
                    "n": 1,
                }
                if self.model == "dall-e-3":
                    kwargs["quality"] = dalle_quality
                response = self.client.images.generate(**kwargs)

            image_url = response.data[0].url

            # Download the image
            image_data = self._download_image(image_url)

            # Process and save the image
            if output_path is None:
                output_path = "/tmp/folder_icon.png"

            self._process_and_save_icon(image_data, output_path)

            return output_path

        except Exception as e:
            raise RuntimeError(f"Failed to generate icon: {e}")

    def _download_image(self, url: str) -> bytes:
        """Download image from URL.

        Args:
            url: Image URL

        Returns:
            Image bytes
        """
        try:
            response = httpx.get(url, timeout=30.0)
            response.raise_for_status()
            return response.content
        except Exception as e:
            raise RuntimeError(f"Failed to download image: {e}")

    def _process_and_save_icon(self, image_data: bytes, output_path: str) -> None:
        """Process and save the icon image.

        This converts the image to proper icon format and size.

        Args:
            image_data: Raw image bytes
            output_path: Path to save the processed icon
        """
        try:
            # Open the image
            img = Image.open(io.BytesIO(image_data))

            # Convert to RGBA if needed
            if img.mode != "RGBA":
                img = img.convert("RGBA")

            # Resize to 1024x1024 for macOS icon compatibility
            img = img.resize((1024, 1024), Image.Resampling.LANCZOS)

            # Save as PNG
            output_path_obj = Path(output_path)
            output_path_obj.parent.mkdir(parents=True, exist_ok=True)
            img.save(str(output_path_obj), "PNG", optimize=True)

        except Exception as e:
            raise RuntimeError(f"Failed to process icon: {e}")

    def create_icns(self, png_path: str, output_icns_path: str) -> str:
        """Create a macOS .icns file from a PNG.

        This is a simplified version. For production, you'd want to use
        the `iconutil` command-line tool or a proper .icns library.

        Args:
            png_path: Path to the PNG file
            output_icns_path: Path to save the .icns file

        Returns:
            Path to the .icns file
        """
        # For now, we'll just copy the PNG and let the Swift app handle .icns creation
        # using macOS native APIs, which is more reliable
        return png_path

    def generate_multiple_sizes(self, image_data: bytes, output_dir: str) -> dict:
        """Generate multiple icon sizes from image data.

        Args:
            image_data: Raw image bytes
            output_dir: Directory to save icon sizes

        Returns:
            Dictionary mapping size names to file paths
        """
        img = Image.open(io.BytesIO(image_data))
        if img.mode != "RGBA":
            img = img.convert("RGBA")

        output_path = Path(output_dir)
        output_path.mkdir(parents=True, exist_ok=True)

        sizes = {
            "icon_16x16": 16,
            "icon_32x32": 32,
            "icon_64x64": 64,
            "icon_128x128": 128,
            "icon_256x256": 256,
            "icon_512x512": 512,
            "icon_1024x1024": 1024,
        }

        paths = {}
        for name, size in sizes.items():
            resized = img.resize((size, size), Image.Resampling.LANCZOS)
            path = output_path / f"{name}.png"
            resized.save(str(path), "PNG", optimize=True)
            paths[name] = str(path)

        return paths
