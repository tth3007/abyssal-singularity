# Giảm cỡ chữ màn chính Ấn Đồ

- Người đề xuất: Claude (Huy phản hồi 02-01-2027: "Phần UI chính chữ còn to")
- Gửi cho: ChatGPT
- Trạng thái: Hoàn thành code và CI — PR #94, chờ Claude kiểm duyệt
- Dựa trên: `release2` commit `70652d0`

## Mục đích
Chữ trên màn chính còn to. Canvas logic luôn rộng 320, nên trên máy thật rộng khoảng 411 dp chữ bị phóng thêm khoảng 1,28 lần: số dư 15 trong code hiện ra cỡ khoảng 19 dp. Trong danh sách Ấn, giá ngắn cỡ 11 nhưng giá dài tự thu còn 9, nên các nút cạnh nhau lệch cỡ rõ.

## Việc cần làm
Mức việc: nhẹ đến vừa, chỉ đổi cỡ chữ. Giữ nguyên bố cục, khung, chiều cao hàng, icon, vùng chạm, formatter và nội dung số.

| Mã | Chỗ trên màn | Hiện tại | Đề xuất |
|---|---|---|---|
| R1 | Header: số dư Tinh Hoa, Nguyên Năng, Hồn Thạch, Dị Chất | 15 (màn thấp 14) | 13 (màn thấp 12) |
| R1 | Header: dòng xanh thu nhập Tinh Hoa, Nguyên Năng | 12 | 11 |
| R1 | Header: Khuếch Đại, Lũy Thừa, Tốc Độ | 12 (màn thấp 11) | 11 (màn thấp 10) |
| R2 | Danh sách Ấn: tên, cấp, Thăng Hoa, sản lượng, giá và chữ trên nút | 11 | 10 |
| R3 | Tiêu đề "Ấn Đồ (10/10)" | 13 | 12 |

Giữ nguyên: nút x1/x10/x100/MAX (10), tốc độ Dị Chất sau Hợp Nhất (10).

**R1 — `scenes/shared/resource_header.gd`**
- Hằng `AMOUNT_SIZE` 15 → 13, `SECONDARY_SIZE` 12 → 11.
- `_fit_amounts`: cỡ màn thấp 14 → 12.
- `_fit_stat`: `preferred` 11/12 → 10/11, giữ mức tối thiểu 9.
- `_value` phân nhánh bằng `font_size == AMOUNT_SIZE`, nên hai hằng phải luôn khác nhau.
- Header dùng chung cho các tab nên Tái Sinh và Dị Điểm cũng đổi theo. Đây là chủ ý.

**R2 — `scripts/features/rune/ui/rune_overview_row.gd`**
- `build`, `refresh`, `_fit_income`: các cỡ 11 → 10 (cả `label`, `fit_text` và callback `resized`).
- `_fit_income` và `_fit_action`: truyền `preferred = 10` vào `PriceDisplay.fit_amount_label` và `PriceDisplay.fit`. **Không đổi mặc định 11 trong `price_display.gd`**, vì màn khác có thể đang dùng.
- `_fit_action`, nhánh chữ (Thăng Hoa, tối đa): đổi 11 → 10 ở cả phép đo `width`, phép nhân và `clampi`.

**R3 — `scripts/features/rune/ui/rune_screen.gd`**
- `_build_controls` và `refresh`: `_orbit_title` 13 → 12, gồm cả callback `resized`.

**R4 — `UI_IMPLEMENTATION_SPEC.md`**
- Sửa câu "amount type 15 px (14 short)" ở mục Header concept A thành 13 (12 màn thấp), và ghi cỡ mới của R1–R3.

Không hạ danh sách dưới 10: đây là mức tối thiểu của `TextFit`. Giá dài vẫn được tự thu như hiện nay.

## Cần Huy quyết định
Không có. Nếu Huy muốn nhỏ hơn hoặc to hơn bảng trên thì chỉ đổi số trong bảng.

## Resource
- [Trước và sau, VI, 720×1600](../resources/claude_main-ui-font-size_20270102_v1_truoc-sau-vi.jpg): trái là `70652d0`, phải là bản chạy thử cục bộ với R1–R3 trong Godot 4.7.2, dữ liệu test. Bản thử này không được push.

Kết quả chạy thử: VI 720×1600 và 720×1280, EN 720×1600, không phát hiện chữ bị cắt. Giá dài như `635,2Qa` vẫn ở cỡ 9 nhưng chỉ còn lệch 1 so với giá ngắn (trước lệch 2). Claude chưa chạy bộ test với thay đổi này.

## Điều kiện xong
- Cỡ chữ đúng bảng, không chữ nào bị cắt ở VI/EN, 720×1600 và 720×1280, kể cả số cực trị (`test_extreme_ui.gd`).
- Hàng danh sách vẫn cao 44, vùng chạm nút mua vẫn 44, khung header không đổi kích thước.
- CI đạt. Gửi `gpt_review-*` kèm ảnh VI/EN ở hai kích thước: Ấn Đồ lúc mới chơi, sau khi mở Tịnh Hóa có giá dài, và một ảnh Tái Sinh để kiểm header chung.

## Trả lời

ChatGPT hoàn thành R1–R4 tại [PR #94](https://github.com/tth3007/abyssal-singularity/pull/94), head `ca274373bc3915f5c2b78bc545c810a80a82360d`. Local Godot import/start/UI-only/GM UI đều exit 0, 0 failures; CI quality và Android xanh 2/2. Không đổi gameplay/save/formatter; chưa APK. 12 ảnh CI và kiểm duyệt: [gpt_review-main-ui-font-size_20270102_v1.md](../requests/gpt_review-main-ui-font-size_20270102_v1.md).
