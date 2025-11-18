import Foundation
import AppKit

class IconService {
    /// Set a custom icon for a folder
    static func setFolderIcon(folderURL: URL, iconImageURL: URL) throws {
        guard let image = NSImage(contentsOf: iconImageURL) else {
            throw IconError.invalidImage
        }

        // Set the icon using NSWorkspace
        NSWorkspace.shared.setIcon(image, forFile: folderURL.path, options: [])
    }

    /// Get the current icon for a folder
    static func getFolderIcon(folderURL: URL) -> NSImage? {
        return NSWorkspace.shared.icon(forFile: folderURL.path)
    }

    /// Remove custom icon from a folder (revert to default)
    static func removeFolderIcon(folderURL: URL) throws {
        // Setting nil removes the custom icon
        NSWorkspace.shared.setIcon(nil, forFile: folderURL.path, options: [])
    }

    /// Save icon history for undo functionality
    static func saveIconHistory(folderURL: URL, originalIcon: NSImage) {
        let historyPath = getHistoryPath(for: folderURL)

        guard let tiffData = originalIcon.tiffRepresentation,
              let bitmapImage = NSBitmapImageRep(data: tiffData),
              let pngData = bitmapImage.representation(using: .png, properties: [:]) else {
            return
        }

        try? pngData.write(to: historyPath)
    }

    /// Restore icon from history
    static func restoreIconFromHistory(folderURL: URL) throws {
        let historyPath = getHistoryPath(for: folderURL)

        guard let image = NSImage(contentsOf: historyPath) else {
            throw IconError.noHistoryFound
        }

        try setFolderIcon(folderURL: folderURL, iconImageURL: historyPath)

        // Clean up history file
        try? FileManager.default.removeItem(at: historyPath)
    }

    private static func getHistoryPath(for folderURL: URL) -> URL {
        let appSupport = FileManager.default.urls(
            for: .applicationSupportDirectory,
            in: .userDomainMask
        ).first!

        let historyDir = appSupport.appendingPathComponent("FolderIconAI/History")
        try? FileManager.default.createDirectory(
            at: historyDir,
            withIntermediateDirectories: true
        )

        let folderHash = folderURL.path.hash
        return historyDir.appendingPathComponent("\(folderHash).png")
    }
}

enum IconError: Error {
    case invalidImage
    case noHistoryFound
    case permissionDenied
}
