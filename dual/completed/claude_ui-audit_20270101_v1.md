# Rà soát UI 01-01-2027

- Người đề xuất: Claude
- Người làm: ChatGPT
- Trạng thái: Xong phần đã giao. PR #78 đang chờ Huy merge
- Dựa trên: `release2` commit `ad9322b`

Claude chạy game thật bằng Godot 4.7.2 và chụp 44 màn hình mỗi lượt (VI và EN ở 9:20, VI ở 9:16 và máy tính bảng 3:4). Chưa thử trên điện thoại thật.

Mã việc: **L** là lệch logic và UI, **U** là bổ sung UI, **N** là lỗi mới, **P** là đề xuất, **K** là kích thước.

## Kết quả

| Mã | Việc | Trạng thái | PR |
|---|---|---|---|
| L1, U1 | Ấn tối đa không mời Thăng Hoa, hiện bậc/giới hạn | Xong | PR #77 |
| L2 | Thiên Phú, Tinh Thông không báo khóa sau Đột Phá | Xong | PR #75 |
| L3 | Nguồn Lũy Thừa có Linh Trận | Chờ merge. popup nguồn chỉ số cơ bản | PR #78 |
| L4 | Sửa luật cũ trong tài liệu UI | Xong | PR #75 |
| U2 | Giải thích thưởng Tái Sinh | Xong | PR #75 |
| U4 | Giải thích điểm Thiên Phú, cảnh báo mất nút | Xong | PR #75 |
| U3, P2, P3 | Bảng "Hiện tại → Sau Đột Phá" | Chờ merge. bảng từ quote, không tính lại ở UI | PR #78 |
| UI-RESET-2COL | Bố cục Đặt lại/Giữ lại 2 cột bằng nhau, line dọc/ngang, icon mới, từng node mất trong Đặt lại theo quote | Xong | PR #75 |
| K1 | Test UI dùng đúng khung rộng 320 | Xong | PR #77 |
| N1 | Popup Đột Phá và đặt lại Thiên Phú tự cập nhật báo giá | Xong | PR #77 |
| N2 | Ví Dị Chất không cắt số | Xong | PR #77 |
| N3 | Giá nâng Ấn giữ đủ đơn vị | Xong | PR #77 |
| N4 | Popup Ấn khóa ôm vừa nội dung | Xong | PR #77 |
| N5 | Ấn khóa báo đúng lý do | Xong | PR #77 |
| N6 | Lỗi Phân Thân hiện trong thẻ | Xong | PR #77 |
| N7 | Thiên Thực ghi "Sắp ra mắt" | Xong | PR #77 |
| N8 | Chữ khớp logic (N8a–N8f) | Chờ merge. giữ tên Hợp Nhất theo Huy | PR #78 |
| N9 | Chữ bị cắt ở bề rộng 320 (N9a–N9g) | Chờ merge. N9a–f Xong; N9g cỡ tối thiểu 10, ellipsis rõ + tooltip ở trường hợp ngoại lệ; chưa kiểm toàn bộ nhãn cực trị | PR #78 |
| N10 | Thông báo lỗi tự ẩn, nói rõ lý do | Chờ merge. Lỗi thường Xong; lỗi lưu giữ qua tab, xóa sau hành động lưu thành công đã biết; chờ tín hiệu autosave thành công | PR #78 |
| N11 | Thống nhất tên gọi | Chờ merge | PR #78 |
| N12 | Bố cục màn hình thấp | Chờ merge. tiêu đề gọn, ghim nút | PR #78 |
| P1 | Hiện nguồn chỉ số | Chờ merge. Nguồn cơ bản Xong; hệ số chi tiết chờ duyệt | PR #78 |

Dữ liệu U3, P2, P3 do Claude thêm ở PR #76.

Phần còn lại đã tách thành request mới:
- N9g (rà nhãn cực trị), P1 (hệ số chi tiết), P4–P8 và U5: [claude_ui-improvements_20270101_v1.md](../requests/claude_ui-improvements_20270101_v1.md)
- N10 (tín hiệu lưu thành công): [claude_save-success-signal_20270101_v1.md](../requests/claude_save-success-signal_20270101_v1.md)

