# 🎨 Folder Icon AI

AI-powered folder icon generator for macOS with beautiful Liquid Glass design.

![macOS 26](https://img.shields.io/badge/macOS-26%20Tahoe-blue)
![Swift](https://img.shields.io/badge/Swift-5.9-orange)
![Python](https://img.shields.io/badge/Python-3.11+-blue)

## ✨ Features

- 🎯 **AI-Powered Analysis**: GPT-4o-mini analyzes folder contents
- 🎨 **Smart Icon Generation**: GPT Image 1 creates custom folder icons
- 💎 **Liquid Glass UI**: Stunning macOS 26 Tahoe design
- 🎭 **Emoji Suggestions**: AI recommends relevant emojis
- 🌈 **Color Customization**: 12+ color presets
- 📝 **Text Overlay**: Add custom text to icons
- ⚡ **Drag & Drop**: Simple, intuitive interface
- 🔐 **Secure**: API keys stored in macOS Keychain
- ↩️ **Undo/Revert**: Restore original icons anytime

## 🎬 How It Works

1. **Drop** a folder into the app
2. **AI analyzes** folder contents using MarkItDown
3. **Get suggestions** for emojis and colors
4. **Customize** style, colors, text, and emoji
5. **Generate** a unique folder icon
6. **Apply** and enjoy your beautiful new icon!

## 🏗️ Architecture

```
┌─────────────────────────────────────┐
│     macOS App (SwiftUI)             │
│  • Liquid Glass UI                  │
│  • Drag & Drop                      │
│  • Keychain Integration             │
└──────────────┬──────────────────────┘
               │ HTTP/JSON
               ▼
┌─────────────────────────────────────┐
│   Python Backend (FastAPI)          │
│  • MarkItDown (file parsing)        │
│  • GPT-4o-mini (analysis)           │
│  • GPT Image 1 (icon generation)    │
└─────────────────────────────────────┘
```

## 🚀 Quick Start

### Prerequisites

- macOS 26 Tahoe or later
- Xcode 16 or later
- Python 3.11+
- uv (Python package manager)
- OpenAI API key

### Installation

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd folder-icon-re
   ```

2. **Set up Python backend**
   ```bash
   cd FolderIconAI/Backend
   uv sync
   cp .env.example .env
   # Edit .env and add your OpenAI API key
   ```

3. **Start the backend**
   ```bash
   uv run python -m folder_icon_backend
   ```

4. **Open macOS app**
   - Open `FolderIconAI/MacApp/FolderIconAI.xcodeproj` in Xcode
   - Build and Run (⌘R)
   - Or use: `cd MacApp && swift run`

5. **Configure API key**
   - Open Settings in the app (⌘,)
   - Enter your OpenAI API key
   - Click Save

## 📖 Usage Guide

### Basic Workflow

1. **Launch the app** - You'll see a vertical compact window
2. **Drag a folder** - Drop any folder into the drop zone
3. **Watch the magic** - Window expands horizontally with animated transition
4. **Review analysis** - See AI-generated summary and emoji suggestions
5. **Customize settings**:
   - **Style**: Choose from Simple, Text, Image, All, or AI
   - **Color**: Select from 12 preset colors
   - **Emoji**: Use AI suggestions or add your own
   - **Text**: Optionally add text overlay
   - **Preference**: Describe desired style (e.g., "minimalist", "vibrant")
6. **Generate icon** - Click "Generate Icon" button
7. **Apply to folder** - Click "Apply" to set the new icon

### Advanced Features

#### Style Presets
- **Minimalist**: Clean, simple design
- **Vibrant**: Bold, colorful icons
- **Professional**: Corporate, polished look
- **Playful**: Fun, creative design
- **Modern**: Contemporary aesthetics
- **Retro**: Vintage-inspired
- **Elegant**: Sophisticated style

#### Keyboard Shortcuts
- `⌘,` - Settings
- `⌘W` - Close Window
- `⌘Q` - Quit

#### Undo Changes
Click "Revert" to restore the original folder icon at any time.

## 🛠️ Technology Stack

### Frontend (macOS App)
- **SwiftUI** - Modern UI framework
- **Liquid Glass** - macOS 26 design language
- **Keychain** - Secure credential storage
- **NSWorkspace** - Folder icon manipulation

### Backend (Python)
- **FastAPI** - High-performance async API
- **MarkItDown** - Universal file parser
- **OpenAI GPT-4o-mini** - LLM for analysis ($0.15/M tokens)
- **OpenAI GPT Image 1** - Image generation ($0.02-$0.19/image)
- **uv** - Fast Python package manager
- **ruff** - Code linting and formatting
- **Pillow** - Image processing

## 📁 Project Structure

```
folder-icon-re/
├── FolderIconAI/
│   ├── Backend/                    # Python backend
│   │   ├── src/folder_icon_backend/
│   │   │   ├── main.py            # FastAPI app
│   │   │   ├── models.py          # Pydantic models
│   │   │   ├── config.py          # Configuration
│   │   │   ├── file_parser.py     # MarkItDown integration
│   │   │   ├── llm_service.py     # GPT-4o-mini service
│   │   │   └── image_service.py   # GPT Image 1 service
│   │   ├── pyproject.toml         # Dependencies
│   │   └── README.md
│   └── MacApp/                     # macOS SwiftUI app
│       ├── FolderIconAI/
│       │   └── Sources/
│       │       ├── FolderIconAIApp.swift
│       │       ├── Models/
│       │       ├── ViewModels/
│       │       ├── Views/
│       │       └── Services/
│       └── README.md
└── README.md
```

## 🎨 Liquid Glass Implementation

This app showcases macOS 26's new Liquid Glass design:

```swift
// Basic glass effect
Text("Hello")
    .glassEffect()

// Tinted glass
VStack { ... }
    .glassEffect(.regular.tint(.blue))

// Morphing transitions
GlassEffectContainer {
    if expanded {
        ExpandedView()
            .glassEffectID("main", in: namespace)
    } else {
        CompactView()
            .glassEffectID("main", in: namespace)
    }
}
.animation(.smooth(duration: 0.6), value: expanded)
```

## 🔧 Configuration

### Backend Configuration (.env)

```bash
OPENAI_API_KEY=sk-...
HOST=127.0.0.1
PORT=8765
LLM_MODEL=gpt-4o-mini
IMAGE_MODEL=gpt-image-1
IMAGE_SIZE=1024x1024
IMAGE_QUALITY=medium
```

### Supported Models

#### LLM (Analysis)
- `gpt-4o-mini` (recommended)
- Any OpenAI chat model

#### Image Generation
- `gpt-image-1` (recommended - best text rendering)
- `dall-e-3` (alternative)
- `dall-e-2` (budget option)

## 🐛 Troubleshooting

### Backend won't start
```bash
cd FolderIconAI/Backend
uv sync
uv run python -m folder_icon_backend
```

### API key not saving
- Check Keychain permissions in System Settings
- Grant app access to Keychain

### Icon not applying
- Ensure you have write permissions to the folder
- Try a folder in your home directory first

### Python backend errors
```bash
# Check logs
cd FolderIconAI/Backend
uv run python -m folder_icon_backend
# Check terminal output for errors
```

## 🔒 Privacy & Security

- **API keys** are stored securely in macOS Keychain
- **No data** is sent anywhere except OpenAI API
- **No tracking** or analytics
- **Local processing** - files parsed locally
- **Temporary files** are cleaned up automatically

## 📊 Cost Estimation

Based on OpenAI pricing (as of 2025):

- **Folder Analysis**: ~$0.001 per folder (GPT-4o-mini)
- **Icon Generation**: ~$0.02 per icon (GPT Image 1 low quality)
- **Total**: ~$0.021 per folder icon

For 100 folders: ~$2.10

## 🚧 Future Features

- [ ] Batch processing multiple folders
- [ ] Custom image upload for icons
- [ ] Icon templates and presets
- [ ] Folder monitoring and auto-update
- [ ] Share custom icons with others
- [ ] Integration with cloud storage (Dropbox, Google Drive)
- [ ] Support for file icons (not just folders)
- [ ] Export icon collections

## 🤝 Contributing

Contributions are welcome! Please feel free to submit issues and pull requests.

## 📄 License

Copyright © 2025. All rights reserved.

## 🙏 Acknowledgments

- **OpenAI** - GPT-4o-mini and GPT Image 1
- **Apple** - macOS 26 Tahoe and Liquid Glass design
- **MarkItDown** - Universal file parser
- **FastAPI** - Modern Python web framework

## 📮 Support

For issues, questions, or suggestions:
- Open an issue on GitHub
- Check the troubleshooting section
- Review the documentation

---

Made with ❤️ using AI and Liquid Glass
