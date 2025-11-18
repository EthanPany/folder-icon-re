import SwiftUI

struct SettingsPanelView: View {
    @ObservedObject var viewModel: IconGeneratorViewModel
    @ObservedObject var backendService: BackendService
    @EnvironmentObject var appState: AppState

    @State private var selectedTab: SettingsTab = .style

    var body: some View {
        VStack(spacing: 0) {
            // Tab selector
            Picker("Options", selection: $selectedTab) {
                ForEach(SettingsTab.allCases, id: \.self) { tab in
                    Text(tab.rawValue).tag(tab)
                }
            }
            .pickerStyle(.segmented)
            .padding()
            .glassEffect(.regular)

            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    switch selectedTab {
                    case .style:
                        styleSection
                    case .text:
                        textSection
                    case .icon:
                        iconSection
                    }
                }
                .padding()
            }

            Spacer()

            // Generate button
            generateButton
        }
    }

    // MARK: - Style Section

    private var styleSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Style")
                .font(.headline)

            // Style picker
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 80))], spacing: 12) {
                ForEach(IconStyle.allCases, id: \.self) { style in
                    StyleButton(
                        style: style,
                        isSelected: viewModel.selectedStyle == style
                    ) {
                        viewModel.selectedStyle = style
                    }
                }
            }

            Divider()

            // Color picker
            VStack(alignment: .leading, spacing: 8) {
                Text("Front Color")
                    .font(.subheadline)
                    .fontWeight(.medium)

                ColorPickerGrid(selectedColor: $viewModel.selectedColor)
            }
            .glassEffect(.regular.tint(.blue))
            .padding()

            // Style preference
            VStack(alignment: .leading, spacing: 8) {
                Text("Style Preference")
                    .font(.subheadline)
                    .fontWeight(.medium)

                TextField("e.g., minimalist, vibrant, professional", text: $viewModel.stylePreference)
                    .textFieldStyle(.roundedBorder)

                // Presets
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(stylePresets, id: \.self) { preset in
                            Button(preset) {
                                viewModel.stylePreference = preset
                            }
                            .buttonStyle(.bordered)
                            .controlSize(.small)
                        }
                    }
                }
            }
        }
    }

    // MARK: - Text Section

    private var textSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Text Content")
                .font(.headline)

            Toggle("Show Text", isOn: $viewModel.showText)
                .glassEffect(.regular)

            if viewModel.showText {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Text Content")
                        .font(.subheadline)
                        .fontWeight(.medium)

                    TextField("Enter text to display", text: $viewModel.textContent)
                        .textFieldStyle(.roundedBorder)
                }
            }
        }
    }

    // MARK: - Icon Section

    private var iconSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Emoji & Icons")
                .font(.headline)

            if let analysis = viewModel.analysis {
                // AI suggested emojis
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Image(systemName: "sparkles")
                            .foregroundStyle(.yellow)
                        Text("AI Suggestions")
                            .font(.subheadline)
                            .fontWeight(.medium)
                    }

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 12) {
                            ForEach(analysis.suggestedEmojis) { suggestion in
                                EmojiButton(
                                    emoji: suggestion.emoji,
                                    reason: suggestion.reason,
                                    isSelected: viewModel.selectedEmoji == suggestion.emoji
                                ) {
                                    viewModel.selectedEmoji = suggestion.emoji
                                }
                            }
                        }
                    }
                }
                .glassEffect(.regular.tint(.yellow))
                .padding()
            }

            // Manual emoji input
            VStack(alignment: .leading, spacing: 8) {
                Text("Custom Emoji")
                    .font(.subheadline)
                    .fontWeight(.medium)

                TextField("Enter emoji", text: $viewModel.selectedEmoji)
                    .textFieldStyle(.roundedBorder)
                    .font(.system(size: 32))
            }

            // Upload option
            Button(action: {}) {
                Label("Upload Custom Image", systemImage: "photo.badge.plus")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.bordered)
            .disabled(true) // For future implementation
        }
    }

    // MARK: - Generate Button

    private var generateButton: some View {
        VStack(spacing: 12) {
            if viewModel.isAnalyzing {
                ProgressView("Analyzing folder...")
                    .frame(maxWidth: .infinity)
            } else if appState.openAIAPIKey.isEmpty {
                Button(action: {
                    // Open settings
                    NSApp.sendAction(Selector(("showSettingsWindow:")), to: nil, from: nil)
                }) {
                    Label("Configure API Key", systemImage: "key.fill")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
                .tint(.orange)
            } else {
                Button(action: {
                    Task {
                        await viewModel.generateIcon(
                            backendService: backendService,
                            apiKey: appState.openAIAPIKey
                        )
                    }
                }) {
                    Label(
                        viewModel.isGenerating ? "Generating..." : "Generate Icon",
                        systemImage: "wand.and.stars"
                    )
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
                .disabled(viewModel.isGenerating || viewModel.analysis == nil)
            }
        }
        .padding()
        .glassEffect(.regular)
    }

    private let stylePresets = [
        "Minimalist",
        "Vibrant",
        "Professional",
        "Playful",
        "Modern",
        "Retro",
        "Elegant"
    ]
}

enum SettingsTab: String, CaseIterable {
    case style = "Style"
    case text = "Text"
    case icon = "Icon"
}

// MARK: - Style Button

struct StyleButton: View {
    let style: IconStyle
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Image(systemName: iconName(for: style))
                    .font(.title2)

                Text(style.displayName)
                    .font(.caption)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .background(isSelected ? Color.accentColor.opacity(0.2) : Color.clear)
            .clipShape(RoundedRectangle(cornerRadius: 8))
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .strokeBorder(isSelected ? Color.accentColor : Color.clear, lineWidth: 2)
            )
        }
        .buttonStyle(.plain)
        .glassEffect(isSelected ? .regular : .clear)
    }

    private func iconName(for style: IconStyle) -> String {
        switch style {
        case .simple: return "square.fill"
        case .text: return "textformat"
        case .image: return "photo.fill"
        case .all: return "square.stack.3d.up.fill"
        case .ai: return "sparkles"
        }
    }
}

