import SwiftUI
import SwiftData

@main
struct NotesApp: App {
    let modelContainer: ModelContainer

    init() {
        do {
            let schema = Schema([Note.self, Folder.self])
            let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)
            modelContainer = try ModelContainer(for: schema, configurations: [configuration])
            SampleDataSeeder.seedIfNeeded(context: modelContainer.mainContext)
        } catch {
            fatalError("Không thể khởi tạo SwiftData ModelContainer: \(error)")
        }
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .tint(Color.notesAccent)
        }
        .modelContainer(modelContainer)
    }
}
