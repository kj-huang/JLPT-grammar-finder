import Foundation

/// 提供日文句子的假名讀音與單字斷詞（使用 CFStringTokenizer）。
struct JapaneseReadingService {

    /// 將整句日文轉成平假名讀音（漢字會被轉寫成假名）。
    static func hiraganaReading(for text: String) -> String {
        let tokens = tokenize(text)
        guard !tokens.isEmpty else { return text }
        return tokens.map { $0.reading.isEmpty ? $0.surface : $0.reading }.joined()
    }

    /// 一個斷詞結果。
    struct Token {
        /// 原始文字。
        let surface: String
        /// 平假名讀音。
        let reading: String
    }

    /// 將句子斷詞，並附上每個詞的平假名讀音。
    static func tokenize(_ text: String) -> [Token] {
        guard !text.isEmpty else { return [] }

        let cfText = text as CFString
        let range = CFRangeMake(0, CFStringGetLength(cfText))
        let locale = CFLocaleCreate(kCFAllocatorDefault, CFLocaleIdentifier("ja" as CFString))
        let tokenizer = CFStringTokenizerCreate(
            kCFAllocatorDefault,
            cfText,
            range,
            kCFStringTokenizerUnitWordBoundary,
            locale
        )

        var tokens: [Token] = []
        var tokenType = CFStringTokenizerAdvanceToNextToken(tokenizer)
        while tokenType != [] {
            let tokenRange = CFStringTokenizerGetCurrentTokenRange(tokenizer)
            if let surface = substring(of: cfText, range: tokenRange) {
                let reading = latinTranscription(for: tokenizer).flatMap { romajiToHiragana($0) } ?? ""
                tokens.append(Token(surface: surface, reading: reading))
            }
            tokenType = CFStringTokenizerAdvanceToNextToken(tokenizer)
        }
        return tokens
    }

    // MARK: - 私有工具

    private static func substring(of text: CFString, range: CFRange) -> String? {
        guard range.length > 0 else { return nil }
        let buffer = UnsafeMutablePointer<UniChar>.allocate(capacity: range.length)
        defer { buffer.deallocate() }
        CFStringGetCharacters(text, range, buffer)
        return String(utf16CodeUnits: buffer, count: range.length)
    }

    private static func latinTranscription(for tokenizer: CFStringTokenizer) -> String? {
        let copied = CFStringTokenizerCopyCurrentTokenAttribute(
            tokenizer,
            kCFStringTokenizerAttributeLatinTranscription
        )
        return copied as? String
    }

    /// 將羅馬拼音轉成平假名。
    private static func romajiToHiragana(_ romaji: String) -> String? {
        let mutable = NSMutableString(string: romaji) as CFMutableString
        var range = CFRangeMake(0, CFStringGetLength(mutable))
        guard CFStringTransform(mutable, &range, kCFStringTransformLatinHiragana, false) else {
            return nil
        }
        return mutable as String
    }
}
