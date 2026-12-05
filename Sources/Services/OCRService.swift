import Foundation
import UIKit
import Vision

/// 基于 Apple Vision 的本地文字识别（离线、免费、支持简体中文）
enum OCRService {

    /// 识别图片中的文字，按阅读顺序拼成多行文本
    static func recognize(image: UIImage, completion: @escaping (String) -> Void) {
        guard let cgImage = image.cgImage else {
            completion("")
            return
        }

        let request = VNRecognizeTextRequest { request, _ in
            guard let observations = request.results as? [VNRecognizedTextObservation] else {
                completion("")
                return
            }

            // 按纵向位置从上到下、同一行从左到右排序
            var lines: [(y: CGFloat, x: CGFloat, text: String)] = []
            for obs in observations {
                guard let candidate = obs.topCandidates(1).first else { continue }
                lines.append((obs.boundingBox.midY, obs.boundingBox.minX, candidate.string))
            }
            lines.sort { a, b in
                if abs(a.y - b.y) > 0.012 {
                    return a.y > b.y
                }
                return a.x < b.x
            }

            let text = lines.map { $0.text }.joined(separator: "\n")
            DispatchQueue.main.async {
                completion(text)
            }
        }

        request.recognitionLevel = .accurate
        request.usesLanguageCorrection = true
        request.recognitionLanguages = ["zh-Hans", "en-US"]
        request.minimumTextHeight = 0.008

        DispatchQueue.global(qos: .userInitiated).async {
            let handler = VNImageRequestHandler(cgImage: cgImage, options: [:])
            do {
                try handler.perform([request])
            } catch {
                DispatchQueue.main.async {
                    completion("")
                }
            }
        }
    }

    /// 把超长截图缩小，避免识别过慢 / 内存过大
    static func downscale(_ image: UIImage, maxSide: CGFloat = 1600) -> UIImage {
        let w = image.size.width
        let h = image.size.height
        let longSide = max(w, h)
        guard longSide > maxSide else { return image }

        let scale = maxSide / longSide
        let newSize = CGSize(width: w * scale, height: h * scale)
        let renderer = UIGraphicsImageRenderer(size: newSize)
        return renderer.image { _ in
            image.draw(in: CGRect(origin: .zero, size: newSize))
        }
    }
}