Phần dưới là nội dung giao việc ban đầu, giữ nguyên để tra cứu.

## 1. Quy định chung

- ChatGPT sửa UI, chữ hiển thị và tài liệu UI. **Không sửa** `data/`, `scripts/core/`, công thức, save hay reset. Thiếu dữ liệu thì tạo request `gpt_*` cho Claude.
- Công thức đúng nằm ở `CORE_V2_CONTRACT.md` §11. Tài liệu cũ hơn mà khác thì theo §11.
- Không viết cứng số cân bằng trong UI hay trong chữ. Lấy từ quote, snapshot hoặc catalog.
- Chữ mới phải có ở cả `localization/vi.po` và `localization/en.po`, placeholder khớp nhau.
- Vị trí code ghi theo **file và tên hàm**, không theo số dòng, vì số dòng đổi sau mỗi PR.

## 2. Kích thước màn hình (K1)

`project.godot` đặt khung gốc 320×568, kiểu `canvas_items` + `expand`. Vì vậy điện thoại dọc nào cũng có bề rộng logic đúng **320**, không phải 360:

| Màn hình | Khung logic thật |
|---|---|
| 360×800, 720×1600, 1080×2400 (9:20) | 320×711 |
| 720×1280, 1080×1920 (9:16) | 320×568 |
| Máy tính bảng 1200×1600 (3:4) | 426×568 |

- **Lỗi:** nhiều test UI gán `content_scale_size = root.size`, nên "360×800" trong test rộng hơn máy thật 40 đơn vị và bỏ lọt lỗi cắt chữ.
- **Code:** tìm `content_scale_size` trong `tests/integration/`, gồm `test_main_ui.gd`, `test_awakening_ui.gd`, `test_transcendence_ui.gd`, `test_header_ui.gd`, `test_qa_ui.gd`, `test_progression_subtabs.gd`, `test_resonance_ui.gd`, `test_rune_overview_ui.gd`, `test_offline_ui.gd`, `test_startup.gd`, `test_v16_presentation.gd`, `test_soul_shop_ui.gd`, `test_rune_hotfix_layout.gd`, `test_playtest_save.gd`.
- **Sửa:** giữ `content_scale_size` là 320×568, chỉ đổi `root.size`.
- **Resource:** script chụp mẫu [claude_ui-audit_20270101_v1_chup-man-hinh.gd.txt](../resources/claude_ui-audit_20270101_v1_chup-man-hinh.gd.txt), cách chạy ghi ở đầu file.
- **Xong khi:** test chạy đúng khung 320 ở 720×1600 và 720×1280, cả VI và EN.

## 3. Lệch logic và UI

PR #75 đã làm phần lớn L1–L4, U1, U2 và U4. Dưới đây là yêu cầu để đối chiếu và **phần còn thiếu**.

### L1, U1. Ấn đã tối đa vẫn mời Thăng Hoa, và hiện giới hạn bậc
- **Luật:** bậc tối đa = min(7, 4 + 1 mỗi 3 lần Đột Phá), đọc từ `view.rune_actions[id].rank_cap`, `.rank_maxed`, `.next_rank_stage`.
- **Code:** `scripts/features/rune/ui/rune_card.gd` hàm `refresh`; `scripts/features/rune/ui/rune_overview_row.gd` hàm `refresh`.
- **Resource:** [L1-L2-thang-hoa-va-tai-sinh.jpg](../resources/claude_ui-audit_20270101_v1_L1-L2-thang-hoa-va-tai-sinh.jpg) (trước khi sửa).
- **Còn thiếu sau PR #75:** lý do "Đột Phá lần %d để tăng giới hạn Thăng Hoa" chỉ nằm trong tooltip. Tooltip dựa vào di chuột nên không đáng tin trên màn hình cảm ứng. Cần hiện thành chữ trong thẻ Ấn.
- **Xong khi:** ba trạng thái chưa đủ cấp, có thể Thăng Hoa và đã tối đa khác nhau, lý do đọc được mà không cần tooltip.

