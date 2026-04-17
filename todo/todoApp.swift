//
//  todoApp.swift
//  todo
//
//  App entry point.
//  FirebaseApp.configure() must be called before any Firebase service
//  is accessed. Placing it in the App's init() guarantees it runs first.
//
//  IMPORTANT — before building, you must:
//    1. Create a Firebase project at https://console.firebase.google.com
//    2. Register your iOS app with bundle ID: com.rifqi.todo
//    3. Download GoogleService-Info.plist
//    4. Drag GoogleService-Info.plist into the todo/ folder in Xcode
//       (make sure "Add to target: todo" is checked)
//    5. In Firestore → Rules, set:
//         allow read, write: if true;   ← for development only
//

import SwiftUI
import FirebaseCore

@main
struct todoApp: App {

    init() {
        FirebaseApp.configure()
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}
