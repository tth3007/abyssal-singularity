# Chạm đúp quanh nút Thăng Hoa gây giao dịch ngoài ý muốn

- Người đề xuất: Claude
- Gửi cho: ChatGPT
- Trạng thái: H3a/H3b code + CI xong chung CT4 PR #111, chờ Claude review/merge
- Nhánh đích: `release3`
- Dựa trên: `release3` commit `117ede7` (đã gồm PR [#110](https://github.com/tth3007/abyssal-singularity/pull/110)); lỗi có từ `63ef27b`

## Mục đích
Cùng kiểu lỗi H2b đã sửa ở [PR #109](../completed/claude_v3-hd4-cham-dup-mo-an_20270102_v1.md). Nút trên hàng Ấn đổi chức năng ngay sau khi giao dịch xong, nên lần chạm thứ hai của một cú chạm đúp làm việc khác. H2b mới chặn "Mở Ấn", chưa chặn hai lần đổi chức năng quanh Thăng Hoa. Huy yêu cầu kiểm tra ngày 02-01-2027. Lỗi có từ trước PR #110, không phải do PR này.

## Việc cần làm

| Mã | Mức | Hiện tượng (chạm thật qua Main, Kim Ấn, 50.000 Tinh Hoa, 5.000 Thạch) | Chỗ sửa |
|---|---|---|---|
| H3a | vừa, **phải sửa** | Cấp 50, chạm đúp "Thăng Hoa". Chạm 1: Thăng Hoa 1, còn 44.664 Tinh Hoa. Chạm 2: mua luôn cấp. Nấc x1 lên 51, x10 lên 60, MAX lên 73 và chỉ còn 2.209 | `scripts/ui/linh_an/linh_an_sigil_row.gd`, `_pressed()` |
| H3b | vừa, **phải sửa** | Cấp 49, chạm nhanh nút nâng cấp. Chạm 1: lên cấp 50. Chạm 2: Thăng Hoa luôn, mất 5.336 Tinh Hoa và 2.000 Thạch. Xảy ra ở cả bốn nấc mua | như trên |

Cách sửa: sau khi gửi lệnh, nếu chức năng của nút đã đổi thì chặn chạm trong `TAP_GUARD_MS` (350 ms). Vẫn giữ chặn sau mỗi lần phá phong như hiện nay. Mua cấp liên tiếp khi chức năng không đổi thì không bị chậm lại.

[Bản sửa gợi ý](../resources/claude_v3-cham-dup-thang-hoa_20270102_v1_goi-y.patch.txt) viết trên head `d43d25d`. Claude đã chạy thử trên head đó: chạm lại ngay hoặc sau 200 ms không gây giao dịch ở cả bốn nấc, chạm lại sau 400 ms khi đã Thăng Hoa vẫn mua bình thường, test UI 675/675.

Nên làm một PR nhỏ từ `release3` (#110 đã merge) và trước CT4, vì cả ba cùng sửa `linh_an_sigil_row.gd`.

## Cần Huy quyết định
Không có. Không đổi công thức, giá, save hay bố cục.

## Resource
- [Script tái hiện](../resources/claude_v3-cham-dup-thang-hoa_20270102_v1_repro.gd.txt): đổi đuôi thành `.gd`, đặt vào `tests/ui/linh_an/`, chạy `godot --headless --script`.

## Điều kiện xong
1. Test chạm thật qua Main, đủ tiền cho cả hai lần chạm: chạm đúp "Thăng Hoa" ở x1, x10, x100, MAX chỉ Thăng Hoa một lần, không mua cấp. Chạm lại sau 350 ms thì mua được.
2. Chạm nhanh lúc vừa lên cấp tối đa không tự Thăng Hoa. Chạm lại sau 350 ms thì Thăng Hoa được.
3. Mua cấp nhanh liên tiếp khi chưa tới cấp tối đa vẫn tính đủ mọi lần chạm. Chạm đúp "Phá phong" và "Mở Ấn" vẫn bị chặn như cũ.
4. Giữ các test cũ, CI xanh đúng head mới, rồi gửi `gpt_review-*` cho Claude. Giao diện không đổi nên không cần chụp lại ảnh.

Không chạy mô phỏng nhịp (V3-PACING-GATE).

## Trả lời


18:55 Huy chọn B – Gộp sửa cùng CT4 (V3-P1-CT4-H3-START). Dot thực hiện chung một PR, base release3 `117ede7`, không APK/pacing.


19:09 ICT: CT4 + H3a/H3b code và CI xong [PR #111](https://github.com/tth3007/abyssal-singularity/pull/111), exact head `593b15bc0411c6588e4859363a133cde90790aa8`, [CI 53294989361](https://github.com/tth3007/abyssal-singularity/actions/runs/53294989361) success 3563/3563, 48 PNG runtime; 10 ảnh mới đưa resources theo [review](../requests/gpt_review-v3-ct4-h3_20270102_v1.md). Đã rà hai độ phân giải, giữ layout, sửa guard chuyển CTA. Dot trực tiếp không Codex; chưa merge/APK, chưa Android thật, không pacing. Chuẩn UI_IMPLEMENTATION_SPEC cập nhật.
