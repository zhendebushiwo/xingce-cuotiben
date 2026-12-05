import SwiftUI

struct ContentView: View {
    @ObservedObject var store: QuestionStore

    @State private var keyword = ""
    @State private var showAdd = false
    @State private var showReview = false
    @State private var shareItems: [Any] = []
    @State private var showShare = false
    @State private var onlyUnmastered = false
    @State private var selectedModule: String? = nil
    @State private var selectedTag: String? = nil

    private var filtered: [WrongQuestion] {
        var list = store.items

        if let module = selectedModule {
            list = list.filter { $0.module == module }
        }
        if let tag = selectedTag {
            list = list.filter { $0.reason.contains(tag) }
        }
        if onlyUnmastered {
            list = list.filter { !$0.mastered }
        }
        if !keyword.isEmpty {
            list = list.filter {
                $0.stem.contains(keyword)
                    || $0.reason.contains(keyword)
                    || $0.knowledge.contains(keyword)
                    || $0.module.contains(keyword)
            }
        }
        return list
    }

    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                filterBar

                List {
                    if filtered.isEmpty {
                        Section {
                            emptyCell
                        }
                    } else {
                        Section {
                            ForEach(filtered) { q in
                                NavigationLink(destination: DetailView(store: store, item: q)) {
                                    QuestionRow(store: store, item: q)
                                }
                            }
                            .onDelete(perform: deleteItems)
                        }
                    }
                }
                .listStyle(.insetGrouped)
            }
            .searchable(text: $keyword, prompt: "搜索题干 / 错因 / 考点")
            .navigationTitle("错题本 \(store.items.count)")
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Menu {
                        Button("导出 Markdown") {
                            shareItems = [store.exportMarkdown()]
                            showShare = true
                        }
                        Button("导出纯文本 txt") {
                            shareItems = [store.exportPlainText()]
                            showShare = true
                        }
                    } label: {
                        Image(systemName: "square.and.arrow.up")
                    }
                }
                ToolbarItemGroup(placement: .navigationBarTrailing) {
                    Button {
                        showReview = true
                    } label: {
                        Image(systemName: "play.circle")
                    }
                    Button {
                        showAdd = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showAdd) {
                AddQuestionView(store: store)
            }
            .sheet(isPresented: $showReview) {
                ReviewView(store: store)
            }
            .sheet(isPresented: $showShare) {
                ActivityView(items: shareItems)
            }
            .safeAreaInset(edge: .bottom) {
                bottomBar
            }
        }
        .navigationViewStyle(.stack)
    }

    // MARK: - 筛选条

    private var filterBar: some View {
        VStack(spacing: 6) {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    chip("全部模块", active: selectedModule == nil) {
                        selectedModule = nil
                    }
                    ForEach(kModules, id: \.self) { module in
                        chip(module, active: selectedModule == module) {
                            selectedModule = (selectedModule == module ? nil : module)
                        }
                    }
                }
                .padding(.horizontal, 12)
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    chip("全部错因", active: selectedTag == nil) {
                        selectedTag = nil
                    }
                    ForEach(kReasonTags, id: \.self) { tag in
                        chip(tag, active: selectedTag == tag) {
                            selectedTag = (selectedTag == tag ? nil : tag)
                        }
                    }
                }
                .padding(.horizontal, 12)
            }
        }
        .padding(.vertical, 8)
        .background(Color(uiColor: .systemGroupedBackground))
        .overlay(
            Divider(), alignment: .bottom
        )
    }

    private func chip(_ title: String, active: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.caption)
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(active ? Color.blue : Color(uiColor: .secondarySystemGroupedBackground))
                .foregroundColor(active ? .white : .primary)
                .cornerRadius(12)
        }
        .buttonStyle(.plain)
    }

    // MARK: - 底部状态条

    private var bottomBar: some View {
        HStack {
            Toggle("只看未掌握", isOn: $onlyUnmastered)
                .font(.footnote)
                .fixedSize()
            Spacer()
            Text("筛选出 \(filtered.count) / 共 \(store.items.count)")
                .font(.footnote)
                .foregroundColor(.secondary)
        }
        .padding(.horizontal)
        .padding(.vertical, 8)
        .background(.ultraThinMaterial)
    }

    private var emptyCell: some View {
        VStack(spacing: 10) {
            Image(systemName: "square.on.square.dashed")
                .font(.system(size: 40))
                .foregroundColor(.secondary)
            Text(store.items.isEmpty
                 ? "还没有错题\n点右上角「+」，从相册选截图导入"
                 : "没有符合当前筛选条件的错题")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 40)
    }

    private func deleteItems(at offsets: IndexSet) {
        let list = filtered
        for index in offsets {
            store.delete(list[index])
        }
    }
}

struct QuestionRow: View {
    @ObservedObject var store: QuestionStore
    let item: WrongQuestion

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            ThumbnailView(url: store.imageURL(for: item), size: 52)

            VStack(alignment: .leading, spacing: 5) {
                HStack(spacing: 6) {
                    Text(item.module)
                        .font(.caption2)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(Color.blue.opacity(0.12))
                        .foregroundColor(.blue)
                        .cornerRadius(4)

                    if item.mastered {
                        Text("已掌握")
                            .font(.caption2)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(Color.green.opacity(0.15))
                            .foregroundColor(.green)
                            .cornerRadius(4)
                    }

                    Spacer()

                    Text(item.createdAt.formatted(date: .numeric, time: .omitted))
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }

                Text(item.stem.isEmpty ? "（未识别到文字）" : item.stem)
                    .font(.subheadline)
                    .lineLimit(2)

                if !item.reason.isEmpty {
                    Text("错因：" + item.reason)
                        .font(.caption)
                        .foregroundColor(.orange)
                        .lineLimit(1)
                }
            }
        }
        .padding(.vertical, 4)
    }
}
