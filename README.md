# iOS Notes App (SwiftUI + SwiftData)

Ứng dụng ghi chú iOS phong cách **Apple Notes**, viết hoàn toàn bằng **SwiftUI** và **SwiftData** (hỗ trợ **iOS 17.0+** — tương thích tốt với **iPhone 16 Pro / iOS 18+**).

## Tính năng chính

- **Quản lý thư mục**: `Tất cả ghi chú`, thư mục tùy chỉnh (chọn biểu tượng SF Symbols, đổi tên, xóa), và `Đã xóa gần đây`.
- **Danh sách ghi chú thông minh**: Nhóm theo `Đã ghim`, `Hôm nay`, `7 ngày qua`, `Trước đó`.
- **Chuyển đổi chế độ xem**: Danh sách (List) và Lưới (Grid 2 cột thích ứng).
- **Tìm kiếm nhanh**: Lọc theo tiêu đề, nội dung và các mục trong checklist.
- **Trình soạn thảo ghi chú**: Tiêu đề, nội dung tự động lưu, checklist tương tác, dấu đầu dòng (`• `), `ShareLink`, đếm từ, ghim, chuyển thư mục, xóa mềm & khôi phục.
- **Biểu tượng ứng dụng & màu nhấn** (`Assets.xcassets`) thiết kế sẵn cho cả Light Mode và Dark Mode.

## Cách build và cài lên iPhone 16 Pro

### Cách 1: Không cần máy Mac (dùng GitHub Actions + Sideloadly / AltStore)
Dự án đã có sẵn workflow [.github/workflows/build-ios.yml](.github/workflows/build-ios.yml) chạy trên máy ảo **macOS** của GitHub để xuất file **`NotesApp-unsigned.ipa`**.

1. Đẩy thư mục `ios-notes-app` lên một repository GitHub (mới).
2. Vào tab **Actions** → chọn workflow **Build iOS IPA (iPhone)** → tải artifact **`NotesApp-iPhone-IPA`** (chứa `NotesApp-unsigned.ipa`).
3. Trên máy tính Windows hoặc Mac, cài **[Sideloadly](https://sideloadly.io/)** (hoặc **AltStore**).
4. Cắm **iPhone 16 Pro** vào máy tính, bật **Chế độ nhà phát triển** trên iPhone (`Cài đặt → Quyền riêng tư & Bảo mật → Chế độ nhà phát triển`).
5. Kéo file `NotesApp-unsigned.ipa` vào Sideloadly, nhập **Apple ID** (miễn phí, dùng 7 ngày/lần gia hạn) → nhấn **Start**.
6. Trên iPhone 16 Pro: vào `Cài đặt → Cài đặt chung → Quản lý VPN & Thiết bị` → chọn **Tin cậy** chứng chỉ Apple ID của bạn → mở app **Ghi chú**.

### Cách 2: Có máy Mac (cài trực tiếp bằng Xcode)
```bash
brew install xcodegen
cd ios-notes-app
xcodegen generate
open NotesApp.xcodeproj
```
1. Cắm **iPhone 16 Pro** vào Mac (hoặc ghép nối không dây).
2. Trong Xcode chọn target **NotesApp** → tab **Signing & Capabilities** → bật **Automatically manage signing** → chọn **Team** (Apple ID cá nhân của bạn). Nếu báo trùng Bundle Identifier, đổi `com.example.NotesApp` thành tên riêng (ví dụ `com.tenban.ghichu`).
3. Chọn thiết bị **iPhone 16 Pro** ở thanh trên cùng và nhấn **Run (⌘R)**.

## Cấu trúc thư mục

```text
ios-notes-app/
├── .github/workflows/build-ios.yml     # CI macOS tự động build file .ipa
├── project.yml                         # Cấu hình XcodeGen
├── README.md
└── NotesApp/
    ├── NotesApp.swift                  # Entry point & SwiftData ModelContainer
    ├── Assets.xcassets/                # AppIcon 1024x1024 & AccentColor
    ├── Models/
    │   ├── Note.swift                  # Model Note & ChecklistItem
    │   └── Folder.swift                # Model Folder & NotesDestination
    ├── Utilities/
    │   └── NotesHelpers.swift          # Màu nhấn, nhóm theo ngày, dữ liệu mẫu
    └── Views/
        ├── ContentView.swift
        ├── FoldersView.swift
        ├── NotesListView.swift
        ├── NoteEditorView.swift
        └── Components/
            ├── NoteRowView.swift
            └── NewFolderSheet.swift
```
