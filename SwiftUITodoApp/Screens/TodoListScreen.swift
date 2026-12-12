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

    private var pendingItems: [TodoItem] {
        items.filter { !$0.isDone }
    }

    private var completedItems: [TodoItem] {
        items.filter { $0.isDone }
    }

    private func deleteItem(_ item: TodoItem) {
        if selectedID == item.id {
            selectedID = nil
        }
        modelContext.delete(item)
    }

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var showCompleted = true
    @State private var sortOrder = TaskOrder.newest

    private enum TaskOrder {
        case newest, oldest, title
    }

    var body: some View {
        NavigationSplitView {
            List(selection: $selectedID) {
                if !items.isEmpty {
                    Section {
                        TaskProgress(completed: completedItems.count, total: items.count)
                            .listRowInsets(EdgeInsets(top: 6, leading: 6, bottom: 13, trailing: 6))
                            .listRowBackground(Color.clear)
                            .listRowSeparator(.hidden)
                            .selectionDisabled()
                    }
                    .listSectionSpacing(8)

                    if !pendingItems.isEmpty {
                        Section { taskRows(pendingItems) }
                    }
                    if !completedItems.isEmpty {
                        Section {
                            if showCompleted { taskRows(completedItems) }
                        } header: {
                            Button {
                                withAnimation(reduceMotion ? nil : .snappy(duration: 0.22)) {
                                    showCompleted.toggle()
                                }
                            } label: {
                                HStack {
                                    Text("Completed · \(completedItems.count)")
                                    Spacer()
                                    Image(systemName: showCompleted ? "chevron.up" : "chevron.down")
                                        .font(.footnote.weight(.semibold))
                                }
                                .frame(minHeight: 44)
                                .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                            .textCase(nil)
                            .font(.headline)
                            .accessibilityValue(showCompleted ? "Expanded" : "Collapsed")
                        }
                    }
                }
            }
            .listStyle(.insetGrouped)
            .scrollContentBackground(.hidden)
            .background(VelvetBackground())
            .overlay {
                if items.isEmpty {
                    placeholder("No tasks yet", subtitle: "Add your first task to get started.")
                }
            }
            .navigationTitle("My tasks")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Menu {
                        Picker("Sort by", selection: $sortOrder) {
                            Text("Newest first").tag(TaskOrder.newest)
                            Text("Oldest first").tag(TaskOrder.oldest)
                            Text("Title").tag(TaskOrder.title)
                        }
                    } label: {
                        Label("Sort tasks", systemImage: "arrow.up.arrow.down")
                    }
                }
                ToolbarItem(placement: .bottomBar) {
                    Button { isTodoSheetPresented = true } label: {
                        HStack(spacing: 7) {
                            Image(systemName: "plus")
                            Text("New task")
                        }
                        .font(.headline)
                        .padding(.horizontal, 12)
                    }
                    .tint(.accentColor)
                }
            }
        } detail: {
            if let item = items.first(where: { $0.id == selectedID }) {
                TodoDetailView(item: item)
            } else {
                placeholder("Select a task", subtitle: "Choose a task to see its details.")
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(VelvetBackground())
            }
        }
        .navigationSplitViewStyle(.balanced)
        .sheet(isPresented: $isTodoSheetPresented) {
            TodoFormSheet()
                .presentationDetents([.medium, .large])
                .presentationDragIndicator(.visible)
        }
    }

    private func taskRows(_ tasks: [TodoItem]) -> some View {
        let sorted: [TodoItem] = switch sortOrder {
        case .newest: tasks
        case .oldest: Array(tasks.reversed())
        case .title: tasks.sorted { $0.title.localizedStandardCompare($1.title) == .orderedAscending }
        }
        return ForEach(sorted, id: \.id) { item in
            TodoListItem(item: item, onDelete: deleteItem)
                .listRowInsets(EdgeInsets(top: 0, leading: 6, bottom: 0, trailing: 16))
        }
    }

    private func placeholder(_ title: String, subtitle: String) -> some View {
        VStack(spacing: 10) {
            Image(systemName: "checklist")
                .font(.largeTitle)
                .foregroundStyle(Color.accentColor)
                .frame(width: 76, height: 76)
                .background(Color.accentColor.opacity(0.09), in: Circle())
                .padding(.bottom, 10)
            Text(title).font(.todoHeading(.title))
            Text(subtitle).foregroundStyle(Color.taskSecondary)
        }
        .multilineTextAlignment(.center)
        .frame(maxWidth: .infinity)
        .padding(.vertical, 70)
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
                        .foregroundStyle(Color.taskSecondary)
                }
                if !item.note.isEmpty {
                    VStack(alignment: .leading, spacing: 14) {
                        Label("Note", systemImage: "text.alignleft")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(Color.taskSecondary)
                            .accessibilityAddTraits(.isHeader)
                        Text(item.note)
                            .font(.body)
                            .lineSpacing(4)
                            .textSelection(.enabled)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(20)
                    .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 20))
                }
            }
            .frame(maxWidth: 560, alignment: .leading)
            .padding(.horizontal, 24)
            .padding(.vertical, 28)
            .frame(maxWidth: .infinity)
        }
        .background(VelvetBackground())
        .navigationBarTitleDisplayMode(.inline)
    }

    private var statusMenu: some View {
        Menu {
            Picker("Status", selection: $item.isDone) {
                Text("To do").tag(false)
                Text("Completed").tag(true)
            }
        } label: {
            HStack(spacing: 7) {
                Image(systemName: item.isDone ? "checkmark.circle.fill" : "circle.lefthalf.filled")
                Text(item.isDone ? "Completed" : "To do")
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
        .accessibilityValue(item.isDone ? "Completed" : "To do")
    }
}

#Preview {
    TodoListScreen()
        .modelContainer(previewContainer)
}
