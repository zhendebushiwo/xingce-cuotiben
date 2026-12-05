import SwiftUI
import UIKit

/// 随机复习模式：只抽未掌握的题，先自测，再看答案和错因
struct ReviewView: View {
    @ObservedObject var store: QuestionStore
    @Environment(\.dismiss) private var dismiss

    @State private var queue: [WrongQuestion] = []
    @State private var index = 0
    @State private var revealed = false
    @State private var finished = false
    @State private var correctCount = 0

    var body: some View {
        NavigationView {
            Group {
                if queue.isEmpty {
                    emptyView
                } else if finished {
                    summaryView
                } else {
                    cardView
                }
            }
            .navigationTitle("随机复习")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("结束") { dismiss() }
                }
            }
        }
        .navigationViewStyle(.stack)
        .onAppear {
            if queue.isEmpty && !finished {
                buildQueue()
            }
        }
    }

    // MARK: - 单题卡片

    private var cardView: some View {
        let q = queue[index]
        return ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    Text("第 \(index + 1) / \(queue.count) 题")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Spacer()
                    Text(q.module)
                        .font(.caption2)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(Color.blue.opacity(0.12))
                        .foregroundColor(.blue)
                        .cornerRadius(4)
                }

                if let url = store.imageURL(for: q), let ui = UIImage(contentsOfFile: url.path) {
                    Image(uiImage: ui)
                        .resizable()
                        .scaledToFit()
                        .frame(maxHeight: 240)
                        .cornerRadius(8)
                }

                Text(q.stem.isEmpty ? "（无文字内容）" : q.stem)
                    .font(.body)

                if !q.optionsText.isEmpty {
                    Text(q.optionsText)
                        .font(.callout)
                        .foregroundColor(.secondary)
                }

                if revealed {
                    Divider()
                    infoRow("正确答案", q.rightAnswer.isEmpty ? "（未填）" : q.rightAnswer, .green)
                    infoRow("我上次选的", q.myAnswer.isEmpty ? "（未填）" : q.myAnswer, .secondary)
                    infoRow("错在哪里", q.reason.isEmpty ? "（未填）" : q.reason, .orange)
                    if !q.knowledge.isEmpty {
                        infoRow("考点", q.knowledge, .blue)
                    }

                    HStack(spacing: 12) {
                        Button {
                            mark(true)
                        } label: {
                            Label("答对了", systemImage: "checkmark.circle.fill")
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(.green)

                        Button {
                            mark(false)
                        } label: {
                            Label("还是错", systemImage: "xmark.circle.fill")
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                        }
                        .buttonStyle(.bordered)
                        .tint(.red)
                    }
                    .padding(.top, 8)
                } else {
                    Button {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            revealed = true
                        }
                    } label: {
                        Text("看答案 / 看错因")
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                    }
                    .buttonStyle(.borderedProminent)
                    .padding(.top, 8)
                }
            }
            .padding(16)
        }
    }

    private func infoRow(_ title: String, _ value: String, _ color: Color) -> some View {
        HStack(alignment: .top, spacing: 8) {
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
                .frame(width: 72, alignment: .leading)
            Text(value)
                .font(.callout)
                .foregroundColor(color)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    // MARK: - 空态 / 总结

    private var emptyView: some View {
        VStack(spacing: 14) {
            Image(systemName: "checkmark.seal")
                .font(.system(size: 44))
                .foregroundColor(.green)
            Text("没有待复习的错题")
                .font(.headline)
            Text("所有错题都已标记为「已掌握」。\n想再练，可以在列表里把某些题的「已掌握」关掉。")
                .font(.footnote)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
            Button("关闭") { dismiss() }
                .buttonStyle(.borderedProminent)
                .padding(.top, 8)
        }
        .padding(32)
    }

    private var summaryView: some View {
        VStack(spacing: 14) {
            Image(systemName: "flag.checkered")
                .font(.system(size: 44))
                .foregroundColor(.blue)
            Text("本轮复习完成")
                .font(.headline)
            Text("共 \(queue.count) 题，答对 \(correctCount) 题，正确率 \(accuracyText)")
                .font(.footnote)
                .foregroundColor(.secondary)
            Text("答对 2 次的题会自动标记为「已掌握」")
                .font(.caption2)
                .foregroundColor(.secondary)

            VStack(spacing: 10) {
                Button("再来一轮（只抽未掌握）") {
                    finished = false
                    index = 0
                    revealed = false
                    correctCount = 0
                    buildQueue()
                }
                .buttonStyle(.borderedProminent)

                Button("结束") { dismiss() }
                    .buttonStyle(.bordered)
            }
            .padding(.top, 8)
        }
        .padding(32)
    }

    private var accuracyText: String {
        guard !queue.isEmpty else { return "0%" }
        let rate = Double(correctCount) / Double(queue.count) * 100
        return String(format: "%.0f%%", rate)
    }

    // MARK: - 逻辑

    private func buildQueue() {
        let list = store.items.filter { !$0.mastered }.shuffled()
        queue = list
        index = 0
        revealed = false
        finished = list.isEmpty
    }

    private func mark(_ correct: Bool) {
        guard index < queue.count else { return }
        var q = queue[index]
        q.reviewCount += 1
        if correct {
            correctCount += 1
            if q.reviewCount >= 2 {
                q.mastered = true
            }
        } else {
            q.mastered = false
        }
        store.update(q)
        queue[index] = q

        if index + 1 < queue.count {
            index += 1
            revealed = false
        } else {
            finished = true
        }
    }
}
