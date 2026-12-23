import SwiftUI
import SwiftData

struct NewFolderSheet: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    let existingCount: Int

    @State private var folderName = ""
    @State private var selectedIcon = "folder"

    private let iconOptions = [
        "folder", "briefcase", "person", "lightbulb",
        "book", "heart", "star", "cart",
        "graduationcap", "airplane", "house", "bookmark"
    ]

    var body: some View {
        NavigationStack {
            Form {
                Section("Tên thư mục") {
                    TextField("Ví dụ: Học tập, Du lịch...", text: $folderName)
                }

                Section("Biểu tượng") {
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 48))], spacing: 12) {
                        ForEach(iconOptions, id: \.self) { icon in
                            Button {
                                selectedIcon = icon
                            } label: {
                                Image(systemName: icon)
                                    .font(.title3)
                                    .frame(width: 44, height: 44)
                                    .background(selectedIcon == icon ? Color.notesAccentSoft : Color(.tertiarySystemFill))
                                    .foregroundStyle(selectedIcon == icon ? Color.notesAccent : .primary)
                                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.vertical, 6)
                }
            }
            .navigationTitle("Thư mục mới")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Hủy") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Tạo") {
                        createFolder()
                    }
                    .fontWeight(.semibold)
                    .disabled(folderName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
        .presentationDetents([.medium])
    }

    private func createFolder() {
        let trimmed = folderName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        let folder = Folder(name: trimmed, iconName: selectedIcon, sortOrder: existingCount)
        modelContext.insert(folder)
        try? modelContext.save()
        dismiss()
    }
}
