import SwiftUI

struct DetailView: View {
    @ObservedObject var store: QuestionStore

    @State private var draft: WrongQuestion
    @State private var showShare = false
    @State private var shareItems: [Any] = []

    init(store: QuestionStore, item: WrongQuestion) {
        self._store = ObservedObject(wrappedValue: store)
        self._draft = State(initialValue: item)
    }

    var body: some View {
        Form {
            if let url = store.imageURL(for: draft), let ui = UIImage(contentsOfFile: url.path) {
                Section {
                    Image(uiImage: ui)
                        .resizable()
                        .scaledToFit()
                        .frame(maxHeight: 260)
                        .cornerRadius(8)
                }
            }

            Section("模块") {
                Picker("所属模块", selection: $draft.module) {
                    ForEach(kModules, id: \.self) { Text($0) }
                }
            }

            Section("题干") {
                TextEditor(text: $draft.stem)
                    .frame(minHeight: 120)
            }

            Section("选项") {
                TextEditor(text: $draft.optionsText)
                    .frame(minHeight: 80)
            }

            Section("答案") {
                TextField("我选的", text: $draft.myAnswer)
                TextField("正确的", text: $draft.rightAnswer)
            }

            Section("错在哪里") {
                TagFlow(text: $draft.reason, tags: kReasonTags)
                TextEditor(text: $draft.reason)
                    .frame(minHeight: 90)
            }

            Section("考点 / 备注") {
                TextField("考点", text: $draft.knowledge)
            }

            Section {
                Toggle("已掌握（可归档）", isOn: $draft.mastered)
                Stepper("复习次数：\(draft.reviewCount)", value: $draft.reviewCount, in: 0...99)
            }

            Section {
                Button {
                    shareItems = [singleText(draft)]
                    showShare = true
                } label: {
                    Label("导出这一题（纯文本）", systemImage: "doc.text")
                }
            }
        }
        .navigationTitle("错题详情")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button("保存") {
                    store.update(draft)
                }
            }
        }
        .sheet(isPresented: $showShare) {
            ActivityView(items: shareItems)
        }
    }

    private func singleText(_ q: WrongQuestion) -> String {
        var text = "【\(q.module)】\(q.knowledge)\n\n"
        text += "题干：\n\(q.stem)\n\n"
        if !q.optionsText.isEmpty { text += "选项：\n\(q.optionsText)\n\n" }
        text += "我选的：\(q.myAnswer)　正确答案：\(q.rightAnswer)\n"
        text += "错在哪里：\(q.reason)\n"
        return text
    }
}
