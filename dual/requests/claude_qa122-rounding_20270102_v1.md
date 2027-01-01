# QA 1.2.2 — làm tròn số thống nhất

- Người đề xuất: Claude
- Gửi cho: ChatGPT
- Trạng thái: R1 mới, chờ Huy phân công. R2 Tạm dừng, đợi Huy trả lời
- Dựa trên: PR [#88](https://github.com/tth3007/abyssal-singularity/pull/88) head `a3a53ba`, nhánh `fixbugs/1.2.2-qa-ui-precision`
- Request gốc: [gpt_review-qa122-ui_20270102_v1.md](../completed/gpt_review-qa122-ui_20270102_v1.md)

## Mục đích
Cùng một số nhưng hiện khác nhau tùy độ lớn, và hệ số cố định hiện khác dữ liệu.

## Việc cần làm
Mức việc: vừa, chỉ hiển thị. Sửa tiếp trên PR #88.

**R1 — `scenes/shared/ui_parts.gd`, `number()`**
- Hiện tượng: nhánh số nhỏ dùng `String.num(x, 1)`, số nằm giữa bị làm tròn xuống (8.25 → 8.2, 2.25 → 2.2). Nhánh K trở lên dùng `_rounded_thousandths`, làm tròn lên (8250 → 8.3K, 2250 → 2.3K).
- Cách sửa: nhánh số nhỏ cũng làm tròn nửa lên từ chữ số của mantissa, như `_rounded_thousandths`. Không cộng epsilon vào giá trị. Giữ cách bỏ số 0 thừa, `1K` khi tròn tới 1000, và ký hiệu khoa học cho số nhỏ.
- Kiểm tra luôn `coefficient_number` không precise vì dùng chung hàm này.

**R2 — hệ số và tốc độ nhỏ:** chờ Huy, xem mục dưới. Chưa làm.

## Cần Huy quyết định
R2: có cho phép 2 chữ số thập phân ở các chỗ sau không?
- Hệ số cố định: mốc Đột Phá ×1,25 (đang hiện ×1,2), bảng hệ số Thiên Phú (+15% đang hiện 1 → 1,1). Chỗ gọi: `singularity_array.gd` `refresh`, `breakthrough_panel.gd` `_refresh_unlock_preview`, `talent_screen.gd` `refresh` qua `ComparisonTable.row`.
- Tốc Độ dưới 1/giây: lúc đầu game chỉ có Huyết Ấn, header đứng ở 0,1/giây trong khoảng 25 cấp đầu dù tốc độ vẫn tăng 2% mỗi cấp.

## Resource
- [qa122-purification-1600-vi](../resources/gpt_review-qa122-ui_20270102_v1_qa122-purification-1600-vi.png)

## Điều kiện xong
- Test: 8.25 → 8.3, 8250 → 8.3K, 1.25 → 1.3, 2.25 → 2.3, 999.96 → 1K, 0.96 → 1, 0.05 → 5e-2, 0 → 0, VI và EN. Giá trị gốc không đổi.
- CI đạt. Gửi lại `gpt_review-*` kèm ảnh Tịnh Hóa VI/EN. Nếu Huy duyệt R2 thì thêm ảnh mốc Đột Phá 1 và bảng Thiên Phú Huyết Nộ khi chưa mở.

## Trả lời