### L2. Popup Tái Sinh báo Thiên Phú và Tinh Thông bị khóa sau Đột Phá
- **Luật:** mở khi Tái Sinh vòng đạt 10 **hoặc** đã Đột Phá ít nhất một lần, đọc từ `ui_snapshot(...).access.talent`.
- **Code:** `scripts/features/rebirth/ui/rebirth_requirements.gd` hàm `_refresh_milestones`; `scenes/shared/session_dialogs.gd` hàm `_render_rebirth`.
- **Resource:** cùng ảnh với L1.
- **Còn thiếu sau PR #75:** không.

### L3. Chú thích nguồn Lũy Thừa thiếu Linh Trận
- **Code:** khóa `stat.exponent_source` trong `localization/vi.po` và `en.po`.
- **Còn thiếu sau PR #75:** chữ đã đúng nhưng chưa màn hình nào dùng khóa này. Hiện ra ở P1.

### L4. Tài liệu UI còn luật cũ
- **Code:** `UI_DESIGN.md` và `UI_IMPLEMENTATION_SPEC.md`, phần Thiên Phú và Tinh Thông.
- **Còn thiếu sau PR #75:** không.

### U2. Tái Sinh: giải thích thưởng và hệ số chờ
- **Dữ liệu:** `RebirthQuote.base_reward`, `.band_factor`, `.bands`, `.reward`. Không tự tính lại tổng.
- **Code:** `scripts/features/rebirth/ui/rebirth_requirements.gd` hàm `refresh`.
- **Còn thiếu sau PR #75:** không.

