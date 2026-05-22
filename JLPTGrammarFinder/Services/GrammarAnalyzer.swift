import Foundation

/// 以本地規則比對句子中使用到的 JLPT 文法，並延伸出相似文法與單字。
struct GrammarAnalyzer {
    private let database: GrammarDatabase

    init(database: GrammarDatabase = .shared) {
        self.database = database
    }

    /// 分析整句。
    func analyze(_ rawSentence: String) -> AnalysisResult {
        let sentence = rawSentence.trimmingCharacters(in: .whitespacesAndNewlines)

        let matches = findMatches(in: sentence)
        let similar = similarGrammar(for: matches)
        let extracted = extractVocabulary(from: sentence)
        let suggested = suggestedVocabulary(for: matches)

        return AnalysisResult(
            sentence: sentence,
            reading: JapaneseReadingService.hiraganaReading(for: sentence),
            matches: matches,
            similarGrammar: similar,
            extractedVocabulary: extracted,
            suggestedVocabulary: suggested
        )
    }

    // MARK: - 文法比對

    private func findMatches(in sentence: String) -> [GrammarMatch] {
        var matches: [GrammarMatch] = []
        var usedIDs = Set<String>()

        for grammar in database.grammarPoints {
            // 較長的 marker 先比對，避免短字串造成誤判。
            let sortedMarkers = grammar.markers.sorted { $0.count > $1.count }
            for marker in sortedMarkers {
                if let range = sentence.range(of: marker) {
                    guard !usedIDs.contains(grammar.id) else { continue }
                    usedIDs.insert(grammar.id)
                    matches.append(GrammarMatch(grammar: grammar, matchedText: marker, range: range))
                    break
                }
            }
        }

        return matches.sorted { $0.grammar.level < $1.grammar.level }
    }

    /// 句子是否使用了指定等級的文法。
    func usesLevel(_ level: JLPTLevel, in sentence: String) -> Bool {
        findMatches(in: sentence).contains { $0.grammar.level == level }
    }

    // MARK: - 相似文法

    private func similarGrammar(for matches: [GrammarMatch]) -> [GrammarPoint] {
        let matchedIDs = Set(matches.map { $0.grammar.id })
        var seen = Set<String>()
        var result: [GrammarPoint] = []

        for match in matches {
            for relatedID in match.grammar.related {
                guard !matchedIDs.contains(relatedID), !seen.contains(relatedID) else { continue }
                if let grammar = database.grammar(id: relatedID) {
                    seen.insert(relatedID)
                    result.append(grammar)
                }
            }
        }
        return result.sorted { $0.level < $1.level }
    }

    // MARK: - 單字

    private func extractVocabulary(from sentence: String) -> [VocabItem] {
        let tokens = JapaneseReadingService.tokenize(sentence)
        var result: [VocabItem] = []
        var seen = Set<String>()

        for token in tokens {
            let word = token.surface
            guard word.count >= 1, !seen.contains(word) else { continue }
            // 略過純標點符號與空白。
            guard word.rangeOfCharacter(from: .alphanumericsAndJapanese) != nil else { continue }
            seen.insert(word)
            result.append(
                VocabItem(
                    word: word,
                    reading: token.reading.isEmpty ? word : token.reading,
                    meaning: "",
                    category: .daily,
                    level: nil
                )
            )
        }
        return result
    }

    private func suggestedVocabulary(for matches: [GrammarMatch]) -> [VocabItem] {
        var result: [VocabItem] = []
        var seen = Set<String>()
        for match in matches {
            for vocab in match.grammar.vocabulary where !seen.contains(vocab.word) {
                seen.insert(vocab.word)
                result.append(vocab)
            }
        }
        return result
    }
}

private extension CharacterSet {
    /// 英數字加上日文（平假名、片假名、漢字）字元集合。
    static let alphanumericsAndJapanese: CharacterSet = {
        var set = CharacterSet.alphanumerics
        set.insert(charactersIn: "\u{3040}"..."\u{309F}") // 平假名
        set.insert(charactersIn: "\u{30A0}"..."\u{30FF}") // 片假名
        set.insert(charactersIn: "\u{4E00}"..."\u{9FFF}") // 常用漢字
        return set
    }()
}
