import Foundation

enum Runner {
    static func review(_ prompt: String) async throws -> String {
        try await Task.detached {
            let files = FileManager.default
            guard let path = ["/opt/homebrew/bin/codex", "/usr/local/bin/codex"]
                .first(where: files.isExecutableFile(atPath:)) else {
                return "Install the Codex CLI with Homebrew and run codex login."
            }
            let directory = files.temporaryDirectory.appendingPathComponent(UUID().uuidString)
            try files.createDirectory(at: directory, withIntermediateDirectories: false)
            defer { try? files.removeItem(at: directory) }

            let process = Process()
            process.executableURL = URL(fileURLWithPath: path)
            process.currentDirectoryURL = directory
            process.arguments = ["exec", "--ephemeral", "--ignore-user-config",
                                 "--sandbox", "read-only", "--skip-git-repo-check", "-"]
            let input = Pipe()
            let output = Pipe()
            process.standardInput = input
            process.standardOutput = output
            process.standardError = FileHandle.nullDevice
            try process.run()
            try input.fileHandleForWriting.write(contentsOf: Data(prompt.utf8))
            try input.fileHandleForWriting.close()
            let data = output.fileHandleForReading.readDataToEndOfFile()
            process.waitUntilExit()
            guard process.terminationStatus == 0 else {
                return "Codex exited with status \(process.terminationStatus). Check codex login status, your connection and CLI version."
            }
            return String(decoding: data, as: UTF8.self)
        }.value
    }
}
