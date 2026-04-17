//
//  ContentView.swift
//  todo
//
//  Root view — the only place @StateObject is used.
//
//  @StateObject  — SwiftUI CREATES and OWNS the TodoViewModel here.
//                  The object is kept alive for the lifetime of this view.
//                  Even if ContentView is re-rendered, the ViewModel is NOT
//                  re-initialized (unlike @ObservedObject).
//

import SwiftUI

struct ContentView: View {

    // @StateObject — create and own the ViewModel.
    // Use @StateObject only where the object is first created.
    @StateObject private var viewModel = TodoViewModel()

    var body: some View {
        // Pass the ViewModel down as @ObservedObject (inside TodoListView).
        TodoListView(viewModel: viewModel)
    }
}

#Preview {
    ContentView()
}
