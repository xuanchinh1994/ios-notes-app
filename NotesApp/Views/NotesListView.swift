import SwiftUI
import SwiftData

struct NotesListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: [SortDescriptor(\Note.updatedAt, order: .reverse)])
    private var allNotes: [Note]
    @Query(sort: [SortDescriptor(\Folder.sortOrder), SortDescriptor(\Folder.createdAt)])
    private var folders: [Folder]

    let destination: NotesDestination

    @State private var searchText = ""
    @State private var isGridView = false
    @State private var newlyCreatedNote: Note?
    @State private var noteToMove: Note?

    private var isTrash: Bool {
        if case .recentlyDeleted = destination { return true }
        return false
    }

    private var targetFolder: Folder? {
        if case .folder(let folder) = destination { return folder }
        return nil
    }

    private var filteredNotes: [Note] {
        let baseNotes = allNotes.filter { note in
            switch destination {
            case .allNotes:
                return !note.isDeleted
            case .folder(let folder):
                return !note.isDeleted && note.folder?.id == folder.id
            case .recentlyDeleted:
                return note.isDeleted
            }
        }

        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !query.isEmpty else { return baseNotes }
        return baseNotes.filter { $0.searchableText.contains(query) }
    }

    private var groupedNotes: [(NoteDateGroup, [Note])] {
        NotesGrouping.group(notes: filteredNotes, isTrash: isTrash)
    }

    var body: some View {
        Group {
            if filteredNotes.isEmpty {
                emptyStateView
            } else if isGridView {
                gridContent
            } else {
                listContent
            }
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle(destination.title)
        .searchable(text: $searchText, prompt: "Tìm kiếm ghi chú")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Menu {
                    Button {
                        withAnimation(.snappy) {
                            isGridView.toggle()
                        }
                    } label: {
                        Label(
                            isGridView ? "Xem dạng danh sách" : "Xem dạng lưới",
                            systemImage: isGridView ? "list.bullet" : "square.grid.2x2"
                        )
                    }

                    if isTrash && !filteredNotes.isEmpty {
                        Divider()
                        Button(role: .destructive) {
                            emptyTrash()
                        } label: {
                            Label("Xóa tất cả ghi chú đã xóa", systemImage: "trash.slash")
                        }
                    }
                } label: {
                    Image(systemName: "ellipsis.circle")
                }
            }

            ToolbarItem(placement: .bottomBar) {
                HStack {
                    Spacer()
                    Text("\(filteredNotes.count) ghi chú")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .monospacedDigit()
                    Spacer()
                    if !isTrash {
                        Button {
                            createNewNote()
                        } label: {
                            Image(systemName: "square.and.pencil")
                                .font(.title3)
                        }
                        .accessibilityLabel("Tạo ghi chú mới")
                    }
                }
            }
        }
        .navigationDestination(item: $newlyCreatedNote) { note in
            NoteEditorView(note: note)
        }
        .confirmationDialog(
            "Chuyển đến thư mục",
            isPresented: Binding(
                get: { noteToMove != nil },
                set: { if !$0 { noteToMove = nil } }
            ),
            titleVisibility: .visible
        ) {
            Button("Không có thư mục") {
                if let note = noteToMove {
                    note.folder = nil
                    note.touch()
                    try? modelContext.save()
                }
                noteToMove = nil
            }
            ForEach(folders) { folder in
                Button(folder.name) {
                    if let note = noteToMove {
                        note.folder = folder
                        note.touch()
                        try? modelContext.save()
                    }
                    noteToMove = nil
                }
            }
            Button("Hủy", role: .cancel) { noteToMove = nil }
        }
    }

    private var listContent: some View {
        List {
            ForEach(groupedNotes, id: \.0.id) { group, notes in
                Section {
                    ForEach(notes) { note in
                        NavigationLink {
                            NoteEditorView(note: note)
                        } label: {
                            NoteRowView(note: note, showFolderName: targetFolder == nil)
                        }
                        .swipeActions(edge: .leading, allowsFullSwipe: true) {
                            if isTrash {
                                Button {
                                    note.restoreFromTrash()
                                    try? modelContext.save()
                                } label: {
                                    Label("Khôi phục", systemImage: "arrow.uturn.backward")
                                }
                                .tint(.green)
                            } else {
                                Button {
                                    withAnimation {
                                        note.isPinned.toggle()
                                        note.touch()
                                        try? modelContext.save()
                                    }
                                } label: {
                                    Label(
                                        note.isPinned ? "Bỏ ghim" : "Ghim",
                                        systemImage: note.isPinned ? "pin.slash.fill" : "pin.fill"
                                    )
                                }
                                .tint(Color.notesAccent)
                            }
                        }
                        .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                            if isTrash {
                                Button(role: .destructive) {
                                    modelContext.delete(note)
                                    try? modelContext.save()
                                } label: {
                                    Label("Xóa vĩnh viễn", systemImage: "trash.slash")
                                }
                            } else {
                                Button(role: .destructive) {
                                    withAnimation {
                                        note.moveToTrash()
                                        try? modelContext.save()
                                    }
                                } label: {
                                    Label("Xóa", systemImage: "trash")
                                }

                                Button {
                                    noteToMove = note
                                } label: {
                                    Label("Chuyển", systemImage: "folder")
                                }
                                .tint(.indigo)
                            }
                        }
                    }
                } header: {
                    if !isTrash {
                        Text(group.rawValue)
                            .font(.headline)
                            .foregroundStyle(.primary)
                            .textCase(nil)
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
    }

    private var gridContent: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 20) {
                ForEach(groupedNotes, id: \.0.id) { group, notes in
                    VStack(alignment: .leading, spacing: 10) {
                        if !isTrash {
                            Text(group.rawValue)
                                .font(.headline)
                                .padding(.horizontal)
                        }

                        LazyVGrid(columns: [GridItem(.adaptive(minimum: 155), spacing: 12)], spacing: 12) {
                            ForEach(notes) { note in
                                NavigationLink {
                                    NoteEditorView(note: note)
                                } label: {
                                    NoteGridCardView(note: note)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.horizontal)
                    }
                }
            }
            .padding(.vertical)
        }
    }

    private var emptyStateView: some View {
        ContentUnavailableView {
            Label(
                searchText.isEmpty ? (isTrash ? "Thùng rác trống" : "Chưa có ghi chú") : "Không tìm thấy kết quả",
                systemImage: searchText.isEmpty ? (isTrash ? "trash" : "note.text") : "magnifyingglass"
            )
        } description: {
            if !searchText.isEmpty {
                Text("Thử từ khóa khác để tìm ghi chú của bạn.")
            } else if isTrash {
                Text("Các ghi chú đã xóa sẽ hiển thị tại đây.")
            } else {
                Text("Nhấn nút soạn thảo ở góc dưới bên phải để tạo ghi chú đầu tiên.")
            }
        }
    }

    private func createNewNote() {
        let note = Note(folder: targetFolder)
        modelContext.insert(note)
        try? modelContext.save()
        newlyCreatedNote = note
    }

    private func emptyTrash() {
        for note in filteredNotes {
            modelContext.delete(note)
        }
        try? modelContext.save()
    }
}
