//
//  TodoFormSheet.swift
//  SwiftUITodoApp
//
//  Created by Chung Wei Leong on 21/02/2021.
//

import SwiftData
import SwiftUI

struct TodoFormSheet: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @State private var title = ""
    @State private var note = ""
    @FocusState private var titleFocused: Bool

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Title")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(Color.accentColor)
                            .accessibilityHidden(true)
                        TextField("What needs doing?", text: $title, axis: .vertical)
                            .font(.todoHeading(.title2))
                            .lineLimit(1...4)
                            .accessibilityLabel("Title")
                            .focused($titleFocused)
                    }
                    Divider()
                    VStack(alignment: .leading, spacing: 12) {
                        Label("Note", systemImage: "text.alignleft")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(Color.accentColor)
                            .accessibilityHidden(true)
                        TextField("Add a note (optional)", text: $note, axis: .vertical)
                            .lineLimit(2...10)
                            .accessibilityLabel("Note")
                    }
                }
                .frame(maxWidth: 560, alignment: .leading)
                .padding(.horizontal, 24)
                .padding(.vertical, 12)
                .frame(maxWidth: .infinity)
            }
            .onAppear { titleFocused = true }
            .navigationTitle("New task")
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
                        Label("Add task", systemImage: "checkmark")
                    }
                    .buttonStyle(.borderedProminent)
                    .disabled(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
    }
}
