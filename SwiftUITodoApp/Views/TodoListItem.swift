//
//  TodoListItem.swift
//  SwiftUITodoApp
//
//  Created by Chung Wei Leong on 20/02/2021.
//

import SwiftUI

struct TodoListItem: View {
    @Bindable var item: TodoItem
    var onDelete: (_ item: TodoItem) -> Void
    
    func toggleDoneStatus() {
        withAnimation(.spring) {
            item.isDone.toggle()
        }
    }
    
    var body: some View {
        HStack {
            Button(action: toggleDoneStatus) {
                Image(systemName: item.isDone ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 24))
                    .foregroundStyle(item.isDone ? Color.completedTodo : .accentColor)
                    .frame(width: 44, height: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.borderless)
            .accessibilityLabel(item.isDone ? "Mark as Incomplete" : "Mark as Complete")
            NavigationLink(value: item.id) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(item.title)
                        .font(.todoHeading(.headline))
                        .strikethrough(item.isDone)
                        .lineLimit(2)
                    Text(item.createdAt, format: .dateTime.month(.abbreviated).day().year())
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .padding(.vertical, 8)
        .swipeActions(edge: .trailing, allowsFullSwipe: false) {
            Button(action: toggleDoneStatus) {
                Label(
                    item.isDone ? "Mark as Incomplete" : "Mark as Complete",
                    systemImage: item.isDone ? "minus.circle" : "checkmark.circle")
            }
            .tint(item.isDone ? .accentColor : .completedTodo)
            Button(role: .destructive, action: { onDelete(item) }) {
                Label("Delete", systemImage: "trash")
            }
        }
    }
}

#if DEBUG
struct TodoListItem_PreviewsController: View {
    @State var item = TodoItem(title: "Todo Iten 1", note: "")
    
    var body: some View {
        TodoListItem(item: item, onDelete: { _ in })
            .padding()
    }
}

#Preview {
    TodoListItem_PreviewsController()
        .previewLayout(.sizeThatFits)
}
#endif