// MARK: - Color Picker Grid

struct ColorPickerGrid: View {
    @Binding var selectedColor: String

    private let colors = [
        "#FF6B6B", "#4ECDC4", "#45B7D1", "#FFA07A",
        "#98D8C8", "#F7DC6F", "#BB8FCE", "#85C1E2",
        "#F8B500", "#7DCEA0", "#EC7063", "#5DADE2"
    ]

    var body: some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 40))], spacing: 12) {
            ForEach(colors, id: \.self) { color in
                Circle()
                    .fill(Color(hex: color))
                    .frame(width: 40, height: 40)
                    .overlay(
                        Circle()
                            .strokeBorder(
                                selectedColor == color ? Color.primary : Color.clear,
                                lineWidth: 3
                            )
                    )
                    .onTapGesture {
                        selectedColor = color
                    }
            }
        }
    }
}

// MARK: - Emoji Button

struct EmojiButton: View {
    let emoji: String
    let reason: String
    let isSelected: Bool
    let action: () -> Void

    @State private var showTooltip = false

    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Text(emoji)
                    .font(.system(size: 40))

                Text(reason.split(separator: " ").prefix(2).joined(separator: " "))
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
            .frame(width: 80, height: 80)
            .background(isSelected ? Color.accentColor.opacity(0.2) : Color.clear)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .strokeBorder(isSelected ? Color.accentColor : Color.clear, lineWidth: 2)
            )
        }
        .buttonStyle(.plain)
        .glassEffect(isSelected ? .regular : .clear)
        .help(reason)
    }
}

// MARK: - Color Extension

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }

        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue:  Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}
