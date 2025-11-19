import SwiftUI
import UniformTypeIdentifiers

struct FolderDropZone: View {
    @Binding var isActive: Bool
    let onDrop: (URL) -> Void

    var body: some View {
        RoundedRectangle(cornerRadius: 20)
            .strokeBorder(
                isActive ? Color.accentColor : Color.secondary.opacity(0.3),
                style: StrokeStyle(lineWidth: 3, dash: [10, 5])
            )
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(isActive ? Color.accentColor.opacity(0.1) : Color.clear)
            )
            .glassEffect(.clear)
            .overlay {
                VStack(spacing: 12) {
                    Image(systemName: isActive ? "folder.fill.badge.plus" : "folder.badge.plus")
                        .font(.system(size: 50))
                        .foregroundStyle(isActive ? .accent : .secondary)

                    Text(isActive ? "Drop Folder" : "Drop Zone")
                        .font(.headline)
                        .foregroundStyle(isActive ? .primary : .secondary)
                }
            }
            .onDrop(of: [.fileURL], isTargeted: $isActive) { providers in
                guard let provider = providers.first else { return false }

                provider.loadItem(forTypeIdentifier: UTType.fileURL.identifier, options: nil) { data, error in
                    guard let data = data as? Data,
                          let url = URL(dataRepresentation: data, relativeTo: nil),
                          isDirectory(url: url) else {
                        return
                    }

                    DispatchQueue.main.async {
                        onDrop(url)
                    }
                }

                return true
            }
    }

    private func isDirectory(url: URL) -> Bool {
        var isDir: ObjCBool = false
        FileManager.default.fileExists(atPath: url.path, isDirectory: &isDir)
        return isDir.boolValue
    }
}
