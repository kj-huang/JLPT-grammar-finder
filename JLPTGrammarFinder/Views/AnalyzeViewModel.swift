import SwiftUI
import PhotosUI

@MainActor
final class AnalyzeViewModel: ObservableObject {
    @Published var inputText: String = ""
    @Published var targetLevel: JLPTLevel = .n5
    @Published var result: AnalysisResult?
    @Published var isProcessing = false
    @Published var errorMessage: String?

    private let analyzer = GrammarAnalyzer()
    private let ocrService = OCRService()

    /// 句子是否使用了目前選定的目標等級文法。
    var matchesTargetLevel: Bool {
        guard let result else { return false }
        return result.matches.contains { $0.grammar.level == targetLevel }
    }

    func analyze() {
        let text = inputText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else {
            result = nil
            return
        }
        result = analyzer.analyze(text)
    }

    /// 對選取／拍攝的圖片做 OCR，並把結果填入輸入框。
    func recognizeText(from image: UIImage) {
        isProcessing = true
        errorMessage = nil
        Task {
            do {
                let text = try await ocrService.recognizeText(in: image)
                self.inputText = text
                self.analyze()
            } catch {
                self.errorMessage = error.localizedDescription
            }
            self.isProcessing = false
        }
    }

    func clear() {
        inputText = ""
        result = nil
        errorMessage = nil
    }
}
