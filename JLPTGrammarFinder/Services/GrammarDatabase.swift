import Foundation

/// 載入並提供文法資料庫（來自 bundle 內的 grammar.json）。
final class GrammarDatabase {
    static let shared = GrammarDatabase()

    let grammarPoints: [GrammarPoint]
    private let index: [String: GrammarPoint]

    private init() {
        self.grammarPoints = GrammarDatabase.loadGrammarPoints()
        self.index = Dictionary(uniqueKeysWithValues: grammarPoints.map { ($0.id, $0) })
    }

    /// 依 id 取得文法點。
    func grammar(id: String) -> GrammarPoint? {
        index[id]
    }

    /// 依等級篩選文法點。
    func grammarPoints(for level: JLPTLevel) -> [GrammarPoint] {
        grammarPoints.filter { $0.level == level }
    }

    private static func loadGrammarPoints() -> [GrammarPoint] {
        guard let url = Bundle.main.url(forResource: "grammar", withExtension: "json") else {
            assertionFailure("找不到 grammar.json，請確認檔案已加入 bundle。")
            return []
        }
        do {
            let data = try Data(contentsOf: url)
            return try JSONDecoder().decode([GrammarPoint].self, from: data)
        } catch {
            assertionFailure("解析 grammar.json 失敗：\(error)")
            return []
        }
    }
}
