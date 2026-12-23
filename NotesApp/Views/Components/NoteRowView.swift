import SwiftUI

struct NoteRowView: View {
    let note: Note
    let showFolderName: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 6) {
                if note.isPinned {
                    Image(systemName: "pin.fill")
                        .font(.caption2)
                        .foregroundStyle(Color.notesAccent)
                }

                Text(note.displayTitle)
                    .font(.headline)
                    .lineLimit(1)
            }

            HStack(spacing: 8) {
                Text(NotesGrouping.shortTimestamp(note.updatedAt))
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .fixedSize()

                Text(note.previewText)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }

            if showFolderName, let folder = note.folder {
                HStack(spacing: 4) {
                    Image(systemName: folder.iconName)
                        .font(.caption2)
                    Text(folder.name)
                        .font(.caption)
                }
                .foregroundStyle(.tertiary)
                .padding(.top, 1)
            }
        }
        .padding(.vertical, 3)
    }
}

struct NoteGridCardView: View {
    let note: Note

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(note.displayTitle)
                    .font(.subheadline.weight(.semibold))
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)

                Spacer(minLength: 4)

                if note.isPinned {
                    Image(systemName: "pin.fill")
                        .font(.caption2)
                        .foregroundStyle(Color.notesAccent)
                }
            }

            Text(note.previewText)
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(5)
                .multilineTextAlignment(.leading)

            Spacer(minLength: 0)

            HStack {
                Text(NotesGrouping.shortTimestamp(note.updatedAt))
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
                Spacer()
                if !note.checklistItems.isEmpty {
                    let done = note.checklistItems.filter(\.isCompleted).count
                    Label("\(done)/\(note.checklistItems.count)", systemImage: "checklist")
                        .font(.caption2)
                        .foregroundStyle(Color.notesAccent)
                }
            }
        }
        .padding(12)
        .frame(maxWidth: .infinity, minHeight: 150, alignment: .topLeading)
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }
}
