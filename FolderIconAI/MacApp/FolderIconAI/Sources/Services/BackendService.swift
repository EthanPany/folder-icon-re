import Foundation

@MainActor
class BackendService: ObservableObject {
    private let baseURL = "http://127.0.0.1:8765"
    private var backendProcess: Process?

    @Published var isBackendRunning = false

    init() {
        checkBackendHealth()
    }

    // MARK: - Backend Process Management

    func startBackend() {
        guard !isBackendRunning else { return }

        backendProcess = Process()
        backendProcess?.executableURL = URL(fileURLWithPath: "/usr/bin/env")

        // Get the backend path (relative to app bundle or development location)
        let backendPath = findBackendPath()

        backendProcess?.arguments = [
            "uv",
            "run",
            "python",
            "-m",
            "folder_icon_backend"
        ]
        backendProcess?.currentDirectoryURL = backendPath

        do {
            try backendProcess?.run()
            // Wait a bit for the server to start
            Task {
                try? await Task.sleep(nanoseconds: 2_000_000_000)
                await checkBackendHealth()
            }
        } catch {
            print("Failed to start backend: \(error)")
        }
    }

    func stopBackend() {
        backendProcess?.terminate()
        backendProcess = nil
        isBackendRunning = false
    }

    private func findBackendPath() -> URL {
        // Try to find the backend directory
        // In development, it's ../Backend from the MacApp directory
        let fileManager = FileManager.default
        let currentPath = fileManager.currentDirectoryPath

        // Try relative paths
        let possiblePaths = [
            URL(fileURLWithPath: currentPath).appendingPathComponent("../Backend"),
            URL(fileURLWithPath: currentPath).appendingPathComponent("../../Backend"),
            URL(fileURLWithPath: "/home/user/folder-icon-re/FolderIconAI/Backend")
        ]

        for path in possiblePaths {
            if fileManager.fileExists(atPath: path.path) {
                return path
            }
        }

        // Default fallback
        return URL(fileURLWithPath: currentPath)
    }

    func checkBackendHealth() {
        Task {
            do {
                let url = URL(string: "\(baseURL)/health")!
                let (data, _) = try await URLSession.shared.data(from: url)
                if let _ = try? JSONDecoder().decode(HealthResponse.self, from: data) {
                    isBackendRunning = true
                }
            } catch {
                isBackendRunning = false
            }
        }
    }

    // MARK: - API Calls

    func analyzeFolder(path: String, apiKey: String) async throws -> FolderAnalysisResponse {
        let url = URL(string: "\(baseURL)/analyze")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        let requestBody = FolderAnalysisRequest(folderPath: path, apiKey: apiKey)
        request.httpBody = try JSONEncoder().encode(requestBody)

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse,
              (200...299).contains(httpResponse.statusCode) else {
            throw BackendError.invalidResponse
        }

        return try JSONDecoder().decode(FolderAnalysisResponse.self, from: data)
    }

    func generateIcon(
        summary: String,
        folderName: String,
        emoji: String?,
        text: String?,
        color: String?,
        style: IconStyle,
        stylePreference: String?,
        apiKey: String
    ) async throws -> IconGenerationResponse {
        let url = URL(string: "\(baseURL)/generate")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        let requestBody = IconGenerationRequest(
            summary: summary,
            folderName: folderName,
            emoji: emoji,
            text: text,
            color: color,
            style: style,
            stylePreference: stylePreference,
            apiKey: apiKey
        )
        request.httpBody = try JSONEncoder().encode(requestBody)

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse,
              (200...299).contains(httpResponse.statusCode) else {
            throw BackendError.invalidResponse
        }

        return try JSONDecoder().decode(IconGenerationResponse.self, from: data)
    }
}

struct HealthResponse: Codable {
    let status: String
    let version: String
}

enum BackendError: Error {
    case invalidResponse
    case serverNotRunning
}
