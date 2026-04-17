//
//  TodoViewModel.swift
//  todo
//
//  ViewModel layer of MVVM.
//
//  Key property wrappers demonstrated here:
//    • ObservableObject  — class protocol that enables SwiftUI binding
//    • @Published        — notifies views of any change to these properties
//
//  Callers use:
//    • @StateObject      — to *create and own* this ViewModel (ContentView)
//    • @ObservedObject   — to *observe* a ViewModel passed from a parent (TodoListView)
//
//  Local persistence uses JSONEncoder/JSONDecoder with the Codable-conforming
//  TodoItem model to cache todos in UserDefaults between launches.
//

import Foundation

@MainActor
final class TodoViewModel: ObservableObject {

    // MARK: - Published state

    @Published var todos: [TodoItem] = []
    @Published var isLoading = false
    @Published var errorMessage: String?

    // MARK: - Private

    private let firestoreService: FirestoreService

    // JSONEncoder/Decoder reused across calls (date strategy set once)
    private let encoder: JSONEncoder
    private let decoder: JSONDecoder

    private let localCacheKey = "todos_json_cache"

    // MARK: - Init

    init(firestoreService: FirestoreService = FirestoreService()) {
        self.firestoreService = firestoreService

        let enc = JSONEncoder()
        enc.dateEncodingStrategy = .iso8601
        enc.outputFormatting = .prettyPrinted
        self.encoder = enc

        let dec = JSONDecoder()
        dec.dateDecodingStrategy = .iso8601
        self.decoder = dec

        loadFromLocalCache()

        Task {
            await fetchFromFirestore()
        }
    }

    // MARK: - CRUD

    func addTodo(title: String) {
        let trimmed = title.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty else { return }

        let newTodo = TodoItem(title: trimmed)
        todos.insert(newTodo, at: 0)
        persistToLocalCache()

        Task {
            do {
                try await firestoreService.addTodo(newTodo)
            } catch {
                errorMessage = "Failed to save: \(error.localizedDescription)"
            }
        }
    }

    func deleteTodo(at offsets: IndexSet) {
        let ids = offsets.map { todos[$0].id }
        todos.remove(atOffsets: offsets)
        persistToLocalCache()

        Task {
            for id in ids {
                do {
                    try await firestoreService.deleteTodo(id: id)
                } catch {
                    errorMessage = "Failed to delete: \(error.localizedDescription)"
                }
            }
        }
    }

    func toggleComplete(_ todo: TodoItem) {
        guard let index = todos.firstIndex(where: { $0.id == todo.id }) else { return }
        todos[index].isCompleted.toggle()
        persistToLocalCache()

        let updated = todos[index]
        Task {
            do {
                try await firestoreService.updateTodo(updated)
            } catch {
                errorMessage = "Failed to update: \(error.localizedDescription)"
            }
        }
    }

    // MARK: - Firestore sync

    private func fetchFromFirestore() async {
        isLoading = true
        defer { isLoading = false }

        do {
            let fetched = try await firestoreService.fetchTodos()
            todos = fetched.sorted { $0.createdAt > $1.createdAt }
            persistToLocalCache()
        } catch {
            errorMessage = "Failed to fetch: \(error.localizedDescription)"
        }
    }

    // MARK: - Local JSON persistence (Codable + JSONEncoder/Decoder)

    private func persistToLocalCache() {
        do {
            let data = try encoder.encode(todos)   // TodoItem → JSON via Codable
            UserDefaults.standard.set(data, forKey: localCacheKey)
        } catch {
            print("[TodoViewModel] Encode error: \(error)")
        }
    }

    private func loadFromLocalCache() {
        guard let data = UserDefaults.standard.data(forKey: localCacheKey) else { return }
        do {
            todos = try decoder.decode([TodoItem].self, from: data)  // JSON → TodoItem via Codable
        } catch {
            print("[TodoViewModel] Decode error: \(error)")
        }
    }
}
