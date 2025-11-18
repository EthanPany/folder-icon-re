import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var appState: AppState
    @State private var apiKeyInput: String = ""
    @State private var showingAPIKey = false

    var body: some View {
        Form {
            Section {
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Image(systemName: "key.fill")
                            .foregroundStyle(.accent)

                        Text("OpenAI API Key")
                            .font(.headline)

                        Spacer()

                        Button(action: {
                            showingAPIKey.toggle()
                        }) {
                            Image(systemName: showingAPIKey ? "eye.slash.fill" : "eye.fill")
                        }
                        .buttonStyle(.plain)
                    }

                    if showingAPIKey {
                        SecureField("sk-...", text: $apiKeyInput)
                            .textFieldStyle(.roundedBorder)
                    } else {
                        TextField("sk-...", text: $apiKeyInput)
                            .textFieldStyle(.roundedBorder)
                    }

                    HStack {
                        Text(appState.openAIAPIKey.isEmpty ? "Not configured" : "Configured")
                            .font(.caption)
                            .foregroundStyle(appState.openAIAPIKey.isEmpty ? .red : .green)

                        Spacer()

                        Button("Get API Key") {
                            if let url = URL(string: "https://platform.openai.com/api-keys") {
                                NSWorkspace.shared.open(url)
                            }
                        }
                        .buttonStyle(.link)
                        .font(.caption)
                    }
                }
                .glassEffect(.regular.tint(.blue))
                .padding()
            }

            Section {
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Image(systemName: "gearshape.2.fill")
                            .foregroundStyle(.accent)

                        Text("Model Settings")
                            .font(.headline)
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text("Language Model:")
                                .font(.subheadline)

                            Spacer()

                            Text("GPT-4o-mini")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }

                        HStack {
                            Text("Image Model:")
                                .font(.subheadline)

                            Spacer()

                            Text("GPT Image 1")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }

                        Text("These models provide the best balance of quality and cost for folder icon generation.")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                            .padding(.top, 4)
                    }
                }
                .glassEffect(.regular.tint(.purple))
                .padding()
            }

            Section {
                HStack {
                    Button("Clear API Key") {
                        appState.deleteAPIKey()
                        apiKeyInput = ""
                    }
                    .buttonStyle(.bordered)
                    .foregroundStyle(.red)

                    Spacer()

                    Button("Save") {
                        appState.saveAPIKey(apiKeyInput)
                    }
                    .buttonStyle(.borderedProminent)
                    .disabled(apiKeyInput.isEmpty)
                }
            }
        }
        .formStyle(.grouped)
        .frame(width: 500, height: 400)
        .glassEffect(.clear)
        .onAppear {
            apiKeyInput = appState.openAIAPIKey
        }
    }
}

#Preview {
    SettingsView()
        .environmentObject(AppState())
}
