//
//  TodoFormSheet.swift
//  SwiftUITodoApp
//
//  Created by Chung Wei Leong on 21/02/2021.
//

import SwiftUI

struct TodoFormSheet: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @State private var title = ""
    @State private var note = ""

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 28) {
                    Text("New Todo")
                        .font(.todoHeading(.largeTitle))
                        .accessibilityAddTraits(.isHeader)
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Title")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(.secondary)
                            .accessibilityHidden(true)
                        TextField("What needs doing?", text: $title, axis: .vertical)
                            .font(.todoHeading(.title2))
                            .lineLimit(1...4)
                            .accessibilityLabel("Title")
                    }
                    Divider()
                    VStack(alignment: .leading, spacing: 12) {
                        Label("Note", systemImage: "text.alignleft")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(.secondary)
                            .accessibilityHidden(true)
                        TextField("Add a note (optional)", text: $note, axis: .vertical)
                            .lineLimit(3...10)
                            .accessibilityLabel("Note")
                    }
                }
                .frame(maxWidth: 560, alignment: .leading)
                .padding(24)
                .frame(maxWidth: .infinity)
            }
            .background(TodoPaper())
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button { dismiss() } label: {
                        Label("Cancel", systemImage: "xmark")
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button {
                        modelContext.insert(TodoItem(title: title, note: note))
                        dismiss()
                    } label: {
                        Label("Add Todo", systemImage: "checkmark")
                    }
                    .buttonStyle(.borderedProminent)
                    .disabled(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
    }
}
