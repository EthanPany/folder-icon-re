"""LLM service for folder analysis and emoji suggestions."""

import json

from openai import OpenAI

from .models import EmojiSuggestion


class LLMService:
    """Service for interacting with language models."""

    def __init__(self, api_key: str, model: str = "gpt-4o-mini"):
        """Initialize the LLM service.

        Args:
            api_key: OpenAI API key
            model: Model to use for completions
        """
        self.client = OpenAI(api_key=api_key)
        self.model = model

    def analyze_folder(
        self, folder_content: str, folder_name: str, file_count: int
    ) -> tuple[str, list[EmojiSuggestion]]:
        """Analyze folder contents and suggest emojis.

        Args:
            folder_content: Markdown content of folder files
            folder_name: Name of the folder
            file_count: Number of files analyzed

        Returns:
            Tuple of (summary, emoji_suggestions)
        """
        system_prompt = """You are an AI assistant that analyzes folder contents and suggests appropriate visual representations.

Your task is to:
1. Provide a concise 2-3 sentence summary of what's in the folder
2. Suggest 5-8 emojis that would best represent this folder visually
3. Explain why each emoji is relevant

Return your response as JSON with this structure:
{
  "summary": "Brief summary of folder contents",
  "emoji_suggestions": [
    {"emoji": "📊", "reason": "Contains data and charts"},
    ...
  ]
}

Be creative but accurate. Choose emojis that are visually distinctive and meaningful."""

        user_prompt = f"""Analyze this folder and suggest emojis for its icon:

**Folder Name:** {folder_name}
**File Count:** {file_count}

**Contents:**
{folder_content[:8000]}

Provide a summary and emoji suggestions in JSON format."""

        try:
            response = self.client.chat.completions.create(
                model=self.model,
                messages=[
                    {"role": "system", "content": system_prompt},
                    {"role": "user", "content": user_prompt},
                ],
                response_format={"type": "json_object"},
                temperature=0.7,
                max_tokens=1000,
            )

            result = json.loads(response.choices[0].message.content)
            summary = result.get("summary", "")
            emoji_data = result.get("emoji_suggestions", [])

            emoji_suggestions = [
                EmojiSuggestion(emoji=item["emoji"], reason=item["reason"])
                for item in emoji_data
            ]

            return summary, emoji_suggestions

        except Exception as e:
            # Fallback in case of error
            print(f"Error in LLM analysis: {e}")
            return (
                f"Folder containing {file_count} files",
                [
                    EmojiSuggestion(emoji="📁", reason="Default folder icon"),
                    EmojiSuggestion(emoji="📄", reason="Contains documents"),
                    EmojiSuggestion(emoji="🗂️", reason="File organization"),
                ],
            )

    def generate_icon_prompt(
        self,
        summary: str,
        folder_name: str,
        emoji: str | None = None,
        text: str | None = None,
        color: str | None = None,
        style: str = "ai",
        style_preference: str | None = None,
    ) -> str:
        """Generate a DALL-E prompt for icon creation.

        Args:
            summary: Folder summary
            folder_name: Name of the folder
            emoji: Emoji to include (optional)
            text: Text to include (optional)
            color: Hex color code (optional)
            style: Icon style
            style_preference: User's style preference

        Returns:
            Optimized prompt for DALL-E
        """
        system_prompt = """You are an expert at creating image generation prompts for folder icons.

Create a concise DALL-E prompt (max 400 characters) that will generate a beautiful, clean folder icon.

Requirements:
- The icon should be simple, recognizable, and work well at small sizes (512x512)
- Use a clean, modern aesthetic
- Incorporate the folder context and any user preferences
- The design should be professional and polished
- Avoid text/letters in the image (they don't render well in icons)
- Focus on shapes, colors, and symbols

Return ONLY the prompt text, nothing else."""

        elements = [f"A folder icon for '{folder_name}'"]

        if summary:
            elements.append(f"Context: {summary}")

        if emoji:
            elements.append(f"Include this emoji or similar element: {emoji}")

        if color:
            elements.append(f"Use {color} as the primary color")

        if text:
            elements.append(f"Theme: {text}")

        if style_preference:
            elements.append(f"Style preference: {style_preference}")

        # Add default style guidance
        style_guides = {
            "simple": "Minimalist, flat design with solid colors",
            "text": "Typography-focused, modern font treatment",
            "image": "Photorealistic or detailed illustration style",
            "all": "Rich, detailed design with multiple elements",
            "ai": "Creative, AI-generated artistic interpretation",
        }
        elements.append(style_guides.get(style, style_guides["ai"]))

        user_prompt = "\n".join(elements)

        try:
            response = self.client.chat.completions.create(
                model=self.model,
                messages=[
                    {"role": "system", "content": system_prompt},
                    {"role": "user", "content": user_prompt},
                ],
                temperature=0.8,
                max_tokens=150,
            )

            prompt = response.choices[0].message.content.strip()
            # Ensure it ends with icon-specific details
            if "icon" not in prompt.lower():
                prompt += ", clean icon design, centered composition, solid background"

            return prompt

        except Exception as e:
            print(f"Error generating prompt: {e}")
            # Fallback prompt
            base = f"A modern folder icon representing {folder_name}"
            if emoji:
                base += f" with {emoji} symbol"
            if color:
                base += f", {color} color scheme"
            return base + ", minimalist design, clean and professional"
