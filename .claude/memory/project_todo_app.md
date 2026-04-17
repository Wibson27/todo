---
name: todo app project
description: SwiftUI todo app built with MVVM, Codable, JSONEncoder/Decoder, Firebase 11.7.0+
type: project
---

Built a complete todo app using MVVM for the user's class assignment.

**Why:** Teacher requires @State, @StateObject, @ObservedObject, ObservableObject, @Binding, JSONEncoder/Decoder, Codable, and Firebase.

**How to apply:** Firebase is installed via SPM using `https://github.com/firebase/firebase-ios-sdk` with `.upToNextMajor(from: "11.7.0")`.

File structure:
- `Models/TodoItem.swift` — Codable struct
- `ViewModels/TodoViewModel.swift` — ObservableObject, @Published, JSONEncoder/Decoder
- `Views/ContentView.swift` — @StateObject root
- `Views/TodoListView.swift` — @ObservedObject + @State
- `Views/AddTodoView.swift` — @Binding
- `Views/TodoRowView.swift` — plain row view
- `Services/FirestoreService.swift` — Firestore async CRUD

Firebase NOT yet added to project. User must add via SPM in Xcode and add GoogleService-Info.plist.
Target: iOS 18.2, iPhone-focused. Xcode 16.2 on macOS Sonoma (QEMU VM).
