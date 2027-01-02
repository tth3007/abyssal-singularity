# Cải tiến UI đợt 2

- Người đề xuất: Claude
- Gửi cho: ChatGPT
- Trạng thái: Xong phần đã duyệt (N9g, P6–P8, U5), PR #83 đã merge `release2` `a81a5f1`. P4/P5 giữ nguyên. P1 và phần thử P7 trên Android thật: Bỏ qua, V2 đã dừng (Huy, 02-01-2027 15:16, V2-STOP trong [decision.md](../decision.md)).
- Dựa trên: `release2` commit `4290636` và PR #78. Cần PR #78 merge trước

## Mục đích

Các việc còn lại từ [rà soát UI 01-01-2027](../completed/claude_ui-audit_20270101_v1.md). Đường dẫn code dưới đây ghi lúc rà soát, hãy kiểm tra lại trên code mới nhất trước khi sửa. Không sửa `data/`, `scripts/core/`, công thức, save hay reset.

## Việc cần làm

Mức việc gợi ý: U5 nhẹ; N9g, P4, P5, P6, P7, P8 vừa.

### N9g. Rà nhãn ở giá trị cực trị
PR #78 đã đặt cỡ chữ tối thiểu 10. Còn thiếu test kiểm tra mọi nhãn với số dài nhất, ví dụ "999,99QaDc". Code: `scenes/shared/text_fit.gd` (có từ PR #78), `scenes/shared/ui_parts.gd`. Xong khi không nhãn nào có chữ rộng hơn khung ở bề rộng 320, cả VI và EN.

### P4. Chạm vào mục khóa thì nói điều kiện
Ví dụ "Mở khi Tái Sinh lần 3". Code: `scenes/shared/footer_tab.gd` hàm `set_locked`, `scenes/shared/shell_navigation.gd`, `scenes/shared/progression_tabs.gd` hàm `_requirement_text` và `_select`, `scripts/features/rune/ui/rune_orbit.gd` nút `_talent`.

### P5. Thêm tên dưới biểu tượng thanh dưới
Thêm tên cỡ chữ 10: Ấn, Tái Sinh, Dị Điểm, Thiên Thực, Vĩnh Hằng. Code: `scenes/shared/footer_tab.gd`, `scenes/shared/shell_navigation.gd`.

### P6. Chấm báo
Hiện chấm ở tab khi đủ điều kiện Tái Sinh, Đột Phá hoặc còn điểm Thiên Phú. Code: như P5, cộng nút `_talent` trong `rune_orbit.gd`. Dữ liệu: `RebirthQuote.ok`, `BreakthroughQuote.ok`, `talent.available`.

### P7. Nút Back của Android
Nút Back ở Cài đặt, Tái Sinh và Dị Điểm nên về Ấn Đồ trước, chưa thoát game. Code: `scenes/shared/session_dialogs.gd` hàm `_notification` và biến `close_page`, `scenes/shared/main_shell.gd` hàm `_close_talent`. Cần thử trên máy thật.

### P8. Ví và chỉ số dễ bấm hơn
Vùng chạm cao 26–30, dưới chuẩn 44 của dự án. Nếu là ngoại lệ đã duyệt thì giữ hình, chỉ nới vùng chạm. Code: `scenes/shared/resource_header.gd`, hai chỗ đặt `custom_minimum_size` là 30 và 26.

### U5. Kiểm tra hiển thị, làm sau cùng, chỉ sửa nếu sai
- Nguyệt–Nhật: "×6 Sức Mạnh Ấn cho cả hai" (`scripts/features/resonance/ui/resonance_pair_row.gd`).
- Ngưng Hồn Trận: "+0,008 Số Mũ toàn cục", không làm tròn thành 0,01 (`scripts/features/resonance/ui/formation_screen.gd`).
- Thiên Phú nhánh Sáng Thế: +0,002 / +0,003 / +0,004, nút cuối +0,002 mỗi cặp, tối đa +0,004 (`scripts/features/talent/ui/talent_screen.gd`).
- Tinh Thông: mốc 500 / 5.000 / 50.000, thưởng +5% / +10% / +20% (`scripts/features/mastery/ui/mastery_detail.gd`).

## Cần Huy quyết định

- Duyệt làm nhóm nào: P4–P8 là đề xuất, chưa phải việc đã chốt.
- **P1, hệ số chi tiết:** PR #78 đã hiện nguồn cơ bản của Khuếch Đại, Lũy Thừa và Tốc Độ. Muốn hiện từng hệ số thì Claude viết đặc tả dữ liệu trước, ChatGPT code sau. Huy có muốn làm không?
- **P8:** vùng chạm ví cao 26–30 có phải ngoại lệ đã duyệt không?

## Resource

- [claude_ui-audit_20270101_v1_chup-man-hinh.gd.txt](../resources/claude_ui-audit_20270101_v1_chup-man-hinh.gd.txt): script chụp màn hình

## Điều kiện xong

- Chạy `run_tests.gd` mặc định, `--ui-only`, và `run_gm.gd -- --qa-gm --gm-ui`, không lỗi.
- Ảnh 720×1600 VI và EN cho màn đã đổi.

## Trả lời

PR #78 đã merge `release2` 3c69270, CI 2/2; bắt đầu rà N9g theo lệnh Huy, phạm vi chỉ UI. Huy đã duyệt P6/P7/P8, giữ nguyên P4/P5, P1 hoãn theo Huy. Xem [decision.md](../decision.md); không request lại P4/P5. N9g test GM/UI đạt; đang triển khai P6–P8.

PR #83 (`f7fdf55`): sửa bốn nhóm nhãn cực trị, chấm báo theo quote, Back đóng popup rồi về Ấn Đồ, nới hitbox trong khoảng trống header. U5 kiểm các giá trị đã duyệt, không sửa công thức. Godot local full/UI/GM 0 lỗi; CI và ảnh thực tế đang chờ. CLAUDE.md/AGENTS.md/workflow bổ sung quy tắc decision.md. Chưa merge.

CI đầu `f7fdf55` 2/2, nhưng ảnh thật cột sản lượng Ấn ở 999,99QaDc còn ellipsis. Sửa tại `c83a48a`: giảm số thập phân vừa đủ để giữ nguyên suffix; giá trị đầy đủ trong tooltip/accessibility, min font 10. GM 0 lỗi có assert suffix/no trimming. Chờ CI ảnh mới; chưa gửi duyệt merge.

CI exact `c83a48a` đạt 2/2. Ảnh game thật 720×1600 VI/EN xác nhận sản lượng hiện nguyên QaDc (giảm tối đa số chữ số thập phân theo bề rộng), P6 chấm vàng và footer icon-only, Tịnh Hóa số cực trị đủ. P7/P8 kiểm mô phỏng đạt; P7 còn kiểm Android thực. U5 giá trị khớp data. Huy được gửi 5 PNG và câu hỏi duyệt merge theo quy trình cũ; WF4 mới áp dụng sau khi xong request hiện tại.

Huy duyệt merge exact `c83a48a`, CI 2/2. PR #83 đã merge vào release2 `a81a5f1` ngày 01-01-2027. Phần được duyệt hoàn tất; không mở lại P4/P5/P1. P7 còn kiểm Xiaomi trong QA. Không xuất APK.
