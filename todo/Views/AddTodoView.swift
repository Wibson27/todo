//
//  AddTodoView.swift
//  todo
//
//  Key property wrappers demonstrated here:
//    • @Binding  — receives state owned by the PARENT view (TodoListView).
//                  Mutating `isPresented` or `title` here also mutates the
//                  parent's @State vars — two-way binding with no extra code.
//    • @State    — `isSaveDisabled` is local to this view only.
//

import SwiftUI

struct AddTodoView: View {

    // @Binding — these vars live in the parent; we just hold a reference.
    @Binding var isPresented: Bool
    @Binding var title: String

    let onSave: (String) -> Void

    // @State — purely local UI flag, no one outside this view cares about it.
    @State private var isSaveDisabled = true

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("What needs to be done?", text: $title)
                        .autocorrectionDisabled()
                        .onChange(of: title) { _, newValue in
                            isSaveDisabled = newValue.trimmingCharacters(in: .whitespaces).isEmpty
                        }
                } header: {
                    Text("New Todo")
                } footer: {
                    Text("Press Add to save your todo to the cloud.")
                }
            }
            .navigationTitle("Add Todo")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        title = ""           // mutates parent's @State via @Binding
                        isPresented = false  // mutates parent's @State via @Binding
                    }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button("Add") {
                        let trimmed = title.trimmingCharacters(in: .whitespaces)
                        guard !trimmed.isEmpty else { return }
                        onSave(trimmed)
                        title = ""
                        isPresented = false
                    }
                    .disabled(isSaveDisabled)
                }
            }
        }
    }
}
