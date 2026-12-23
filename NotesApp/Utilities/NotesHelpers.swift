import SwiftUI
import SwiftData

extension Color {
    static let notesAccent = Color(red: 0.89, green: 0.66, blue: 0.0)
    static let notesAccentSoft = Color(red: 0.96, green: 0.82, blue: 0.30).opacity(0.22)
}

enum NoteDateGroup: String, CaseIterable, Identifiable {
    case pinned = "Đã ghim"
    case today = "Hôm nay"
    case previous7Days = "7 ngày qua"
    case earlier = "Trước đó"

    var id: String { rawValue }
}

enum NotesGrouping {
    static func group(notes: [Note], isTrash: Bool = false) -> [(NoteDateGroup, [Note])] {
        let sorted = notes.sorted { lhs, rhs in
            if lhs.isPinned != rhs.isPinned { return lhs.isPinned && !rhs.isPinned }
            return lhs.updatedAt > rhs.updatedAt
        }

        if isTrash {
            return sorted.isEmpty ? [] : [(.earlier, sorted)]
        }

        let calendar = Calendar.current
        let now = Date()
        let sevenDaysAgo = calendar.date(byAdding: .day, value: -7, to: now) ?? now

        var buckets: [NoteDateGroup: [Note]] = [:]
        for note in sorted {
            if note.isPinned {
                buckets[.pinned, default: []].append(note)
            } else if calendar.isDateInToday(note.updatedAt) {
                buckets[.today, default: []].append(note)
            } else if note.updatedAt >= sevenDaysAgo {
                buckets[.previous7Days, default: []].append(note)
            } else {
                buckets[.earlier, default: []].append(note)
            }
        }

        return NoteDateGroup.allCases.compactMap { group in
            guard let items = buckets[group], !items.isEmpty else { return nil }
            return (group, items)
        }
    }

    static func shortTimestamp(_ date: Date) -> String {
        let calendar = Calendar.current
        if calendar.isDateInToday(date) {
            return date.formatted(date: .omitted, time: .shortened)
        }
        if calendar.isDateInYesterday(date) {
            return "Hôm qua"
        }
        return date.formatted(.dateTime.day().month(.abbreviated))
    }

    static func fullTimestamp(_ date: Date) -> String {
        date.formatted(.dateTime.day().month().year().hour().minute().locale(Locale(identifier: "vi_VN")))
    }
}

enum SampleDataSeeder {
    static func seedIfNeeded(context: ModelContext) {
        let folderDescriptor = FetchDescriptor<Folder>()
        let existingFolders = (try? context.fetch(folderDescriptor)) ?? []
        guard existingFolders.isEmpty else { return }

        let work = Folder(name: "Công việc", iconName: "briefcase", sortOrder: 0)
        let personal = Folder(name: "Cá nhân", iconName: "person", sortOrder: 1)
        let ideas = Folder(name: "Ý tưởng", iconName: "lightbulb", sortOrder: 2)

        context.insert(work)
        context.insert(personal)
        context.insert(ideas)

        let now = Date()
        let notes: [Note] = [
            Note(
                title: "Kế hoạch ra mắt ứng dụng",
                bodyText: "Hoàn thiện luồng tạo ghi chú, kiểm tra giao diện Dark Mode và chuẩn bị ảnh chụp màn hình cho App Store.\n\nƯu tiên trải nghiệm gõ nhanh, mượt mà và dễ tìm kiếm.",
                checklistItems: [
                    ChecklistItem(text: "Thiết kế icon ứng dụng", isCompleted: true),
                    ChecklistItem(text: "Kiểm thử SwiftData trên thiết bị thật", isCompleted: false),
                    ChecklistItem(text: "Gửi bản TestFlight cho nhóm beta", isCompleted: false)
                ],
                createdAt: now.addingTimeInterval(-3600 * 5),
                updatedAt: now.addingTimeInterval(-1200),
                isPinned: true,
                folder: work
            ),
            Note(
                title: "Danh sách đi siêu thị",
                bodyText: "Ghé cửa hàng gần nhà vào cuối giờ chiều.",
                checklistItems: [
                    ChecklistItem(text: "Cà phê rang xay", isCompleted: true),
                    ChecklistItem(text: "Sữa tươi không đường", isCompleted: false),
                    ChecklistItem(text: "Bánh mì nguyên cám", isCompleted: false),
                    ChecklistItem(text: "Trái cây theo mùa", isCompleted: false)
                ],
                createdAt: now.addingTimeInterval(-3600 * 2),
                updatedAt: now.addingTimeInterval(-3600),
                isPinned: false,
                folder: personal
            ),
            Note(
                title: "Ý tưởng tính năng tiếp theo",
                bodyText: "• Khóa ghi chú riêng tư bằng Face ID\n• Đồng bộ iCloud giữa iPhone, iPad và Mac\n• Quét tài liệu bằng camera (VisionKit)\n• Ghi chú giọng nói kèm chuyển đổi thành văn bản",
                createdAt: now.addingTimeInterval(-86400 * 2),
                updatedAt: now.addingTimeInterval(-86400 * 2),
                isPinned: false,
                folder: ideas
            ),
            Note(
                title: "Ghi chép cuộc họp đầu tuần",
                bodyText: "Nhóm thống nhất tập trung tối ưu tốc độ tải danh sách và rút gọn thao tác chuyển thư mục. Mục tiêu bản 1.0 hoàn thành trước thứ Sáu tuần sau.",
                createdAt: now.addingTimeInterval(-86400 * 4),
                updatedAt: now.addingTimeInterval(-86400 * 3),
                isPinned: false,
                folder: work
            ),
            Note(
                title: "Sách muốn đọc quý này",
                bodyText: "• Design of Everyday Things — Don Norman\n• Atomic Habits — James Clear\n• Show Your Work — Austin Kleon",
                createdAt: now.addingTimeInterval(-86400 * 12),
                updatedAt: now.addingTimeInterval(-86400 * 10),
                isPinned: false,
                folder: personal
            )
        ]

        notes.forEach { context.insert($0) }
        try? context.save()
    }
}