### U3, P2, P3. Đột Phá: nói rõ được gì và khó hơn bao nhiêu
Dữ liệu có sẵn trong `scripts/shared/contracts/breakthrough_quote.gd` (PR #76), mô tả ở `CORE_V2_CONTRACT.md` §11.7.

- **Code:** `scripts/features/singularity/ui/breakthrough_panel.gd` hàm `refresh`, nhãn `_growth` (khóa `singularity.growth_hint`, có từ PR #75). Bảng dùng `scenes/shared/comparison_table.gd`.
- **Sửa:** thay câu `singularity.growth_hint` bằng bảng "Hiện tại → Sau Đột Phá", lấy từ `quote.now` và `quote.after`:

| Dòng | Trường | Kiểu | Lần 0 → 1 | Lần 2 → 3 |
|---|---|---|---|---|
| Thu nhập vĩnh viễn | `income_factor` | float | ×1 → ×1,875 | ×2,8125 → ×4,2188 |
| Hệ số Dị Chất | `matter_factor` | int | ×2 → ×3 | ×4 → ×5 |
| Giới hạn Thăng Hoa | `rank_cap` | int | 4 → 4 (ẩn dòng) | 4 → 5 |
| Mốc Đột Phá | `threshold` | BigNumber dạng snapshot | 1e38 → 1e40 | 1e42 → 1e44 |
| Mốc Tái Sinh lần 1 | `rebirth_threshold` | BigNumber dạng snapshot | 1e12 → 1e14 | 1e16 → 1e18 |

- BigNumber hiển thị bằng `UiParts.localized_number`.
- Dưới bảng ghi "Mọi mốc Đột Phá và Tái Sinh ×100", số 100 lấy từ `quote.gate_growth`.
- Mốc tăng là khó hơn, nên đừng tô xanh như điều tốt (xem N8).
- `income_factor` **đã gồm** mốc ×1,25 của Dị Điểm Đồ ở lần 1. Đừng nhân thêm. Từ lần 2 mỗi lần đúng ×1,5 (`quote.income_growth`).
- `matter_factor` chỉ là hệ số. Số Dị Chất nhận ngay lần này là `quote.reward`.
- Lần 10 (Hợp Nhất): `after.threshold` rỗng và `after.matter_factor` bằng 0, ẩn hai dòng đó. Sau Hợp Nhất `after` rỗng, ẩn cả bảng. `now` rỗng khi game đang tải, cũng ẩn bảng.
- **Xong khi:** đúng số ở lần 0, 2, 9 và sau Hợp Nhất, popup không tràn ở 720×1600 và 720×1280, cả VI và EN.

### U4. Thiên Phú: giải thích cách có điểm
- **Dữ liệu:** `talent.budget`, `BreakthroughQuote.talents_lost`.
- **Code:** `scripts/features/talent/ui/talent_screen.gd` hàm `refresh`; `scripts/features/singularity/ui/breakthrough_panel.gd` hàm `refresh`.
- **Còn thiếu sau PR #75:** không.

### U5. Kiểm tra hiển thị, chỉ sửa nếu sai
- Nguyệt–Nhật: "×6 Sức Mạnh Ấn cho cả hai" (`scripts/features/resonance/ui/resonance_pair_row.gd`).
- Ngưng Hồn Trận: "+0,008 Số Mũ toàn cục", không làm tròn thành 0,01 (`scripts/features/resonance/ui/formation_screen.gd`).
- Thiên Phú nhánh Sáng Thế: +0,002 / +0,003 / +0,004, nút cuối +0,002 mỗi cặp, tối đa +0,004 (`scripts/features/talent/ui/talent_screen.gd`).
- Tinh Thông: mốc 500 / 5.000 / 50.000, thưởng +5% / +10% / +20% (`scripts/features/mastery/ui/mastery_detail.gd`).

## 4. Ưu tiên A: sai thông tin hoặc chặn thao tác

### N1. Không xác nhận được Đột Phá khi Phân Thân đang chạy
- **Hiện tượng:** mở popup Đột Phá khi Phân Thân Luyện Ấn đang bật, chờ 3 giây rồi bấm Đột Phá. Game báo "Báo giá đã thay đổi" và không Đột Phá. Popup đặt lại Thiên Phú bị y hệt. Đã tái hiện cả hai.
- **Resource:** [N1-popup-dot-pha-bao-gia-cu.jpg](../resources/claude_ui-audit_20270101_v1_N1-popup-dot-pha-bao-gia-cu.jpg)
- **Code:** `scenes/shared/session_dialogs.gd` hàm `refresh`. Khối `match _mode` có `phantom`, `ascension`, `rebirth` nhưng thiếu `breakthrough`, `breakthrough_milestones` và `respec`.
- **Sửa:** với hai chế độ Đột Phá, lấy lại `_game.preview_breakthrough()` rồi vẽ lại. Với `respec`, lấy lại `_game.preview_talent("respec")`. Không nới điều kiện `matches()` trong logic.
- **Xong khi:** bật Phân Thân, chờ 3 giây, bấm một lần là thành công ở cả hai popup. Số thưởng trong popup cũng tự cập nhật.

### N2. Ví Dị Chất sau Hợp Nhất hiện sai số
- **Hiện tượng:** tốc độ thật "+0,52 / giây" chỉ còn thấy "2 / giây". Số dư 987,65M còn "987,65". Chữ Tinh Hoa và Hồn Thạch bị kéo nhỏ xuống cỡ 9.
- **Resource:** [N2-vi-di-chat-cat-so.jpg](../resources/claude_ui-audit_20270101_v1_N2-vi-di-chat-cat-so.jpg)
- **Code:** `scenes/shared/resource_header.gd`: cột trống `_gold_reserved`, hàm `_fit_amounts` dùng chung cỡ chữ nhỏ nhất cho cả ba ví, hàm `_value` đặt `clip_text`. Nhãn tốc độ chỉ rộng 31 nhưng cần 48 ở cỡ chữ 9.
- **Sửa:** sau Hợp Nhất, cho ví Dị Chất dùng luôn cột trống. Mỗi ví tự tính cỡ chữ. Nếu vẫn thiếu chỗ thì ẩn tốc độ khỏi ví, vì bấm vào ví đã có. Không bao giờ cắt số.
- **Xong khi:** đủ chữ với số dư 42, 12,35K và 987,65M, cả VI và EN.

### N3. Giá nâng Ấn bị mất chữ cuối của đơn vị
- **Hiện tượng:** "705,76Qa" hiện thành "705,76Q", không phân biệt được Qa (1e15) với Qu (1e18). "505,08No" hiện thành "505,08N".
- **Resource:** [N3-gia-nang-an-mat-don-vi.jpg](../resources/claude_ui-audit_20270101_v1_N3-gia-nang-an-mat-don-vi.jpg)
- **Code:** `scripts/features/rune/ui/rune_overview_row.gd` hàm `_fit_action` chỉ trừ 10 + 15, ít hơn phần viền và biểu tượng thật, và dừng ở cỡ chữ 9.
- **Sửa:** tính chỗ trống từ stylebox và biểu tượng thật. Khi không đủ chỗ thì bớt số lẻ (706Qa) thay vì để bị cắt. Nên viết một hàm dùng chung trong `scenes/shared/ui_parts.gd` cho mọi nút giá.
- **Xong khi:** "101,02UDc" và "999,99QaDc" còn nguyên đơn vị.

### N4. Chạm Ấn khóa lần đầu thì popup cao hết màn hình
- **Hiện tượng:** lần đầu mở thẻ một Ấn chưa mở, popup cao 591 trong khi nội dung chỉ cần 203. Lần mở sau thì đúng.
- **Resource:** [N4-N5-popup-an-khoa.jpg](../resources/claude_ui-audit_20270101_v1_N4-N5-popup-an-khoa.jpg)
- **Code:** nhãn `_status` trong `scripts/features/rune/ui/rune_card.gd`; chế độ `rune_detail` trong `scenes/shared/session_dialogs.gd`. Nguyên nhân là suy đoán từ code: `_status` tự xuống dòng được đo khi bề rộng còn bằng 0 và khung không được tính lại.
- **Sửa:** nối `minimum_size_changed` của thẻ Ấn để tính lại khung, giống `_phantom_panel` và `_breakthrough_panel` trong `session_dialogs.gd`.
- **Xong khi:** khởi động game mới, chạm Viêm Ấn lần đầu, khung ôm vừa nội dung.

### N5. Ấn khóa báo sai lý do
- **Hiện tượng:** có 150K Tinh Hoa nhưng Mộc Ấn vẫn ghi "Chưa mở · Cần 10K Tinh Hoa". Lý do thật là chưa mở Quang Ấn, vì logic bắt mở theo thứ tự.
- **Resource:** cùng ảnh với N4, bên trái.
- **Code:** `scripts/features/rune/ui/rune_card.gd` hàm `_status_text`.
- **Sửa:** nếu Ấn đứng trước theo thứ tự `_catalog.runes` chưa mở thì ghi "Mở %s trước". Nếu đã mở mà thiếu tiền thì giữ câu hiện tại.
- **Xong khi:** "cần Ấn trước", "thiếu Tinh Hoa" và "có thể mở" có ba câu khác nhau.

### N6. Lỗi ở Phân Thân nằm ngoài màn hình
- **Hiện tượng:** bật Phân Thân Tái Sinh khi chưa nhập ngưỡng Hồn Thạch thì có vẻ không có gì xảy ra. Lỗi nằm tận cuối trang và còn lưu sau khi chuyển tab. Nút "Tắt" sáng tím còn "Bật" lại mờ, không rõ là trạng thái hay hành động.
- **Resource:** [N6-loi-phan-than-nam-ngoai-man.jpg](../resources/claude_ui-audit_20270101_v1_N6-loi-phan-than-nam-ngoai-man.jpg)
- **Code:** `scripts/features/singularity/ui/phantom_screen.gd`: nhãn `_notice`, hàm `_report`, `_build_card`, `_build_threshold` và `refresh`.
- **Sửa:** hiện lỗi ngay trong thẻ vừa bấm, đưa con trỏ vào ô ngưỡng `minimum`, xóa lỗi khi đổi tab. Ghi sẵn "Cần đặt ngưỡng để bật" khi ngưỡng trống. Dùng cặp nút Bật/Tắt như `scripts/features/settings/ui/language_settings.gd`.
- **Xong khi:** bật mà thiếu ngưỡng thì thấy lý do ngay, không phải cuộn.

### N7. "Đã mở Thiên Thực" nhưng tab Thiên Thực vẫn khóa
- **Hiện tượng:** sau Hợp Nhất, trang Dị Điểm ghi "Đã mở Thiên Thực · 10 Mật Ấn" trong khi tab dưới vẫn bị xích. Thiên Thực chưa được làm.
- **Resource:** [N7-thien-thuc-mau-thuan.jpg](../resources/claude_ui-audit_20270101_v1_N7-thien-thuc-mau-thuan.jpg)
- **Code:** nhãn `_eclipse` trong `scripts/features/singularity/ui/singularity_screen.gd`; mô tả tab khóa trong `scenes/shared/shell_navigation.gd` hàm `refresh`; khóa `singularity.eclipse`, `singularity.final`, `devour.locked` trong hai file `.po`.
- **Sửa:** không mở tab trống. Đổi thành "Đủ điều kiện Thiên Thực · Sắp ra mắt · %s Mật Ấn". `singularity.final` và `devour.locked` cũng nói "Sắp ra mắt".
- **Xong khi:** không còn chỗ nào nói Thiên Thực đã mở.

## 5. Ưu tiên B: chữ thiếu, cũ hoặc khó đọc

### N8. Nội dung chữ chưa khớp logic
**Resource:** [N8-tinh-luyen-va-dot-pha.jpg](../resources/claude_ui-audit_20270101_v1_N8-tinh-luyen-va-dot-pha.jpg)

| Mã | Đang hiện | Cần sửa | Code |
|---|---|---|---|
| N8a | Nhóm "Giữ" khi Đột Phá thiếu Ám Điện và Phân Thân, dù logic giữ cả hai | Thêm hai mục này | Sau PR #75: `scenes/shared/reset_summary.gd` hàm `refresh`, nhánh `breakthrough`, khóa `reset.summary.*`. Trước PR #75: khóa `singularity.keep` |
| N8b | Tinh Luyện luôn ghi "Hiệu lực sau Thăng Hoa", cả khi Ấn đã Thăng Hoa 2 | Chỉ hiện khi biến `dormant` là `true` | `scripts/features/resonance/ui/refinement_screen.gd` hàm `_refresh_detail`, nhãn `_note`. Test `test_progression_subtabs.gd` đang kiểm tra chữ cũ, cần sửa theo |
| N8c | "+0,0%", "+20,0%" | "+0%", "+20%" | `scripts/features/resonance/ui/awakening_display.gd` hàm `percent` |
| N8d | Ám Điện cấp 0: "−0 → −10% giá" | "0 → −10% giá" | `scripts/features/singularity/ui/dark_hall_screen.gd` hàm `refresh`, biến `sign_text` |
| N8e | Nâng cấp thứ 4 của Ám Điện tên "Hợp Nhất", trùng tên sự kiện | **Không sửa.** Huy chốt giữ tên "Hợp Nhất" (01-01-2027) | Khóa `dark_hall.convergence_yield` |
| N8f | Giá nâng cấp tăng nhưng tô xanh như điều tốt | Giá tăng dùng màu cảnh báo hoặc trung tính | `scenes/shared/comparison_table.gd` hàm `row` và `_update_row`; dòng `stat.level_cost` trong `scripts/features/rebirth/ui/reset_preview.gd` hàm `ascension` |

### N9. Chữ bị cắt hoặc quá nhỏ ở bề rộng 320
**Resource:** [N9-cat-chu-tieng-viet.jpg](../resources/claude_ui-audit_20270101_v1_N9-cat-chu-tieng-viet.jpg), [N9-cat-chu-tieng-anh.jpg](../resources/claude_ui-audit_20270101_v1_N9-cat-chu-tieng-anh.jpg)

| Mã | Bị gì | Sửa | Code |
|---|---|---|---|
| N9a | Tổ Hợp: "×4 Sức Mạnh Ấn cho cả", "×0,7 chi phí tăng cấp m" | Rút còn "×4 Sức Mạnh", "×0,7 giá nâng mọi Ấn", câu đầy đủ để trong popup | `scripts/features/resonance/ui/resonance_pair_row.gd` hàm `refresh`, nhãn `_effect`; khóa `resonance.effect.*` |
| N9b | Phân Thân chưa mua: "Triệu hồi bằng Nguyên Năn" | Bỏ dòng này, nút giá đã có biểu tượng | `scripts/features/singularity/ui/phantom_screen.gd` hàm `refresh`, khóa `phantom.purchase_hint` |
| N9c | Tab "Tinh Luyện" chạm viền; tab EN "reakthroug", "ombinatio", "urificatio" | Bỏ hai gạch trang trí hai bên tên tab, thêm tên ngắn cho EN | `scenes/shared/progression_tabs.gd` hàm `_add_button` và `_caption_line` |
| N9d | Nút EN "Singularity Arra" | Dùng "Array" hoặc cho nút tự co chữ | `scripts/features/singularity/ui/singularity_screen.gd` hàm `_compact_action`; khóa `singularity.milestones_button` |
| N9e | Điều kiện Tái Sinh EN: hai dòng đều là "Runes with Ascension", **mất số bậc** | "Ascended ≥ 1", "Ascended ≥ 2" | `scripts/features/rebirth/ui/rebirth_requirements.gd` hàm `_display_row`; khóa `awakening.requirement.ascension` |
| N9f | Thẻ Ấn: cấp và bậc còn cỡ 8 khi có huy hiệu Tinh Thông | Đưa cấp và bậc xuống dòng riêng | `scripts/features/rune/ui/rune_card.gd` hàm `_fit_title` |
| N9g | `UiParts.fit_text` dừng ở cỡ 9 rồi cắt im lặng | Cỡ chữ tối thiểu 10, thêm test: không nhãn nào có chữ rộng hơn khung | `scenes/shared/ui_parts.gd` hàm `fit_text`, `fit_inline` |

### N10. Thông báo lỗi chung không tự mất
- **Hiện tượng:** "Chưa thể thực hiện" hiện trên đầu trang, đẩy cả màn hình xuống và chỉ mất khi chuyển tab.
- **Code:** `scenes/shared/main_shell.gd`: biến `_notice`, nhãn `_banner`, hàm `_refresh`, `_rune_action`, `_buy_soul`.
- **Sửa:** dùng dải nổi tự ẩn sau khoảng 3 giây và nói lý do cụ thể bằng `ResetPreview.error_key(result)`. Riêng `status.save_failed` giữ cho tới khi lưu được.
- **Xong khi:** lỗi thường tự mất, không đẩy bố cục.

### N11. Tên gọi chưa thống nhất
**Code:** `localization/en.po` và `localization/vi.po`.

| Thứ | Các tên đang dùng | Khóa ví dụ |
|---|---|---|
| Dị Chất (EN) | Singular Matter, Dark Matter | `currency.dark_matter`, `currency.dark_matter_help` |
| Hồn Thạch (EN) | Soul Stones, Soul Shards | `currency.soul_shards`, `talent.effect.tu_hon`, `rebirth.keep_short` |
| Nguyên Năng (EN) | Primordial Energy, Origin Energy | `purification.energy`, `offline.energy`, `stat.multiplier_source` |
| Phân Thân (EN) | Echoes, Phantom | `nav.phantom`, `phantom.warning_setting` |
| Khuếch Đại (EN) | Multiplier, Amplification | `stat.multiplier`, `purification.amplification` |
| Tốc Độ, Lũy Thừa (VI) | Tốc Độ / Tốc độ, Lũy Thừa / Số Mũ / Số mũ | `stat.speed`, `stat.exponent` |
| Tái Sinh (VI) | "TS 4" nên là "Tái Sinh 4" | `awakening.pair_gate` |

Tên chuẩn lấy theo bảng từ vựng ở `LOCALIZATION.md` §2. Thứ nào chưa có trong bảng thì dùng tên ở khóa `currency.*`, `stat.*`, `nav.*`.

### N12. Màn hình thấp (9:16 và máy tính bảng)
- **Hiện tượng:** Ấn Đồ chỉ thấy khoảng 2 trong 10 dòng Ấn. Nút mua Tinh Luyện và nút mở Thiên Phú nằm dưới mép màn hình.
- **Resource:** [N12-man-hinh-thap.jpg](../resources/claude_ui-audit_20270101_v1_N12-man-hinh-thap.jpg)
- **Code:** `scripts/features/rune/ui/rune_screen.gd` hàm `set_compact`; `scripts/features/resonance/ui/refinement_screen.gd` hàm `_build_purchase_button`; `scripts/features/talent/ui/talent_screen.gd`; `scenes/shared/main_shell.gd`.
- **Sửa:** ở chế độ thấp, gộp tiêu đề trang với hàng tab và ghim nút hành động chính ở cuối khung.
- **Xong khi:** ở 720×1280 thấy nút hành động chính mà không cần cuộn.

## 6. Đề xuất UI

- **P1. Giải thích nguồn chỉ số.** Người chơi thấy "Khuếch Đại" ×22,05 ở đầu trang, ×3,15 ở Tịnh Hóa và ×1 ở Hồn Điện mà không biết chúng liên quan thế nào (7 × 3,15 × 1 = 22,05). Hiện dòng "Nguồn" trong popup chỉ số bằng khóa `stat.multiplier_source`, `stat.exponent_source`, `stat.speed_source`. Code: `scenes/shared/stat_popover.gd` hàm `open` và `refresh`. Muốn hiện từng hệ số thì cần Claude thêm dữ liệu.
- **P4. Chạm vào mục khóa thì nói điều kiện.** Ví dụ "Mở khi Tái Sinh lần 3". Code: `scenes/shared/footer_tab.gd` hàm `set_locked`, `scenes/shared/shell_navigation.gd`, `scenes/shared/progression_tabs.gd` hàm `_requirement_text` và `_select`, `scripts/features/rune/ui/rune_orbit.gd` nút `_talent`.
- **P5. Thêm tên dưới biểu tượng thanh dưới**, cỡ 10: Ấn, Tái Sinh, Dị Điểm, Thiên Thực, Vĩnh Hằng. Code: `scenes/shared/footer_tab.gd`, `scenes/shared/shell_navigation.gd`.
- **P6. Chấm báo** ở tab khi đủ điều kiện Tái Sinh, Đột Phá hoặc còn điểm Thiên Phú. Code: như P5, cộng nút `_talent` trong `rune_orbit.gd`. Dữ liệu: `RebirthQuote.ok`, `BreakthroughQuote.ok`, `talent.available`.
- **P7. Nút Back của Android** ở Cài đặt, Tái Sinh và Dị Điểm nên về Ấn Đồ trước, chưa thoát game. Code: `scenes/shared/session_dialogs.gd` hàm `_notification` và biến `close_page`, `scenes/shared/main_shell.gd` hàm `_close_talent`. Cần thử trên máy thật.
- **P8. Ví và chỉ số dễ bấm hơn.** Vùng chạm cao 26–30, dưới chuẩn 44 của dự án. Nếu là ngoại lệ đã duyệt thì giữ hình, chỉ nới vùng chạm. Code: `scenes/shared/resource_header.gd`, hai chỗ đặt `custom_minimum_size` là 30 và 26.

## 7. Kiểm tra trước khi mở PR

- Chạy `tests/run_tests.gd` mặc định, `--awakening-ui`, `--transcendence-ui`; `tests/run_gm.gd -- --qa-gm` và `-- --qa-gm --gm-ui`.
- Chạy `tools/validation/check_translations.py`, `tools/validation/check_json.py`, `tools/quality/check_architecture.py`.
- Chụp màn hình đã sửa ở 720×1600, VI và EN. Việc liên quan chiều cao thì thêm 720×1280.
- Ghi rõ mã nào đã làm trong mô tả PR.
