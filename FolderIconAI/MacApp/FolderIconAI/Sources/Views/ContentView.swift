import SwiftUI

struct ContentView: View {
    @EnvironmentObject var appState: AppState
    @StateObject private var viewModel = IconGeneratorViewModel()
    @StateObject private var backendService = BackendService()

    @State private var isExpanded = false
    @Namespace private var glassNamespace

    var body: some View {
        GlassEffectContainer {
            if !isExpanded {
                // Vertical compact view - initial state
                compactView
                    .glassEffectID("mainContainer", in: glassNamespace)
                    .frame(width: 400, height: 500)
            } else {
                // Horizontal expanded view - after folder drop
                expandedView
                    .glassEffectID("mainContainer", in: glassNamespace)
                    .frame(width: 900, height: 600)
            }
        }
        .animation(.smooth(duration: 0.6), value: isExpanded)
        .onAppear {
            backendService.startBackend()
        }
        .onDisappear {
            backendService.stopBackend()
        }
    }

    // MARK: - Compact View

    private var compactView: some View {
        VStack(spacing: 0) {
            // Header
            VStack(spacing: 12) {
                Image(systemName: "folder.badge.plus")
                    .font(.system(size: 60))
                    .foregroundStyle(.tint)
                    .symbolEffect(.bounce, value: viewModel.folderURL)

                Text("Drag a Folder Here")
                    .font(.title2)
                    .fontWeight(.medium)

                Text("AI will analyze and create a custom icon")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            .padding(.top, 80)

            Spacer()

            // Drop zone
            FolderDropZone(isActive: $viewModel.isDragging) {
                handleFolderDrop($0)
            }
            .frame(height: 200)
            .padding(.horizontal, 40)

            Spacer()

            // Backend status
            HStack {
                Circle()
                    .fill(backendService.isBackendRunning ? Color.green : Color.red)
                    .frame(width: 8, height: 8)

                Text(backendService.isBackendRunning ? "Backend Ready" : "Starting Backend...")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .padding(.bottom, 20)
        }
    }

    // MARK: - Expanded View

    private var expandedView: some View {
        HStack(spacing: 0) {
            // Left side - Folder preview
            FolderPreviewView(viewModel: viewModel)
                .frame(width: 400)
                .glassEffect(.regular)

            Divider()

            // Right side - Settings panel
            SettingsPanelView(viewModel: viewModel, backendService: backendService)
                .frame(width: 500)
                .glassEffect(.regular)
        }
    }

    // MARK: - Actions

    private func handleFolderDrop(_ url: URL) {
        viewModel.folderURL = url
        appState.selectedFolder = url

        withAnimation(.smooth(duration: 0.6)) {
            isExpanded = true
        }

        // Start analysis
        Task {
            await viewModel.analyzeFolder(
                backendService: backendService,
                apiKey: appState.openAIAPIKey
            )
        }
    }
}

#Preview {
    ContentView()
        .environmentObject(AppState())
        .frame(width: 400, height: 500)
}
