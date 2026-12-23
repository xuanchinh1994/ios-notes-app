import SwiftUI
import SwiftData

struct ContentView: View {
    @State private var path: [NotesDestination] = []

    var body: some View {
        NavigationStack(path: $path) {
            FoldersView(path: $path)
                .navigationDestination(for: NotesDestination.self) { destination in
                    NotesListView(destination: destination)
                }
        }
    }
}

#Preview {
    ContentView()
        .modelContainer(for: [Note.self, Folder.self], inMemory: true)
}
