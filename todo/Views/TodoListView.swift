//
//  TodoListView.swift
//  todo
//
//  Key property wrappers demonstrated here:
//    • @ObservedObject — observes the ViewModel that was CREATED by the parent (ContentView).
//                        Does NOT own it; if this view is re-created, the ViewModel survives.
//    • @State          — `showingAddTodo` and `newTodoTitle` are local to this view.
//    • $showingAddTodo / $newTodoTitle — $ prefix produces a @Binding passed to AddTodoView.
//

import SwiftUI

struct TodoListView: View {

    // @ObservedObject — we observe but do NOT own this ViewModel.
    // The parent (ContentView) owns it via @StateObject.
    @ObservedObject var viewModel: TodoViewModel

    // @State — local view state; no other view needs to know about this.
    @State private var showingAddTodo = false
    @State private var newTodoTitle = ""

    var body: some View {
        NavigationStack {
            Group {
                if viewModel.isLoading && viewModel.todos.isEmpty {
                    loadingView
                } else if viewModel.todos.isEmpty {
                    emptyStateView
                } else {
                    listView
                }
            }
            .navigationTitle("My Todos")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        showingAddTodo = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }

                if !viewModel.todos.isEmpty {
                    ToolbarItem(placement: .automatic) {
                        EditButton()
                    }
                }
            }
            // $showingAddTodo and $newTodoTitle produce @Binding values
            // passed into AddTodoView — that's how @Binding flows downward.
            .sheet(isPresented: $showingAddTodo) {
                AddTodoView(
                    isPresented: $showingAddTodo,
                    title: $newTodoTitle
                ) { title in
                    viewModel.addTodo(title: title)
                }
            }
            .alert(
                "Error",
                isPresented: Binding(
                    get: { viewModel.errorMessage != nil },
                    set: { if !$0 { viewModel.errorMessage = nil } }
                )
            ) {
                Button("OK") { viewModel.errorMessage = nil }
            } message: {
                Text(viewModel.errorMessage ?? "")
            }
        }
    }

    // MARK: - Subviews

    private var listView: some View {
        List {
            ForEach(viewModel.todos) { todo in
                TodoRowView(todo: todo) {
                    viewModel.toggleComplete(todo)
                }
            }
            .onDelete(perform: viewModel.deleteTodo)
        }
        .listStyle(.insetGrouped)
    }

    private var loadingView: some View {
        VStack(spacing: 12) {
            ProgressView()
            Text("Syncing with cloud…")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
    }

    private var emptyStateView: some View {
        VStack(spacing: 16) {
            Image(systemName: "checkmark.circle")
                .font(.system(size: 60))
                .foregroundStyle(.secondary)
            Text("No todos yet")
                .font(.title2.weight(.semibold))
            Text("Tap + to add your first todo")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
    }
}
