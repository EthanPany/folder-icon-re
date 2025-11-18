import Foundation

struct FolderAnalysisRequest: Codable {
    let folderPath: String
    let apiKey: String

    enum CodingKeys: String, CodingKey {
        case folderPath = "folder_path"
        case apiKey = "api_key"
    }
}

struct EmojiSuggestion: Codable, Identifiable {
    let emoji: String
    let reason: String

    var id: String { emoji }
}

struct FolderAnalysisResponse: Codable {
    let summary: String
    let suggestedEmojis: [EmojiSuggestion]
    let folderName: String
    let fileCount: Int

    enum CodingKeys: String, CodingKey {
        case summary
        case suggestedEmojis = "suggested_emojis"
        case folderName = "folder_name"
        case fileCount = "file_count"
    }
}

struct IconGenerationRequest: Codable {
    let summary: String
    let folderName: String
    let emoji: String?
    let text: String?
    let color: String?
    let style: IconStyle
    let stylePreference: String?
    let apiKey: String

    enum CodingKeys: String, CodingKey {
        case summary
        case folderName = "folder_name"
        case emoji
        case text
        case color
        case style
        case stylePreference = "style_preference"
        case apiKey = "api_key"
    }
}

struct IconGenerationResponse: Codable {
    let imageUrl: String
    let promptUsed: String

    enum CodingKeys: String, CodingKey {
        case imageUrl = "image_url"
        case promptUsed = "prompt_used"
    }
}

enum IconStyle: String, Codable, CaseIterable {
    case simple
    case text
    case image
    case all
    case ai

    var displayName: String {
        switch self {
        case .simple: return "Simple"
        case .text: return "Text"
        case .image: return "Image"
        case .all: return "All"
        case .ai: return "AI"
        }
    }
}
