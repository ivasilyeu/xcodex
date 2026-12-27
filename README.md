# XCodex 0.1

An Xcode source editor command for reviewing Swift concurrency. Select a function, copy a structured review prompt, then choose where to run it. Works with Xcode’s built-in Codex chat or the included macOS app.

## Try it

1. Open `XCodex.xcodeproj` in Xcode 27.3. Under **Signing & Capabilities**, select your development team for both **XCodex** and **Editor**. Keep automatic signing enabled and run **XCodex** on My Mac. Xcode rejects ad hoc signatures when loading the extension.
2. In System Settings search for **Xcode Source Editor** under Extensions and enable XCodex. Restart Xcode. For development you can also run the Editor scheme and choose Xcode as the host.
3. Select one contiguous range in a Swift file. In **Editor**, look for **Copy Concurrency Review** under XCodex. Assign a shortcut in Xcode Settings → Key Bindings for repeat use.
4. Paste into Codex in Xcode or paste into XCodex, inspect the text and click **Send to Codex CLI**. The second route requires a signed-in Homebrew Codex CLI at `/opt/homebrew/bin/codex` or `/usr/local/bin/codex`. Tested against the flag list for 0.177.4. Xcode’s agent login is separate.

## A one-minute demo

Select the actor below in a scratch Swift file. Before sending, check that only your selection appears beneath the prompt.

```swift
actor Inventory {
    private var stock = 1

    func reserve(authorize: @Sendable () async -> Bool) async -> Bool {
        guard stock > 0 else { return false }
        guard await authorize() else { return false }
        stock -= 1
        return true
    }
}
```

Ask how two callers could both succeed. An actor serializes access, but suspension lets a second call pass the same check. One fix is to reserve stock before awaiting authorization and restore it on failure. Discuss the trade-off of temporarily holding stock.

## Design and limits

- [Command.swift](Editor/Command.swift) adapts XcodeKit to [Review.swift](Editor/Review.swift). The latter handles UTF-16 offsets, exclusive end positions and original line endings. Empty or multiple selections fail without copying the entire file.
- The sandboxed extension replaces the system clipboard. Clipboard history and Universal Clipboard may retain or sync the selection. Never copy secrets. No automatic submission or source edits.
- The optional host app runs outside App Sandbox to launch the CLI. [Runner.swift](App/Runner.swift) passes text via stdin without shell interpolation. It requests ephemeral, read-only execution in a fresh temporary directory and ignores user configuration. Read-only mode still allows reads. The CLI can send data to the service and consume your account quota. Ephemeral mode does not guarantee server-side deletion.
- This is a local development prototype. There is no streaming, cancellation UI, or distribution signing. An Xcode agent skill is a simpler alternative if you only need reusable instructions. XcodeKit gives this version an Editor command and precise control over what is copied.

## Build and check

After configuring signing for both targets, run these commands from the repository root on Apple silicon with Xcode installed in Applications. The script builds in `.build`, so macOS may register a second copy if you also build in Xcode's default DerivedData directory.

```sh
sh build.sh
swiftc Editor/Review.swift Tests/main.swift -o .build/tests
.build/tests
codesign --verify --deep --strict .build/Build/Products/Debug/XCodex.app
```

The checks cover the selection logic. Verify extension registration, clipboard output and the signed-in CLI separately using the demo above.
