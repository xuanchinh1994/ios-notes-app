import Foundation
import SwiftData

struct ChecklistItem: Identifiable, Codable, Hashable {
    var id: UUID = UUID()
    var text: String
    var isCompleted: Bool = false
}

@Model
final class Note {
    var id: UUID
    var title: String
    var bodyText: String
    var checklistData: Data?
    var createdAt: Date
    var updatedAt: Date
    var isPinned: Bool
    var isDeleted: Bool
    var deletedAt: Date?
    var folder: Folder?

    init(
        id: UUID = UUID(),
        title: String = "",
        bodyText: String = "",
        checklistItems: [ChecklistItem] = [],
        createdAt: Date = .now,
        updatedAt: Date = .now,
        isPinned: Bool = false,
        isDeleted: Bool = false,
        deletedAt: Date? = nil,
        folder: Folder? = nil
    ) {
        self.id = id
        self.title = title
        self.bodyText = bodyText
        self.checklistData = try? JSONEncoder().encode(checklistItems)
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.isPinned = isPinned
        self.isDeleted = isDeleted
        self.deletedAt = deletedAt
        self.folder = folder
    }

    var checklistItems: [ChecklistItem] {
        get {
            guard let data = checklistData else { return [] }
            return (try? JSONDecoder().decode([ChecklistItem].self, from: data)) ?? []
        }
        set {
            checklistData = try? JSONEncoder().encode(newValue)
            updatedAt = .now
        }
    }

    var displayTitle: String {
        let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
        if !trimmed.isEmpty { return trimmed }

        let firstLine = bodyText
            .split(whereSeparator: \.isNewline)
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .first(where: { !$0.isEmpty })
        if let firstLine { return String(firstLine) }

        if let firstItem = checklistItems.first(where: { !$0.text.trimmingCharacters(in: .whitespaces).isEmpty }) {
            return firstItem.text
        }
        return "Ghi chú mới"
    }

    var previewText: String {
        let cleanedBody = bodyText
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: "\n", with: " ")
        if !cleanedBody.isEmpty { return cleanedBody }

        if !checklistItems.isEmpty {
            let doneCount = checklistItems.filter(\.isCompleted).count
            return "\(doneCount)/\(checklistItems.count) mục hoàn thành"
        }
        return "Không có nội dung bổ sung"
    }

    var searchableText: String {
        let checklistJoined = checklistItems.map(\.text).joined(separator: " ")
        return "\(title) \(bodyText) \(checklistJoined)".lowercased()
    }

    var wordCount: Int {
        let combined = "\(title) \(bodyText) \(checklistItems.map(\.text).joined(separator: " "))"
        return combined.split { $0.isWhitespace || $0.isNewline }.count
    }

    var shareText: String {
        var parts: [String] = []
        if !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            parts.append(title)
        }
        if !bodyText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            parts.append(bodyText)
        }
        if !checklistItems.isEmpty {
            let items = checklistItems.map { "\($0.isCompleted ? "☑︎" : "☐") \($0.text)" }.joined(separator: "\n")
            parts.append(items)
        }
        return parts.joined(separator: "\n\n")
    }

    func touch() {
        updatedAt = .now
    }

    func moveToTrash() {
        isDeleted = true
        isPinned = false
        deletedAt = .now
        updatedAt = .now
    }

    func restoreFromTrash() {
        isDeleted = false
        deletedAt = nil
        updatedAt = .now
    }
}
