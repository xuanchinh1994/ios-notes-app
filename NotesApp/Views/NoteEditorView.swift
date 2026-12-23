import SwiftUI
import SwiftData

struct NoteEditorView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Query(sort: [SortDescriptor(\Folder.sortOrder), SortDescriptor(\Folder.createdAt)])
    private var folders: [Folder]

    @Bindable var note: Note

    @State private var checklist: [ChecklistItem] = []
    @State private var newChecklistText = ""
    @State private var isAddingChecklist = false
    @State private var showDeleteConfirm = false
    @FocusState private var focusedField: EditorField?

    private enum EditorField: Hashable {
        case title
        case body
        case newChecklist
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    Text(NotesGrouping.fullTimestamp(note.updatedAt))
                        .font(.caption)
                        .foregroundStyle(.secondary)

                    Spacer()

                    if note.isPinned {
                        Label("Đã ghim", systemImage: "pin.fill")
                            .font(.caption2.weight(.semibold))
                            .foregroundStyle(Color.notesAccent)
                    }
                }
                .padding(.top, 4)

                TextField("Tiêu đề", text: $note.title, axis: .vertical)
                    .font(.title.bold())
                    .focused($focusedField, equals: .title)
                    .disabled(note.isDeleted)
                    .onChange(of: note.title) { _, _ in note.touch() }

                TextField("Bắt đầu viết ghi chú...", text: $note.bodyText, axis: .vertical)
                    .font(.body)
                    .lineSpacing(4)
                    .focused($focusedField, equals: .body)
                    .disabled(note.isDeleted)
                    .frame(minHeight: 160, alignment: .topLeading)
                    .onChange(of: note.bodyText) { _, _ in note.touch() }

                if !checklist.isEmpty || isAddingChecklist {
                    Divider()
                        .padding(.vertical, 4)

                    VStack(alignment: .leading, spacing: 10) {
                        Text("Danh sách kiểm tra")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(.secondary)

                        ForEach($checklist) { $item in
                            HStack(spacing: 10) {
                                Button {
                                    guard !note.isDeleted else { return }
                                    withAnimation(.snappy) {
                                        item.isCompleted.toggle()
                                        syncChecklist()
                                    }
                                } label: {
                                    Image(systemName: item.isCompleted ? "checkmark.circle.fill" : "circle")
                                        .font(.title3)
                                        .foregroundStyle(item.isCompleted ? Color.notesAccent : .secondary)
                                }
                                .buttonStyle(.plain)

                                TextField("Mục cần làm", text: $item.text)
                                    .strikethrough(item.isCompleted)
                                    .foregroundStyle(item.isCompleted ? .secondary : .primary)
                                    .disabled(note.isDeleted)
                                    .onChange(of: item.text) { _, _ in syncChecklist() }

                                if !note.isDeleted {
                                    Button {
                                        withAnimation {
                                            checklist.removeAll { $0.id == item.id }
                                            syncChecklist()
                                        }
                                    } label: {
                                        Image(systemName: "xmark.circle.fill")
                                            .foregroundStyle(.tertiary)
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }

                        if !note.isDeleted {
                            HStack(spacing: 10) {
                                Image(systemName: "plus.circle")
                                    .font(.title3)
                                    .foregroundStyle(Color.notesAccent)

                                TextField("Thêm mục mới...", text: $newChecklistText)
                                    .focused($focusedField, equals: .newChecklist)
                                    .onSubmit(addChecklistItem)
                            }
                            .padding(.top, 2)
                        }
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 32)
        }
        .background(Color(.systemBackground))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItemGroup(placement: .topBarTrailing) {
                if !note.isDeleted {
                    ShareLink(item: note.shareText) {
                        Image(systemName: "square.and.arrow.up")
                    }
                }

                Menu {
                    if note.isDeleted {
                        Button {
                            note.restoreFromTrash()
                            try? modelContext.save()
                        } label: {
                            Label("Khôi phục ghi chú", systemImage: "arrow.uturn.backward")
                        }

                        Button(role: .destructive) {
                            showDeleteConfirm = true
                        } label: {
                            Label("Xóa vĩnh viễn", systemImage: "trash.slash")
                        }
                    } else {
                        Button {
                            note.isPinned.toggle()
                            note.touch()
                            try? modelContext.save()
                        } label: {
                            Label(
                                note.isPinned ? "Bỏ ghim" : "Ghim ghi chú",
                                systemImage: note.isPinned ? "pin.slash" : "pin"
                            )
                        }

                        Menu {
                            Button("Không có thư mục") {
                                note.folder = nil
                                note.touch()
                            }
                            ForEach(folders) { folder in
                                Button {
                                    note.folder = folder
                                    note.touch()
                                } label: {
                                    if note.folder?.id == folder.id {
                                        Label(folder.name, systemImage: "checkmark")
                                    } else {
                                        Text(folder.name)
                                    }
                                }
                            }
                        } label: {
                            Label("Chuyển đến thư mục", systemImage: "folder")
                        }

                        Divider()

                        Button(role: .destructive) {
                            showDeleteConfirm = true
                        } label: {
                            Label("Xóa ghi chú", systemImage: "trash")
                        }
                    }
                } label: {
                    Image(systemName: "ellipsis.circle")
                }

                if focusedField != nil {
                    Button("Xong") {
                        focusedField = nil
                        try? modelContext.save()
                    }
                    .fontWeight(.semibold)
                }
            }

            if !note.isDeleted {
                ToolbarItemGroup(placement: .bottomBar) {
                    Button {
                        withAnimation {
                            isAddingChecklist = true
                        }
                        focusedField = .newChecklist
                    } label: {
                        Image(systemName: "checklist")
                    }
                    .accessibilityLabel("Thêm danh sách kiểm tra")

                    Button {
                        insertBullet()
                    } label: {
                        Image(systemName: "list.bullet")
                    }
                    .accessibilityLabel("Chèn dấu đầu dòng")

                    Spacer()

                    Text("\(note.wordCount) từ")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .monospacedDigit()

                    Spacer()

                    Button {
                        note.isPinned.toggle()
                        note.touch()
                        try? modelContext.save()
                    } label: {
                        Image(systemName: note.isPinned ? "pin.fill" : "pin")
                    }
                    .accessibilityLabel("Ghim ghi chú")

                    Button(role: .destructive) {
                        showDeleteConfirm = true
                    } label: {
                        Image(systemName: "trash")
                    }
                    .accessibilityLabel("Xóa ghi chú")
                }
            }
        }
        .onAppear {
            checklist = note.checklistItems
            if note.title.isEmpty && note.bodyText.isEmpty && checklist.isEmpty && !note.isDeleted {
                focusedField = .title
            }
        }
        .onDisappear {
            cleanupIfEmpty()
            try? modelContext.save()
        }
        .confirmationDialog(
            note.isDeleted ? "Xóa vĩnh viễn ghi chú này?" : "Chuyển ghi chú vào Đã xóa gần đây?",
            isPresented: $showDeleteConfirm,
            titleVisibility: .visible
        ) {
            Button(note.isDeleted ? "Xóa vĩnh viễn" : "Xóa", role: .destructive) {
                if note.isDeleted {
                    modelContext.delete(note)
                } else {
                    note.moveToTrash()
                }
                try? modelContext.save()
                dismiss()
            }
            Button("Hủy", role: .cancel) {}
        }
    }

    private func addChecklistItem() {
        let trimmed = newChecklistText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        withAnimation(.snappy) {
            checklist.append(ChecklistItem(text: trimmed))
            newChecklistText = ""
            syncChecklist()
        }
        focusedField = .newChecklist
    }

    private func syncChecklist() {
        note.checklistItems = checklist
        try? modelContext.save()
    }

    private func insertBullet() {
        if note.bodyText.isEmpty || note.bodyText.hasSuffix("\n") {
            note.bodyText += "• "
        } else {
            note.bodyText += "\n• "
        }
        note.touch()
        focusedField = .body
    }

    private func cleanupIfEmpty() {
        guard !note.isDeleted else { return }
        let hasTitle = !note.title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        let hasBody = !note.bodyText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        let hasChecklist = !checklist.isEmpty
        if !hasTitle && !hasBody && !hasChecklist {
            modelContext.delete(note)
        }
    }
}
