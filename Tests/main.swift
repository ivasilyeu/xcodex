import Foundation

func review(_ start: Int, _ endLine: Int, _ end: Int) -> String? {
    Review.prompt(lines: ["🚀 let a\r\n", "next()\n"], start: .init(line: 0, column: start),
                  end: .init(line: endLine, column: end))
}

precondition(review(3, 0, 6)?.hasSuffix("\nlet") == true)
precondition(review(3, 1, 0)?.hasSuffix("let a\r\n") == true)
precondition(review(3, 1, 4)?.hasSuffix("let a\r\nnext") == true)
precondition(review(0, 2, 0)?.hasSuffix("next()\n") == true)
precondition(review(1, 0, 3) == nil)
precondition(review(3, 0, 3) == nil)
precondition(review(2, 0, 3) == nil)
precondition(review(0, 3, 0) == nil)
print("8 selection checks passed")
