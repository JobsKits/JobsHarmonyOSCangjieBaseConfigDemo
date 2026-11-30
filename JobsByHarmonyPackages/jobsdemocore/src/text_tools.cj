package jobsdemocore

import std.unicode.*

public class TextSummary {
    public let characterCount: Int64
    public let wordCount: Int64
    public let lineCount: Int64

    public init(characterCount: Int64, wordCount: Int64, lineCount: Int64) {
        this.characterCount = characterCount
        this.wordCount = wordCount
        this.lineCount = lineCount
    }
}

public func summarizeText(value: String): TextSummary {
    let normalized = value.replace("\r\n", "\n").replace("\r", "\n")
    let characters = normalized.toRuneArray()
    if (characters.isEmpty()) {
        return TextSummary(0, 0, 0)
    }

    var words: Int64 = 0
    var lines: Int64 = 1
    var inWord = false
    for (character in characters) {
        if (character == r'\n') {
            lines++
        }
        if (character.isWhiteSpace()) {
            inWord = false
        } else if (!inWord) {
            words++
            inWord = true
        }
    }
    return TextSummary(characters.size, words, lines)
}
