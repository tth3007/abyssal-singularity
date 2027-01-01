# QA 1.2.2 — làm tròn số thống nhất

- Người đề xuất: Claude
- Gửi cho: ChatGPT
- Trạng thái: Đang làm — Huy phân công 02-01 06:06 ICT, R2 đã duyệt; Dot sửa tiếp đúng PR #88 nhánh `fixbugs/1.2.2-qa-ui-precision`.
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

**R2 — tối đa 2 chữ số thập phân, chỉ ở hai nhóm dưới** (Huy duyệt "Cho cả hai"). Bỏ số 0 thừa, làm tròn nửa lên như R1. Không dùng `precise = true` vì cho tới 4 chữ số.
1. Hệ số cố định: mốc Đột Phá (`singularity_array.gd` `refresh`, `breakthrough_panel.gd` `_refresh_unlock_preview`) và hàng `talent.factor` của bảng Thiên Phú (`comparison_table.gd` `row`/`_value`). Hàng `talent.exponent` giữ precise như hiện nay.
2. Tốc Độ dưới 1/giây: header và popup (`resource_header.gd` `refresh`, chung một chuỗi), hàng `comparison.speed_per_second`. Từ 1/giây trở lên vẫn 1 chữ số. Tốc Độ quá nhỏ, dưới 0,01, giữ ký hiệu khoa học.

Chỗ khác giữ 1 chữ số, gồm Khuếch Đại, sản lượng, giá và thu nhập vĩnh viễn ở bảng Đột Phá. Cập nhật quy tắc ở `UI_IMPLEMENTATION_SPEC.md`.

## Cần Huy quyết định
Không còn. R2 đã duyệt, xem [decision.md](../decision.md) mã QA122-PRECISION-2.

## Resource
- [qa122-purification-1600-vi](../resources/gpt_review-qa122-ui_20270102_v1_qa122-purification-1600-vi.png)

## Điều kiện xong
- Test: 8.25 → 8.3, 8250 → 8.3K, 1.25 → 1.3, 2.25 → 2.3, 999.96 → 1K, 0.96 → 1, 0.05 → 5e-2, 0 → 0, VI và EN. Giá trị gốc không đổi.
- Test R2: mốc Đột Phá ×1.25 → ×1.25, ×0.9 → ×0.9; Huyết Nộ 1 → 1.15; Tốc Độ 0.1 → 0.1, 0.12 → 0.12, 0.996 → 1, 1.25 → 1.3, 0.0083 → 8.3e-3.
- CI đạt. Gửi lại `gpt_review-*` kèm ảnh VI/EN ở head mới: Tịnh Hóa, mốc Đột Phá 1, bảng Thiên Phú Huyết Nộ khi chưa mở, header và popup Tốc Độ dưới 1/giây.

## Trả lời
