import SwiftUI

struct SettingsView: View {
    @AppStorage("claudeAPIKey") private var apiKey = ""
    @State private var isKeyVisible = false

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    HStack {
                        if isKeyVisible {
                            TextField("sk-ant-…", text: $apiKey)
                                .autocorrectionDisabled()
                                .textInputAutocapitalization(.never)
                        } else {
                            SecureField("sk-ant-…", text: $apiKey)
                        }
                        Button {
                            isKeyVisible.toggle()
                        } label: {
                            Image(systemName: isKeyVisible ? "eye.slash" : "eye")
                                .foregroundStyle(.secondary)
                        }
                        .buttonStyle(.plain)
                    }
                } header: {
                    Text("Claude API Key")
                } footer: {
                    Text("Your key is stored locally on this device and never shared. Get a key at console.anthropic.com.")
                }

                Section("About") {
                    HStack {
                        Text("App")
                        Spacer()
                        Text("Castaway")
                            .foregroundStyle(.secondary)
                    }
                    HStack {
                        Text("Version")
                        Spacer()
                        Text("1.0")
                            .foregroundStyle(.secondary)
                    }
                    HStack {
                        Text("AI Model")
                        Spacer()
                        Text("claude-haiku-4-5")
                            .foregroundStyle(.secondary)
                            .font(.caption.monospaced())
                    }
                }
            }
            .navigationTitle("Settings")
        }
    }
}
