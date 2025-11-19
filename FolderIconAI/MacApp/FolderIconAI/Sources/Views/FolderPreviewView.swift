import SwiftUI

struct FolderPreviewView: View {
    @ObservedObject var viewModel: IconGeneratorViewModel

    var body: some View {
        VStack(spacing: 20) {
            // Folder icon preview
            VStack(spacing: 16) {
                if let generatedIcon = viewModel.generatedIcon {
                    Image(nsImage: generatedIcon)
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(width: 200, height: 200)
                        .clipShape(RoundedRectangle(cornerRadius: 20))
                        .glassEffect(.regular)
                        .transition(.scale.combined(with: .opacity))
                } else if let currentIcon = viewModel.currentIcon {
                    Image(nsImage: currentIcon)
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(width: 200, height: 200)
                        .clipShape(RoundedRectangle(cornerRadius: 20))
                        .glassEffect(.clear)
                }

                if viewModel.isGenerating {
                    ProgressView()
                        .scaleEffect(1.5)
                        .glassEffect(.regular)
                }
            }
            .frame(height: 250)

            // Folder info
            if let folderURL = viewModel.folderURL {
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Image(systemName: "folder.fill")
                            .foregroundStyle(.accent)

                        Text(folderURL.lastPathComponent)
                            .font(.title3)
                            .fontWeight(.semibold)
                            .lineLimit(1)
                    }

                    if let analysis = viewModel.analysis {
                        VStack(alignment: .leading, spacing: 8) {
                            Label("\(analysis.fileCount) files", systemImage: "doc.fill")
                                .font(.caption)
                                .foregroundStyle(.secondary)

                            Text(analysis.summary)
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                                .lineLimit(3)
                                .multilineTextAlignment(.leading)
                        }
                        .glassEffect(.regular.tint(.blue))
                        .padding(12)
                    }
                }
                .padding(.horizontal)
            }

            Spacer()

            // Action buttons
            if viewModel.generatedIcon != nil {
                VStack(spacing: 12) {
                    Button(action: { viewModel.applyIcon() }) {
                        Label("Apply Icon", systemImage: "checkmark.circle.fill")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.large)
                    .glassEffect(.regular)

                    HStack(spacing: 12) {
                        Button(action: { viewModel.revertIcon() }) {
                            Label("Revert", systemImage: "arrow.uturn.backward")
                        }
                        .buttonStyle(.bordered)

                        Button(action: { viewModel.regenerate() }) {
                            Label("Regenerate", systemImage: "arrow.clockwise")
                        }
                        .buttonStyle(.bordered)
                    }
                }
                .padding()
                .glassEffect(.regular)
            }
        }
        .padding(.vertical)
    }
}
