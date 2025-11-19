import SwiftUI
import AppKit

@MainActor
class IconGeneratorViewModel: ObservableObject {
    // Folder state
    @Published var folderURL: URL?
    @Published var currentIcon: NSImage?
    @Published var generatedIcon: NSImage?
    @Published var isDragging = false

    // Analysis state
    @Published var analysis: FolderAnalysisResponse?
    @Published var isAnalyzing = false
    @Published var isGenerating = false

    // User settings
    @Published var selectedStyle: IconStyle = .ai
    @Published var selectedColor: String = "#4ECDC4"
    @Published var selectedEmoji: String = ""
    @Published var textContent: String = ""
    @Published var showText: Bool = false
    @Published var stylePreference: String = ""

    // Error handling
    @Published var errorMessage: String?

    // Icon history for undo
    private var originalIconPath: URL?

    // MARK: - Folder Analysis

    func analyzeFolder(backendService: BackendService, apiKey: String) async {
        guard let folderURL = folderURL else { return }

        isAnalyzing = true
        errorMessage = nil

        do {
            // Load current icon
            currentIcon = IconService.getFolderIcon(folderURL: folderURL)

            // Analyze folder
            let response = try await backendService.analyzeFolder(
                path: folderURL.path,
                apiKey: apiKey
            )

            analysis = response

            // Pre-select first suggested emoji
            if let firstEmoji = response.suggestedEmojis.first {
                selectedEmoji = firstEmoji.emoji
            }

        } catch {
            errorMessage = "Analysis failed: \(error.localizedDescription)"
        }

        isAnalyzing = false
    }

    // MARK: - Icon Generation

    func generateIcon(backendService: BackendService, apiKey: String) async {
        guard let analysis = analysis,
              let folderURL = folderURL else { return }

        isGenerating = true
        errorMessage = nil

        do {
            let response = try await backendService.generateIcon(
                summary: analysis.summary,
                folderName: analysis.folderName,
                emoji: selectedEmoji.isEmpty ? nil : selectedEmoji,
                text: showText ? textContent : nil,
                color: selectedColor,
                style: selectedStyle,
                stylePreference: stylePreference.isEmpty ? nil : stylePreference,
                apiKey: apiKey
            )

            // Load generated icon
            let iconURL = URL(fileURLWithPath: response.imageUrl)
            if let image = NSImage(contentsOf: iconURL) {
                generatedIcon = image
            }

        } catch {
            errorMessage = "Generation failed: \(error.localizedDescription)"
        }

        isGenerating = false
    }

    // MARK: - Icon Actions

    func applyIcon() {
        guard let folderURL = folderURL,
              let generatedIcon = generatedIcon else { return }

        do {
            // Save current icon for undo
            if let currentIcon = currentIcon {
                IconService.saveIconHistory(folderURL: folderURL, originalIcon: currentIcon)
            }

            // Create temporary file for the generated icon
            let tempURL = FileManager.default.temporaryDirectory
                .appendingPathComponent(UUID().uuidString)
                .appendingPathExtension("png")

            if let tiffData = generatedIcon.tiffRepresentation,
               let bitmapImage = NSBitmapImageRep(data: tiffData),
               let pngData = bitmapImage.representation(using: .png, properties: [:]) {
                try pngData.write(to: tempURL)

                // Apply icon
                try IconService.setFolderIcon(folderURL: folderURL, iconImageURL: tempURL)

                // Clean up
                try? FileManager.default.removeItem(at: tempURL)

                // Update current icon
                currentIcon = generatedIcon
            }

        } catch {
            errorMessage = "Failed to apply icon: \(error.localizedDescription)"
        }
    }

    func revertIcon() {
        guard let folderURL = folderURL else { return }

        do {
            try IconService.restoreIconFromHistory(folderURL: folderURL)
            generatedIcon = nil
            currentIcon = IconService.getFolderIcon(folderURL: folderURL)
        } catch {
            // If no history, remove custom icon
            try? IconService.removeFolderIcon(folderURL: folderURL)
            currentIcon = IconService.getFolderIcon(folderURL: folderURL)
            generatedIcon = nil
        }
    }

    func regenerate() {
        generatedIcon = nil
    }

    // MARK: - Reset

    func reset() {
        folderURL = nil
        currentIcon = nil
        generatedIcon = nil
        analysis = nil
        selectedEmoji = ""
        textContent = ""
        showText = false
        stylePreference = ""
        errorMessage = nil
    }
}
