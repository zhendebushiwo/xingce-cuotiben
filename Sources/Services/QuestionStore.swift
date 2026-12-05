import Foundation
import UIKit

/// 行测五大模块
let kModules = ["常识判断", "言语理解", "数量关系", "判断推理", "资料分析"]

/// 常见错因，一点即填
let kReasonTags = ["审题漏条件", "知识点没记牢", "计算失误", "选项偷换概念", "时间不够瞎猜", "二选一选错"]

struct WrongQuestion: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var createdAt: Date = Date()
    var module: String = "言语理解"
    var stem: String = ""
    var optionsText: String = ""
    var myAnswer: String = ""
    var rightAnswer: String = ""
    /// 错在哪里
    var reason: String = ""
    /// 考点 / 来源
    var knowledge: String = ""
    var imageName: String? = nil
    var reviewCount: Int = 0
    var mastered: Bool = false
}

final class QuestionStore: ObservableObject {
    @Published var items: [WrongQuestion] = []

    private let fm = FileManager.default

    var docsDir: URL {
        fm.urls(for: .documentDirectory, in: .userDomainMask)[0]
    }

    var imagesDir: URL {
        docsDir.appendingPathComponent("Images", isDirectory: true)
    }

    var jsonURL: URL {
        docsDir.appendingPathComponent("questions.json")
    }

    init() {
        try? fm.createDirectory(at: imagesDir, withIntermediateDirectories: true)
        load()
    }

    // MARK: - 持久化

    func load() {
        guard let data = try? Data(contentsOf: jsonURL) else { return }
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        if let decoded = try? decoder.decode([WrongQuestion].self, from: data) {
            items = decoded
        }
    }

    func save() {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        if let data = try? encoder.encode(items) {
            try? data.write(to: jsonURL, options: .atomic)
        }
    }

    // MARK: - 增删改

    func add(_ q: WrongQuestion) {
        items.insert(q, at: 0)
        save()
    }

    func update(_ q: WrongQuestion) {
        guard let i = items.firstIndex(where: { $0.id == q.id }) else { return }
        items[i] = q
        save()
    }

    func delete(_ q: WrongQuestion) {
        if let name = q.imageName {
            try? fm.removeItem(at: imagesDir.appendingPathComponent(name))
        }
        items.removeAll { $0.id == q.id }
        save()
    }

    // MARK: - 图片

    func imageURL(for q: WrongQuestion) -> URL? {
        guard let name = q.imageName else { return nil }
        return imagesDir.appendingPathComponent(name)
    }

    func saveImage(_ image: UIImage, for id: UUID) -> String? {
        guard let data = image.jpegData(compressionQuality: 0.8) else { return nil }
        let name = id.uuidString + ".jpg"
        let url = imagesDir.appendingPathComponent(name)
        do {
            try data.write(to: url, options: .atomic)
            return name
        } catch {
            return nil
        }
    }

    // MARK: - 导出文字材料

    func exportMarkdown() -> URL {
        var md = "# 行测错题集\n\n"
        md += "导出时间：\(formattedNow())\n\n"
        md += "题量：\(items.count)\n\n"
        md += "---\n\n"

        for (index, q) in items.enumerated() {
            md += "## \(index + 1). 【\(q.module)】\(q.knowledge.isEmpty ? "" : q.knowledge)\n\n"
            md += "**题干**\n\n\(q.stem)\n\n"
            if !q.optionsText.isEmpty {
                md += "**选项**\n\n\(q.optionsText)\n\n"
            }
            md += "**我的答案**：\(q.myAnswer.isEmpty ? "（未填）" : q.myAnswer)\n\n"
            md += "**正确答案**：\(q.rightAnswer.isEmpty ? "（未填）" : q.rightAnswer)\n\n"
            md += "**错在哪里**：\(q.reason.isEmpty ? "（未填）" : q.reason)\n\n"
            if q.imageName != nil {
                md += "> 原题截图：\(index + 1).jpg（见导出文件夹内同名图片）\n\n"
            }
            md += "---\n\n"
        }

        let url = docsDir.appendingPathComponent("行测错题集.md")
        try? md.write(to: url, atomically: true, encoding: .utf8)
        return url
    }

    func exportPlainText() -> URL {
        var txt = "行测错题集（\(formattedNow())）\n\n"
        for (index, q) in items.enumerated() {
            txt += "第\(index + 1)题【\(q.module)】\n"
            txt += "题干：\(q.stem)\n"
            if !q.optionsText.isEmpty { txt += "选项：\(q.optionsText)\n" }
            txt += "我的答案：\(q.myAnswer)　正确答案：\(q.rightAnswer)\n"
            txt += "错在哪里：\(q.reason)\n"
            txt += "考点：\(q.knowledge)\n\n"
        }
        let url = docsDir.appendingPathComponent("行测错题集.txt")
        try? txt.write(to: url, atomically: true, encoding: .utf8)
        return url
    }

    private func formattedNow() -> String {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd HH:mm"
        return f.string(from: Date())
    }
}
