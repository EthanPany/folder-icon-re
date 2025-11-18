#!/bin/bash
set -e

echo "🎨 Folder Icon AI - Setup Script"
echo "================================"
echo ""

# Check for required tools
echo "📋 Checking prerequisites..."

if ! command -v python3 &> /dev/null; then
    echo "❌ Python 3 is required but not installed."
    exit 1
fi

if ! command -v uv &> /dev/null; then
    echo "❌ uv is required. Install with: curl -LsSf https://astral.sh/uv/install.sh | sh"
    exit 1
fi

echo "✅ Prerequisites met!"
echo ""

# Set up Python backend
echo "🐍 Setting up Python backend..."
cd FolderIconAI/Backend

echo "  • Installing dependencies with uv..."
uv sync

if [ ! -f .env ]; then
    echo "  • Creating .env file..."
    cp .env.example .env
    echo "  ⚠️  Please edit .env and add your OpenAI API key"
fi

echo "✅ Backend setup complete!"
echo ""

# Instructions for macOS app
echo "🍎 macOS App Setup"
echo "=================="
echo ""
echo "To build the macOS app:"
echo "  1. Open FolderIconAI/MacApp/FolderIconAI.xcodeproj in Xcode 16+"
echo "  2. Or use: cd FolderIconAI/MacApp && swift build"
echo ""

# Running instructions
echo "🚀 Running the Application"
echo "========================="
echo ""
echo "1. Start the Python backend:"
echo "   cd FolderIconAI/Backend"
echo "   uv run python -m folder_icon_backend"
echo ""
echo "2. In a new terminal, launch the macOS app from Xcode"
echo ""
echo "3. Configure your OpenAI API key in Settings (⌘,)"
echo ""
echo "4. Drag a folder and enjoy!"
echo ""

echo "✨ Setup complete! Ready to generate beautiful folder icons."
