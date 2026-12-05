import SwiftUI
import UIKit

/// 用于弹出系统分享面板（导出文字材料）
struct ActivityView: UIViewControllerRepresentable {
    let items: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

/// 小缩略图
struct ThumbnailView: View {
    let url: URL?
    var size: CGFloat = 56

    var body: some View {
        Group {
            if let url = url, let image = UIImage(contentsOfFile: url.path) {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
            } else {
                ZStack {
                    Color.gray.opacity(0.12)
                    Image(systemName: "photo")
                        .foregroundColor(.secondary)
                }
            }
        }
        .frame(width: size, height: size)
        .clipped()
        .cornerRadius(8)
    }
}

/// 错因快选标签
struct TagFlow: View {
    @Binding var text: String
    let tags: [String]

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(tags, id: \.self) { tag in
                    Button {
                        if text.isEmpty {
                            text = tag
                        } else if text.contains(tag) {
                            text = text.replacingOccurrences(of: tag, with: "")
                        } else {
                            text += "、" + tag
                        }
                    } label: {
                        Text(tag)
                            .font(.caption)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(text.contains(tag) ? Color.orange.opacity(0.18) : Color.gray.opacity(0.12))
                            .foregroundColor(text.contains(tag) ? .orange : .secondary)
                            .cornerRadius(12)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 2)
        }
    }
}
