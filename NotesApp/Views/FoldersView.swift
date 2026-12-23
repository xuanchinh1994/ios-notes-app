import SwiftUI
import SwiftData

struct FoldersView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: [SortDescriptor(\Folder.sortOrder), SortDescriptor(\Folder.createdAt)])
    private var folders: [Folder]

    @Query(filter: #Predicate<Note> { !$0.isDeleted })
    private var activeNotes: [Note]

    @Query(filter: #Predicate<Note> { $0.isDeleted })
    private var deletedNotes: [Note]

    @Binding var path: [NotesDestination]
    @State private var isShowingNewFolder = false
    @State private var quickNote: Note?
    @State private var folderToRename: Folder?
    @State private var renameText = ""

    var body: some View {
        List {
            Section {
                NavigationLink(value: NotesDestination.allNotes) {
                    FolderRowLabel(
                        title: "Tất cả ghi chú",
                        iconName: "note.text",
                        count: activeNotes.count
                    )
                }
            } header: {
                Text("iCloud")
                    .textCase(nil)
                    .font(.headline)
                    .foregroundStyle(.primary)
            }

            if !folders.isEmpty {
                Section("Thư mục của tôi") {
                    ForEach(folders) { folder in
                        NavigationLink(value: NotesDestination.folder(folder)) {
                            FolderRowLabel(
                                title: folder.name,
                                iconName: folder.iconName,
                                count: folder.activeNoteCount
                            )
                        }
                        .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                            Button(role: .destructive) {
                                deleteFolder(folder)
                            } label: {
                                Label("Xóa", systemImage: "trash")
                            }

                            Button {
                                renameText = folder.name
                                folderToRename = folder
                            } label: {
                                Label("Đổi tên", systemImage: "pencil")
                            }
                            .tint(.blue)
                        }
                    }
                }
            }

            if !deletedNotes.isEmpty {
                Section {
                    NavigationLink(value: NotesDestination.recentlyDeleted) {
                        FolderRowLabel(
                            title: "Đã xóa gần đây",
                            iconName: "trash",
                            count: deletedNotes.count
                        )
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
        .navigationTitle("Thư mục")
        .toolbar {
            ToolbarItem(placement: .bottomBar) {
                HStack {
                    Button {
                        isShowingNewFolder = true
                    } label: {
                        Image(systemName: "folder.badge.plus")
                            .font(.title3)
                    }
                    .accessibilityLabel("Thư mục mới")

                    Spacer()

                    Button {
                        createQuickNote()
                    } label: {
                        Image(systemName: "square.and.pencil")
                            .font(.title3)
                    }
                    .accessibilityLabel("Ghi chú mới")
                }
            }
        }
        .sheet(isPresented: $isShowingNewFolder) {
            NewFolderSheet(existingCount: folders.count)
        }
        .navigationDestination(item: $quickNote) { note in
            NoteEditorView(note: note)
        }
        .alert("Đổi tên thư mục", isPresented: Binding(
            get: { folderToRename != nil },
            set: { if !$0 { folderToRename = nil } }
        )) {
            TextField("Tên thư mục", text: $renameText)
            Button("Hủy", role: .cancel) { folderToRename = nil }
            Button("Lưu") {
                let trimmed = renameText.trimmingCharacters(in: .whitespacesAndNewlines)
                if let folder = folderToRename, !trimmed.isEmpty {
                    folder.name = trimmed
                    try? modelContext.save()
                }
                folderToRename = nil
            }
        }
    }

    private func createQuickNote() {
        let note = Note()
        modelContext.insert(note)
        try? modelContext.save()
        quickNote = note
    }

    private func deleteFolder(_ folder: Folder) {
        for note in folder.notes {
            note.folder = nil
        }
        modelContext.delete(folder)
        try? modelContext.save()
    }
}

private struct FolderRowLabel: View {
    let title: String
    let iconName: String
    let count: Int

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: iconName)
                .font(.body.weight(.medium))
                .foregroundStyle(Color.notesAccent)
                .frame(width: 24)

            Text(title)
                .foregroundStyle(.primary)

            Spacer()

            Text("\(count)")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .monospacedDigit()
        }
        .padding(.vertical, 2)
    }
}
