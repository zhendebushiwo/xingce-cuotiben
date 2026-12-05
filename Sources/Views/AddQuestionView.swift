import SwiftUI
import PhotosUI
import UIKit

struct AddQuestionView: View {
    @ObservedObject var store: QuestionStore
    @Environment(\.dismiss) private var dismiss

    @State private var pickerItem: PhotosPickerItem?
    @State private var image: UIImage?
    @State private var isRecognizing = false

    @State private var module = kModules[1]
    @State private var stem = ""
    @State private var optionsText = ""
    @State private var myAnswer = ""
    @State private var rightAnswer = ""
    @State private var reason = ""
    @State private var knowledge = ""

    var body: some View {
        NavigationView {
            Form {
                Section {
                    PhotosPicker(selection: $pickerItem, matching: .images, photoLibrary: .shared()) {
                        Label(image == nil ? "从相册选择题目截图" : "重新选择截图", systemImage: "photo.on.rectangle")
                    }

                    if let image = image {
                        Image(uiImage: image)
                            .resizable()
                            .scaledToFit()
                            .frame(maxHeight: 200)
                            .cornerRadius(8)
                    }

                    if isRecognizing {
                        HStack(spacing: 8) {
                            ProgressView()
                            Text("正在识别文字…")
                                .font(.footnote)
                                .foregroundColor(.secondary)
                        }
                    }
                } header: {
                    Text("1. 题目截图")
                } footer: {
                    Text("识别在本机完成，不联网、不上传。识别结果可直接改。")
                }

                Section("2. 模块") {
                    Picker("所属模块", selection: $module) {
                        ForEach(kModules, id: \.self) { Text($0) }
                    }
                }

                Section {
                    TextEditor(text: $stem)
                        .frame(minHeight: 110)
                } header: {
                    Text("3. 题干文字")
                } footer: {
                    Text("识别不干净的个别字，在这里手动改一下即可。")
                }

                Section("4. 选项（可选）") {
                    TextEditor(text: $optionsText)
                        .frame(minHeight: 70)
                }

                Section("5. 我的答案 / 正确答案") {
                    TextField("我选的（如 C）", text: $myAnswer)
                    TextField("正确的（如 B）", text: $rightAnswer)
                }

                Section {
                    TagFlow(text: $reason, tags: kReasonTags)
                    TextEditor(text: $reason)
                        .frame(minHeight: 70)
                } header: {
                    Text("6. 错在哪里")
                } footer: {
                    Text("点上面的标签快速填，也可以自己写：是没读懂、算错，还是被选项绕进去了。")
                }

                Section("7. 考点 / 备注（可选）") {
                    TextField("如：中心理解题-转折之后是重点", text: $knowledge)
                }
            }
            .navigationTitle("添加错题")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") { save() }
                        .disabled(image == nil && stem.isEmpty)
                }
            }
            .onChange(of: pickerItem) { newItem in
                handlePick(newItem)
            }
        }
        .navigationViewStyle(.stack)
    }

    private func handlePick(_ item: PhotosPickerItem?) {
        guard let item = item else { return }
        isRecognizing = true
        Task {
            guard let data = try? await item.loadTransferable(type: Data.self),
                  let raw = UIImage(data: data) else {
                isRecognizing = false
                return
            }
            let scaled = OCRService.downscale(raw)
            image = scaled
            OCRService.recognize(image: scaled) { text in
                if !text.isEmpty {
                    stem = text
                }
                isRecognizing = false
            }
        }
    }

    private func save() {
        var q = WrongQuestion()
        q.module = module
        q.stem = stem.trimmingCharacters(in: .whitespacesAndNewlines)
        q.optionsText = optionsText.trimmingCharacters(in: .whitespacesAndNewlines)
        q.myAnswer = myAnswer.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
        q.rightAnswer = rightAnswer.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
        q.reason = reason.trimmingCharacters(in: .whitespacesAndNewlines)
        q.knowledge = knowledge.trimmingCharacters(in: .whitespacesAndNewlines)

        if let image = image {
            q.imageName = store.saveImage(image, for: q.id)
        }

        store.add(q)
        dismiss()
    }
}
