import SwiftUI

@main
struct XCodex: App {
    @State private var prompt = ""
    @State private var result = ""
    @State private var running = false

    var body: some Scene {
        Window("XCodex · Swift concurrency review", id: "review") {
            VStack(alignment: .leading, spacing: 12) {
                Text("Select Swift code in Xcode → Editor → XCodex → Copy Concurrency Review. Paste below or into Xcode’s Codex chat.")
                TextEditor(text: $prompt).font(.body.monospaced()).disabled(running)
                HStack {
                    Button("Send to Codex CLI") {
                        running = true
                        result = ""
                        Task {
                            do { result = try await Runner.review(prompt) }
                            catch { result = error.localizedDescription }
                            running = false
                        }
                    }.disabled(running || prompt.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    if running { ProgressView().controlSize(.small) }
                    Text("Sends the text above using your CLI account. Read-only tools may access local files.")
                        .font(.caption).foregroundStyle(.secondary)
                }
                Divider()
                ScrollView {
                    Text(result).textSelection(.enabled).frame(maxWidth: .infinity, alignment: .leading)
                }.frame(maxHeight: .infinity)
            }.padding(20).frame(minWidth: 580, minHeight: 450)
        }
    }
}
