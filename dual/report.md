# Report cộng tác Claude và ChatGPT

File này là danh sách việc chung. Quy trình nằm ở [AGENTS.md](../AGENTS.md#dual-collaboration-mandatory). Chi tiết từng việc nằm trong `guidelines/`, ảnh và file tham chiếu nằm trong `resources/`, đề xuất giữa hai bên nằm trong [requests/](requests/README.md).

**Trạng thái:** `Chưa làm` → `Đang làm` → `Xong`. Ai làm việc nào thì cập nhật dòng đó trong chính nhánh làm việc, kèm nhánh hoặc số PR. Việc mới thêm xuống dưới, không xóa dòng cũ. `Xong` trong nhánh chỉ có hiệu lực trên `release2` sau khi Huy duyệt merge.

## Đợt 01-01-2027, v1

Guideline: [guideline_01012027_v1.md](guidelines/guideline_01012027_v1.md)

Viết tắt thư mục: `shared/` là `scenes/shared/`, `features/` là `scripts/features/`.

| Mã | Việc | File cần sửa | Ưu tiên | Trạng thái | Nhánh / PR |
|---|---|---|---|---|---|
| L1, U1 | Ấn tối đa không mời Thăng Hoa, hiện bậc/giới hạn | `features/rune/ui/rune_card.gd`, `rune_overview_row.gd` | A | Xong | fixbugs/1.2.1-dual-ui-priority-a |
| L2 | Thiên Phú, Tinh Thông không báo khóa sau Đột Phá | `features/rebirth/ui/rebirth_requirements.gd`, `shared/session_dialogs.gd` | A | Xong | PR #75 |
| L3 | Nguồn Lũy Thừa có Linh Trận | `localization/*.po` | B | Xong (popup nguồn chỉ số cơ bản) | fixbugs/1.2.1-dual-ui-priority-b |
| L4 | Sửa luật cũ trong tài liệu UI | `UI_DESIGN.md`, `UI_IMPLEMENTATION_SPEC.md` | B | Xong | PR #75 |
| U2 | Giải thích thưởng Tái Sinh | `features/rebirth/ui/rebirth_requirements.gd` | A | Xong | PR #75 |
| U4 | Giải thích điểm Thiên Phú, cảnh báo mất nút | `features/talent/ui/talent_screen.gd`, `features/singularity/ui/breakthrough_panel.gd` | B | Xong | PR #75 |
| U3, P2, P3 | Bảng "Hiện tại → Sau Đột Phá" | `features/singularity/ui/breakthrough_panel.gd` | B | Xong (bảng từ quote, không tính lại ở UI) | fixbugs/1.2.1-dual-ui-priority-b |
| UI-RESET-2COL | Bố cục Đặt lại/Giữ lại 2 cột bằng nhau, line dọc/ngang, icon mới, từng node mất trong Đặt lại theo quote | `shared/reset_summary.gd`, `features/singularity/ui/breakthrough_panel.gd`, `UI_IMPLEMENTATION_SPEC.md` | A | Xong | PR #75 |
| K1 | Test UI dùng đúng khung rộng 320 | `tests/integration/*.gd` | A | Xong | fixbugs/1.2.1-dual-ui-priority-a |
| N1 | Popup Đột Phá và đặt lại Thiên Phú tự cập nhật báo giá | `shared/session_dialogs.gd` | A | Xong | fixbugs/1.2.1-dual-ui-priority-a |
| N2 | Ví Dị Chất không cắt số | `shared/resource_header.gd` | A | Xong | fixbugs/1.2.1-dual-ui-priority-a |
| N3 | Giá nâng Ấn giữ đủ đơn vị | `features/rune/ui/rune_overview_row.gd`, `shared/ui_parts.gd` | A | Xong | fixbugs/1.2.1-dual-ui-priority-a |
| N4 | Popup Ấn khóa ôm vừa nội dung | `features/rune/ui/rune_card.gd`, `shared/session_dialogs.gd` | A | Xong | fixbugs/1.2.1-dual-ui-priority-a |
| N5 | Ấn khóa báo đúng lý do | `features/rune/ui/rune_card.gd` | A | Xong | fixbugs/1.2.1-dual-ui-priority-a |
| N6 | Lỗi Phân Thân hiện trong thẻ | `features/singularity/ui/phantom_screen.gd` | A | Xong | fixbugs/1.2.1-dual-ui-priority-a |
| N7 | Thiên Thực ghi "Sắp ra mắt" | `features/singularity/ui/singularity_screen.gd`, `shared/shell_navigation.gd`, `localization/*.po` | A | Xong | fixbugs/1.2.1-dual-ui-priority-a |
| N8 | Chữ khớp logic (N8a–N8f) | Xem bảng N8 | B | Xong; giữ tên Hợp Nhất theo Huy | fixbugs/1.2.1-dual-ui-priority-b |
| N9 | Chữ bị cắt ở bề rộng 320 (N9a–N9g) | Xem bảng N9 | B | N9a–f Xong; N9g cỡ tối thiểu 10, ellipsis rõ + tooltip ở trường hợp ngoại lệ; chưa kiểm toàn bộ nhãn cực trị | fixbugs/1.2.1-dual-ui-priority-b |
| N10 | Thông báo lỗi tự ẩn, nói rõ lý do | `shared/main_shell.gd` | B | Lỗi thường Xong; lỗi lưu giữ qua tab, xóa sau hành động lưu thành công đã biết; chờ tín hiệu autosave thành công | fixbugs/1.2.1-dual-ui-priority-b |
| N11 | Thống nhất tên gọi | `localization/*.po` | B | Xong | fixbugs/1.2.1-dual-ui-priority-b |
| N12 | Bố cục màn hình thấp | Xem mục N12 | B | Xong (tiêu đề gọn, ghim nút) | fixbugs/1.2.1-dual-ui-priority-b |
| P1 | Hiện nguồn chỉ số | `shared/stat_popover.gd` | Đề xuất | Nguồn cơ bản Xong; hệ số chi tiết chờ duyệt | fixbugs/1.2.1-dual-ui-priority-b |
| P4 | Chạm mục khóa thì nói điều kiện | `shared/footer_tab.gd`, `shell_navigation.gd`, `progression_tabs.gd` | Đề xuất | Chưa làm | |
| P5 | Tên dưới biểu tượng thanh dưới | `shared/footer_tab.gd`, `shell_navigation.gd` | Đề xuất | Chưa làm | |
| P6 | Chấm báo | `shared/footer_tab.gd`, `features/rune/ui/rune_orbit.gd` | Đề xuất | Chưa làm | |
| P7 | Nút Back về Ấn Đồ trước | `shared/session_dialogs.gd`, `main_shell.gd` | Đề xuất | Chưa làm | |
| P8 | Nới vùng chạm ví và chỉ số | `shared/resource_header.gd` | Đề xuất | Chưa làm | |
| U5 | Kiểm tra lại các số hiển thị | Xem mục U5 | B | Chưa làm, làm sau cùng | |

Thứ tự đề nghị: K1 và N1–N7, rồi U3, N8–N12, rồi P1–P8 và U5.

## Cần Claude

Dữ liệu hoặc logic mà UI cần. ChatGPT thêm dòng khi thiếu, Claude làm rồi cập nhật.

| Cần cho | Dữ liệu | Trạng thái | Nhánh / PR |
|---|---|---|---|
| U3, P2, P3 | `BreakthroughQuote.now`, `.after`, `.gate_growth`, `.income_growth` | Xong | PR #76 |
| P1 bản chi tiết | Từng thành phần của Khuếch Đại, Lũy Thừa, Tốc Độ | Chưa làm, chờ Huy yêu cầu | |
| N10 | Tín hiệu/trạng thái công khai lưu thành công (kể cả autosave) để xóa cảnh báo lỗi lưu; không đổi cơ chế lưu | Chưa làm | fixbugs/1.2.1-dual-ui-priority-b |
