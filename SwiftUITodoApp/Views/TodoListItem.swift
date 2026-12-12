//
//  TodoListItem.swift
//  SwiftUITodoApp
//
//  Created by Chung Wei Leong on 20/02/2021.
//

import SwiftUI

struct TodoListItem: View {
    @Bindable var item: TodoItem
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    var onDelete: (_ item: TodoItem) -> Void
    
    func toggleDoneStatus() {
        withAnimation(reduceMotion ? nil : .snappy(duration: 0.24)) {
            item.isDone.toggle()
        }
    }
    
    var body: some View {
        HStack {
            Button(action: toggleDoneStatus) {
                ZStack {
                    Circle().strokeBorder(Color.primary.opacity(0.36), lineWidth: 1.6)
                    if item.isDone {
                        Circle().fill(Color.completedTodo)
                        Image(systemName: "checkmark")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundStyle(Color.paper)
                    }
                }
                .frame(width: 23, height: 23)
                .frame(width: 44, height: 44)
                .contentShape(Rectangle())
            }
            .buttonStyle(TodoPressStyle())
            .accessibilityLabel(item.isDone ? "Mark as Incomplete" : "Mark as Complete")
            NavigationLink(value: item.id) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(item.title)
                        .font(.body.weight(item.isDone ? .regular : .semibold))
                        .strikethrough(item.isDone)
                        .lineLimit(2)
                        .foregroundStyle(item.isDone ? Color.taskSecondary : Color.primary)
                    if !item.note.isEmpty && !item.isDone {
                        Text(item.note)
                            .font(.subheadline)
                            .foregroundStyle(Color.taskSecondary)
                            .lineLimit(1)
                    }
                }
            }
        }
        .padding(.vertical, item.isDone ? 6 : 12)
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
    @State var item = TodoItem(title: "Todo Item 1", note: "")
    
    var body: some View {
        TodoListItem(item: item, onDelete: { _ in })
            .padding()
    }
}

#Preview(traits: .sizeThatFitsLayout) {
    TodoListItem_PreviewsController()
}
#endif

