//
//  FirestoreService.swift
//  todo
//
//  Service layer — owns all Firestore read/write operations.
//  Using manual dictionary mapping with Timestamp so the service
//  doesn't depend on FirebaseFirestoreSwift Codable extensions,
//  keeping compatibility with Firebase 11.7.0+ on Xcode 16.2.
//

import Foundation
import FirebaseFirestore

final class FirestoreService {

    private let db = Firestore.firestore()
    private let collectionName = "todos"

    // MARK: - Fetch

    func fetchTodos() async throws -> [TodoItem] {
        let snapshot = try await db.collection(collectionName).getDocuments()

        return snapshot.documents.compactMap { doc in
            let data = doc.data()

            guard
                let id = data["id"] as? String,
                let title = data["title"] as? String,
                let isCompleted = data["isCompleted"] as? Bool,
                let timestamp = data["createdAt"] as? Timestamp
            else {
                return nil
            }

            return TodoItem(
                id: id,
                title: title,
                isCompleted: isCompleted,
                createdAt: timestamp.dateValue()
            )
        }
    }

    // MARK: - Create

    func addTodo(_ todo: TodoItem) async throws {
        let data: [String: Any] = [
            "id": todo.id,
            "title": todo.title,
            "isCompleted": todo.isCompleted,
            "createdAt": Timestamp(date: todo.createdAt)
        ]
        try await db.collection(collectionName).document(todo.id).setData(data)
    }

    // MARK: - Update

    func updateTodo(_ todo: TodoItem) async throws {
        let data: [String: Any] = [
            "id": todo.id,
            "title": todo.title,
            "isCompleted": todo.isCompleted,
            "createdAt": Timestamp(date: todo.createdAt)
        ]
        try await db.collection(collectionName).document(todo.id).setData(data, merge: true)
    }

    // MARK: - Delete

    func deleteTodo(id: String) async throws {
        try await db.collection(collectionName).document(id).delete()
    }
}
