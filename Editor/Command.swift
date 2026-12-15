import AppKit
import XcodeKit

final class EditorExtension: NSObject, XCSourceEditorExtension {}

final class ReviewCommand: NSObject, XCSourceEditorCommand {
    func perform(with invocation: XCSourceEditorCommandInvocation,
                 completionHandler finish: @escaping (Error?) -> Void) {
        let buffer = invocation.buffer
        guard buffer.selections.count == 1,
              let range = buffer.selections.firstObject as? XCSourceTextRange,
              let lines = buffer.lines as? [String],
              let prompt = Review.prompt(
                lines: lines,
                start: Position(line: range.start.line, column: range.start.column),
                end: Position(line: range.end.line, column: range.end.column)
              ) else {
            finish(NSError(domain: "XCodex", code: 1, userInfo: [
                NSLocalizedDescriptionKey: "Select one nonempty range of Swift code."
            ]))
            return
        }
        let clipboard = NSPasteboard.general
        clipboard.clearContents()
        guard clipboard.setString(prompt, forType: .string) else {
            finish(NSError(domain: "XCodex", code: 2, userInfo: [
                NSLocalizedDescriptionKey: "Could not copy the review prompt."
            ]))
            return
        }
        finish(nil)
    }
}
