import Foundation

/// Deterministic check for a "make it sendable" rewrite that hands the other
/// party's thing to the user: the draft is about the roommate's dishes and the
/// rewrite says 「我的碗盤」. `RoastEngine.rewriteAsSendableDetailed` draws the
/// rewrite once more when this fires.
///
/// Why: on macOS 27.3 (2026-12-17, docs/evidence/2026-12-17-macos273-probe,
/// "Result A") the roommate-dishes draft came back as 「我的碗盤」 in 7 of 40
/// runs. The prompt cannot take another rule: adding "keep who did what"
/// flipped the point of view in 3 of 3 tries (`PromptBuilder.rewriteAsSendablePrompt`).
///
/// The rule: the rewrite says "my X" (我的 / 私の / 僕の / 俺の / my), X is in
/// the user's own text, and the user never wrote it as theirs (我的X, 我X;
/// "my X", "my damn X", but not "my roommate's X"). Chinese and Japanese have
/// no word breaks, so only the first character of X is compared, and X must
/// start with a kanji or katakana (「私のこと」 is "me", not a thing).
/// Picked on the 538 rewrites stored on
/// 12-17: it fires on all 18 wrong-owner outputs and on 11 of the other 520
/// (2 %: "my shins", 「私の注意」), where the only cost is the second draw.
/// Drafts that name the user's own thing without "my" (「我做的專案」, "the
/// report I wrote") fire more often than that, at the same cost.
enum RewriteOwnerCheck {

    static func suspectsOwnerFlip(_ rewrite: String, userText: String) -> Bool {
        for marker in ["我的", "私の", "僕の", "俺の"] {
            var searchStart = rewrite.startIndex
            while let found = rewrite.range(of: marker, range: searchStart..<rewrite.endIndex) {
                searchStart = found.upperBound
                guard found.upperBound < rewrite.endIndex else { break }
                let first = rewrite[found.upperBound]
                guard isKanjiOrKatakana(first) else { continue }
                let x = String(first)
                if userText.contains(x),
                   !userText.contains(marker + x),
                   !userText.contains(String(marker.first!) + x) {
                    return true
                }
            }
        }
        let ns = rewrite as NSString
        let myWord = try! NSRegularExpression(pattern: #"\bmy\s+([a-z][a-z'\-]*)"#, options: .caseInsensitive)
        for match in myWord.matches(in: rewrite, range: NSRange(location: 0, length: ns.length)) {
            let word = NSRegularExpression.escapedPattern(for: ns.substring(with: match.range(at: 1)))
            if matches(#"\b"# + word + #"\b"#, in: userText),
               !matches(#"\bmy\s+(?:[a-z\-]+\s+){0,2}"# + word + #"\b"#, in: userText) {
                return true
            }
        }
        return false
    }

    private static func matches(_ pattern: String, in text: String) -> Bool {
        text.range(of: pattern, options: [.regularExpression, .caseInsensitive]) != nil
    }

    private static func isKanjiOrKatakana(_ c: Character) -> Bool {
        guard let v = c.unicodeScalars.first?.value else { return false }
        return (0x30A0...0x30FF).contains(v) || (0x3400...0x9FFF).contains(v) || (0xF900...0xFAFF).contains(v)
    }
}
