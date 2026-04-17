//
//  TodoRowView.swift
//  todo
//
//  A single row in the todo list.
//  Receives the todo as a value type — toggling goes through the ViewModel
//  via the `onToggle` closure so Firestore stays in sync.
//

import SwiftUI

struct TodoRowView: View {

    let todo: TodoItem
    let onToggle: () -> Void

    var body: some View {
        HStack(spacing: 14) {

            Button(action: onToggle) {
                Image(systemName: todo.isCompleted ? "checkmark.circle.fill" : "circle")
                    .font(.title2)
                    .foregroundStyle(todo.isCompleted ? Color.accentColor : .secondary)
                    .animation(.easeInOut(duration: 0.2), value: todo.isCompleted)
            }
            .buttonStyle(.plain)

            VStack(alignment: .leading, spacing: 2) {
                Text(todo.title)
                    .font(.body)
                    .strikethrough(todo.isCompleted, color: .secondary)
                    .foregroundStyle(todo.isCompleted ? .secondary : .primary)

                Text(todo.createdAt.formatted(date: .abbreviated, time: .shortened))
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
            }

            Spacer()
        }
        .padding(.vertical, 4)
        .contentShape(Rectangle())
    }
}
