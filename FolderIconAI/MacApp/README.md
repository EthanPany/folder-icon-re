# Folder Icon AI - macOS App

Beautiful macOS app with Liquid Glass design for generating AI-powered folder icons.

## Features

- **Liquid Glass UI**: Built with macOS 26 Tahoe's latest design language
- **Drag & Drop**: Simply drag any folder to get started
- **AI Analysis**: GPT-4o-mini analyzes folder contents
- **Smart Suggestions**: Get AI-recommended emojis and colors
- **Custom Icons**: GPT Image 1 generates professional folder icons
- **Animated Transitions**: Smooth morphing from compact to expanded view
- **Secure Storage**: API keys stored in macOS Keychain

## Requirements

- macOS 26 Tahoe or later
- Xcode 16 or later
- Swift 5.9+
- Python backend running (see ../Backend/README.md)

## Building

### Option 1: Xcode

1. Open `FolderIconAI.xcodeproj` in Xcode 16+
2. Select your Mac as the target
3. Build and Run (⌘R)

### Option 2: Swift Package Manager

```bash
swift build
swift run
```

## Project Structure

```
FolderIconAI/
├── Sources/
│   ├── FolderIconAIApp.swift          # Main app entry point
│   ├── Models/
│   │   ├── AppState.swift             # App state & Keychain management
│   │   └── FolderAnalysis.swift       # Data models for API
│   ├── ViewModels/
│   │   └── IconGeneratorViewModel.swift
│   ├── Views/
│   │   ├── ContentView.swift          # Main view with animations
│   │   ├── FolderDropZone.swift       # Drag & drop component
│   │   ├── FolderPreviewView.swift    # Left panel preview
│   │   ├── SettingsPanelView.swift    # Right panel settings
│   │   └── SettingsView.swift         # API key settings
│   └── Services/
│       ├── BackendService.swift       # Python backend communication
│       └── IconService.swift          # macOS icon manipulation
└── Resources/
```

## Liquid Glass Features Used

- `.glassEffect()` - Primary glass material
- `.glassEffect(.regular)` - Standard translucency
- `.glassEffect(.clear)` - High transparency
- `.glassEffect(.regular.tint(.blue))` - Tinted glass
- `GlassEffectContainer` - Glass composition
- `.glassEffectID()` - Morphing transitions

## Usage

1. **Configure API Key**: Open Settings (⌘,) and add your OpenAI API key
2. **Start Backend**: The app automatically starts the Python backend
3. **Drop Folder**: Drag any folder into the drop zone
4. **Wait for Analysis**: AI analyzes folder contents and suggests emojis
5. **Customize**: Adjust colors, style, emoji, and text in the settings panel
6. **Generate**: Click "Generate Icon" to create your custom folder icon
7. **Apply**: Click "Apply Icon" to set the new icon on your folder

## Keyboard Shortcuts

- `⌘,` - Open Settings
- `⌘W` - Close Window
- `⌘Q` - Quit Application

## Features by Section

### Style Panel
- 5 icon styles: Simple, Text, Image, All, AI
- Color picker with 12 preset colors
- Style preference presets
- Custom style description

### Text Panel
- Toggle text on/off
- Custom text input
- Text positioning options

### Icon Panel
- AI-suggested emojis with reasons
- Custom emoji input
- Upload custom images (coming soon)

### Preview Panel
- Current folder icon
- Generated icon preview
- Folder information
- Apply/Revert/Regenerate actions

## Troubleshooting

### Backend Not Starting
- Check if Python backend is properly installed
- Verify uv is installed: `which uv`
- Manually start backend: `cd ../Backend && uv run python -m folder_icon_backend`

### API Key Not Saving
- Check Keychain Access permissions
- Verify app has Keychain access

### Icons Not Applying
- Check folder permissions
- Ensure you have write access to the folder
- Try with a different folder

## Development

### Adding New Features

1. **New View**: Add to `Views/` folder
2. **New Model**: Add to `Models/` folder
3. **New Service**: Add to `Services/` folder

### Debugging

Enable verbose logging in `BackendService.swift`:

```swift
print("Backend response: \(data)")
```

## License

Copyright © 2025. All rights reserved.
