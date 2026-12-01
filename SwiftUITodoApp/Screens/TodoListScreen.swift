//
//  TodoListView.swift
//  SwiftUITodoApp (iOS)
//
//  Created by Chung Wei Leong on 20/02/2021.
//

import SwiftData
import SwiftUI

struct TodoListScreen: View {
    @Environment(\.modelContext) private var modelContext
    @State private var selectedID: UUID?
    @State private var isTodoSheetPresented = false

    @Query(
        sort: [SortDescriptor(\TodoItem.createdAt, order: .reverse)]
    )
    private var items: [TodoItem]

    private var incompletedItems: [TodoItem] {
        items.filter { $0.isDone == false }
    }

    private var completedItems: [TodoItem] {
        items.filter { $0.isDone == true }
    }

    private func deleteItem(_ item: TodoItem) {
        if selectedID == item.id {
            selectedID = nil
        }
        modelContext.delete(item)
    }

    var body: some View {
        Group {
            if items.isEmpty {
                NavigationStack {
                    emptyView
                        .background(TodoPaper())
                        .navigationBarTitleDisplayMode(.inline)
                }
            } else {
                NavigationSplitView {
                    List(selection: $selectedID) {
                        todoSection("In Progress", items: incompletedItems, tint: .accentColor)
                        todoSection("Completed", items: completedItems, tint: .completedTodo)
                    }
                    .listStyle(.plain)
                    .scrollContentBackground(.hidden)
                    .safeAreaInset(edge: .top, spacing: 0) {
                        Text("My Todos")
                            .font(.todoHeading(.largeTitle))
                            .accessibilityAddTraits(.isHeader)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.horizontal, 24)
                            .padding(.vertical, 12)
                    }
                    .background(TodoPaper())
                    .navigationBarTitleDisplayMode(.inline)
                    .toolbar { addButton }
                } detail: {
                    if let item = items.first(where: { $0.id == selectedID }) {
                        TodoDetailView(item: item)
                    } else {
                        VStack(spacing: 14) {
                            TodoIllustration(subject: .selection)
                            Text("Select a Todo")
                                .font(.todoHeading(.title))
                                .accessibilityAddTraits(.isHeader)
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .background(TodoPaper())
                    }
                }
                .navigationSplitViewStyle(.balanced)
            }
        }
        .sheet(isPresented: $isTodoSheetPresented) {
            TodoFormSheet()
        }
    }

    @ViewBuilder
    private func todoSection(_ title: LocalizedStringKey, items: [TodoItem], tint: Color) -> some View {
        if !items.isEmpty {
            Section {
                ForEach(items, id: \.id) { item in
                    TodoListItem(item: item, onDelete: deleteItem)
                        .listRowBackground(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(selectedID == item.id ? tint.opacity(0.10) : .clear)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 2)
                        )
                }
            } header: {
                HStack {
                    Text(title)
                    Spacer()
                    Text(items.count, format: .number)
                        .monospacedDigit()
                }
                .font(.subheadline.weight(.semibold))
                .textCase(nil)
                .foregroundStyle(tint)
                .accessibilityElement(children: .combine)
            }
        }
    }

    private var addButton: some ToolbarContent {
        ToolbarItem(placement: .primaryAction) {
            Button {
                isTodoSheetPresented = true
            } label: {
                Label("New Todo", systemImage: "plus")
            }
        }
    }

    private var emptyView: some View {
        GeometryReader { geometry in
            ScrollView {
                emptyContent
                    .frame(maxWidth: .infinity, minHeight: geometry.size.height)
            }
        }
    }

    private var emptyContent: some View {
        VStack(spacing: 12) {
            TodoIllustration(subject: .checklist)
                .padding(.bottom, 10)
            Text("No todos yet")
                .font(.todoHeading(.largeTitle))
                .accessibilityAddTraits(.isHeader)
            Button {
                isTodoSheetPresented = true
            } label: {
                Label("Add a todo", systemImage: "plus")
                    .font(.headline)
                    .padding(.horizontal, 8)
            }
            .buttonStyle(.borderedProminent)
            .buttonBorderShape(.capsule)
            .controlSize(.large)
        }
        .multilineTextAlignment(.center)
        .frame(maxWidth: 320)
        .padding()
    }
}

private struct TodoDetailView: View {
    @Bindable var item: TodoItem
    private var statusColor: Color { item.isDone ? .completedTodo : .accentColor }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 32) {
                VStack(alignment: .leading, spacing: 12) {
                    statusMenu
                    Text(item.title)
                        .font(.todoHeading(.largeTitle))
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityAddTraits(.isHeader)
                    Text("Created \(item.createdAt, format: .dateTime.month(.wide).day().year())")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                if !item.note.isEmpty {
                    VStack(alignment: .leading, spacing: 14) {
                        Divider()
                            .padding(.bottom, 6)
                        Label("Note", systemImage: "text.alignleft")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(.secondary)
                            .accessibilityAddTraits(.isHeader)
                        Text(item.note)
                            .font(.body)
                            .lineSpacing(4)
                            .textSelection(.enabled)
                    }
                }
            }
            .frame(maxWidth: 560, alignment: .leading)
            .padding(.horizontal, 24)
            .padding(.vertical, 28)
            .frame(maxWidth: .infinity)
        }
        .background(TodoPaper(tint: statusColor))
        .navigationBarTitleDisplayMode(.inline)
    }

    private var statusMenu: some View {
        Menu {
            Picker("Status", selection: $item.isDone) {
                Text("In Progress").tag(false)
                Text("Completed").tag(true)
            }
        } label: {
            HStack(spacing: 7) {
                Image(systemName: item.isDone ? "checkmark.circle.fill" : "circle.lefthalf.filled")
                Text(item.isDone ? "Completed" : "In Progress")
                Image(systemName: "chevron.down")
                    .font(.caption2.weight(.bold))
            }
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(statusColor)
            .padding(.horizontal, 12)
            .padding(.vertical, 7)
            .background(statusColor.opacity(0.10), in: Capsule())
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .accessibilityLabel("Status")
        .accessibilityValue(item.isDone ? "Completed" : "In Progress")
    }
}

#Preview {
    TodoListScreen()
        .modelContainer(previewContainer)
}
