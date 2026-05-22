import Foundation

/// JLPT 等級，N5（最簡單）到 N1（最難）。
enum JLPTLevel: String, Codable, CaseIterable, Identifiable, Comparable {
    case n5 = "N5"
    case n4 = "N4"
    case n3 = "N3"
    case n2 = "N2"
    case n1 = "N1"

    var id: String { rawValue }

    /// 數字越大代表越進階，方便排序與比較。
    var rank: Int {
        switch self {
        case .n5: return 1
        case .n4: return 2
        case .n3: return 3
        case .n2: return 4
        case .n1: return 5
        }
    }

    var displayName: String { rawValue }

    static func < (lhs: JLPTLevel, rhs: JLPTLevel) -> Bool {
        lhs.rank < rhs.rank
    }
}

/// 例句，包含日文、讀音與中文翻譯。
struct GrammarExample: Codable, Hashable {
    let japanese: String
    let reading: String
    let chinese: String
}

/// 一個文法點。
struct GrammarPoint: Codable, Identifiable, Hashable {
    let id: String
    /// 文法型態，例如「〜なければならない」。
    let pattern: String
    let level: JLPTLevel
    /// 中文意思說明。
    let meaning: String
    /// 接續結構，例如「動詞ない形 + なければならない」。
    let structure: String
    let examples: [GrammarExample]
    /// 用來在句子中比對的關鍵字串（命中其一即視為使用了此文法）。
    let markers: [String]
    /// 相關／容易混淆的文法點 id。
    let related: [String]
    /// 與此文法常一起出現、值得學習的單字。
    let vocabulary: [VocabItem]
}

/// 單字。
struct VocabItem: Codable, Hashable, Identifiable {
    var id: String { word }
    let word: String
    let reading: String
    let meaning: String
    /// 來源分類：考試用字或日常用字。
    let category: VocabCategory
    let level: JLPTLevel?
}

enum VocabCategory: String, Codable {
    case exam = "考試"
    case daily = "日常"

    var displayName: String { rawValue }
}

/// 句子中命中某個文法點的結果。
struct GrammarMatch: Identifiable, Hashable {
    var id: String { grammar.id }
    let grammar: GrammarPoint
    /// 在句子中實際命中的關鍵字串。
    let matchedText: String
    /// 命中位置（以字元為單位），方便畫面標示。
    let range: Range<String.Index>?
}

/// 分析整句後的完整結果。
struct AnalysisResult {
    /// 原始輸入句子。
    let sentence: String
    /// 整句的假名讀音（含漢字轉寫）。
    let reading: String
    /// 命中的文法點，依等級排序。
    let matches: [GrammarMatch]
    /// 由命中文法延伸出的相似／易混淆文法。
    let similarGrammar: [GrammarPoint]
    /// 從句子擷取出的單字（含讀音）。
    let extractedVocabulary: [VocabItem]
    /// 由命中文法建議延伸學習的單字。
    let suggestedVocabulary: [VocabItem]

    var isEmpty: Bool { matches.isEmpty }

    /// 句子整體所涵蓋的最高等級。
    var highestLevel: JLPTLevel? {
        matches.map { $0.grammar.level }.max()
    }
}
