import Foundation
import SwiftData

@Model
final class Folder {
    var id: UUID
    var name: String
    var iconName: String
    var sortOrder: Int
    var createdAt: Date

    @Relationship(deleteRule: .nullify, inverse: \Note.folder)
    var notes: [Note] = []

    init(
        id: UUID = UUID(),
        name: String,
        iconName: String = "folder",
        sortOrder: Int = 0,
        createdAt: Date = .now
    ) {
        self.id = id
        self.name = name
        self.iconName = iconName
        self.sortOrder = sortOrder
        self.createdAt = createdAt
    }

    var activeNoteCount: Int {
        notes.filter { !$0.isDeleted }.count
    }
}

enum NotesDestination: Hashable {
    case allNotes
    case folder(Folder)
    case recentlyDeleted

    var title: String {
        switch self {
        case .allNotes:
            return "Tất cả ghi chú"
        case .folder(let folder):
            return folder.name
        case .recentlyDeleted:
            return "Đã xóa gần đây"
        }
    }
}
