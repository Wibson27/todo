//
//  TodoItem.swift
//  todo
//
//  Model layer of MVVM.
//  Conforms to Codable so JSONEncoder/JSONDecoder can serialize it
//  for local caching in UserDefaults.
//  Conforms to Identifiable so SwiftUI List can track rows.
//

import Foundation

struct TodoItem: Identifiable, Codable {
    var id: String
    var title: String
    var isCompleted: Bool
    var createdAt: Date

    init(
        id: String = UUID().uuidString,
        title: String,
        isCompleted: Bool = false,
        createdAt: Date = Date()
    ) {
        self.id = id
        self.title = title
        self.isCompleted = isCompleted
        self.createdAt = createdAt
    }
}
