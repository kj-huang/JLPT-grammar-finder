import Foundation
import Vision
import UIKit

/// 使用 Apple Vision 框架在裝置端辨識日文文字。
struct OCRService {

    enum OCRError: LocalizedError {
        case invalidImage
        case recognitionFailed(String)
        case noTextFound

        var errorDescription: String? {
            switch self {
            case .invalidImage: return "無法讀取這張圖片。"
            case .recognitionFailed(let message): return "文字辨識失敗：\(message)"
            case .noTextFound: return "圖片中找不到可辨識的文字。"
            }
        }
    }

    /// 從圖片辨識日文文字，回傳辨識到的整段文字。
    func recognizeText(in image: UIImage) async throws -> String {
        guard let cgImage = image.cgImage else {
            throw OCRError.invalidImage
        }

        return try await withCheckedThrowingContinuation { continuation in
            let request = VNRecognizeTextRequest { request, error in
                if let error {
                    continuation.resume(throwing: OCRError.recognitionFailed(error.localizedDescription))
                    return
                }

                guard let observations = request.results as? [VNRecognizedTextObservation] else {
                    continuation.resume(throwing: OCRError.noTextFound)
                    return
                }

                let lines = observations.compactMap { $0.topCandidates(1).first?.string }
                let text = lines.joined(separator: "\n")

                if text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    continuation.resume(throwing: OCRError.noTextFound)
                } else {
                    continuation.resume(returning: text)
                }
            }

            request.recognitionLevel = .accurate
            request.usesLanguageCorrection = true
            request.recognitionLanguages = ["ja", "en"]

            let handler = VNImageRequestHandler(cgImage: cgImage, orientation: image.cgOrientation, options: [:])
            DispatchQueue.global(qos: .userInitiated).async {
                do {
                    try handler.perform([request])
                } catch {
                    continuation.resume(throwing: OCRError.recognitionFailed(error.localizedDescription))
                }
            }
        }
    }
}

private extension UIImage {
    /// 將 UIImage 的方向轉成 CGImagePropertyOrientation，確保辨識方向正確。
    var cgOrientation: CGImagePropertyOrientation {
        switch imageOrientation {
        case .up: return .up
        case .upMirrored: return .upMirrored
        case .down: return .down
        case .downMirrored: return .downMirrored
        case .left: return .left
        case .leftMirrored: return .leftMirrored
        case .right: return .right
        case .rightMirrored: return .rightMirrored
        @unknown default: return .up
        }
    }
}
