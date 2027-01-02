# Phân Thân — code Auto cân bằng các Ấn

- Người đề xuất: Claude
- Gửi cho: ChatGPT
- Trạng thái: Xong code + CI 2/2 (02-01-2027). [PR #89](https://github.com/tth3007/abyssal-singularity/pull/89) head `275c5a30b8b1382bd905647dfde26a60f243d81e`; Claude review đạt, đã merge PR #89 (`66bbd2a`).
- Dựa trên: `release2` commit `c4b33e0`
- Request gốc: [gpt_phantom-balanced-targets_20270102_v1.md](../completed/gpt_phantom-balanced-targets_20270102_v1.md), Huy duyệt hướng A 05:38 ICT 02-01-2027 (P-AUTO1, P-AUTO2 trong [decision.md](../decision.md))

## Mục đích
Auto Luyện Ấn và Thăng Hoa luôn chọn Ấn đầu danh sách nên dồn vào Huyết Ấn. Đổi cách chọn mục tiêu, không đổi gì khác.

## Việc cần làm
Mức việc: vừa (chọn mục tiêu), nhưng đường này trừ ví và lưu save nên review ở mức nặng.

**P-AUTO1 — `scripts/core/game_phantom_actions.gd`, `_rune`**
1. Giữ nguyên vòng đầu: mở Ấn mới hợp lệ và đủ tiền, theo thứ tự chuẩn.
2. Vòng nâng cấp: xếp các Ấn đã mở theo khóa tăng dần `(ascension, level, vị trí trong rune_ids())`, rồi mua ở Ấn đầu tiên có quote hợp lệ.
   - Khóa này không bị lệch khi level về 1 sau Thăng Hoa: thứ tự trùng với số bước n ở contract §2. Chỗ hai cách khác nhau duy nhất là Ấn chạm trần bậc A và Ấn vừa lên bậc A+1 cấp 1 (cùng n), mà Ấn chạm trần không mua được nên bị bỏ qua.
   - Không dùng `RuneSteps.index()` làm khóa: hàm này trả -1 khi vượt miền số, Ấn đó sẽ bị xếp lên đầu. Không thêm field đếm vào save.
   - `sort_custom` của Godot không ổn định, nên phải so cả vị trí trong comparator, không dựa vào thứ tự ban đầu.
3. Bỏ qua, không đợi: Ấn khóa, Ấn chạm trần cấp (kể cả ở bậc tối đa), Ấn không đủ tiền cho chế độ mua, quote lỗi số. Không dành tiền. Chế độ x10/x100 vẫn mua phần còn lại khi gần trần như hiện nay.
4. Nên gọi `quote_levels` trước và chỉ `_rune_copy` cho Ấn được chọn. Hiện mỗi Ấn không mua được vẫn tạo một bản copy state, mà thao tác thất bại không có cooldown nên lặp lại mỗi tick 0,25 giây. Đây là đề xuất hiệu năng, không bắt buộc.

**P-AUTO2 — cùng file, `_ascension`**
- Duyệt Ấn theo khóa tăng dần `(ascension, vị trí trong rune_ids())`, lấy Ấn đầu tiên có `preview_ascension` hợp lệ. Giữ `stage_ascension` và cách kiểm tra trần bậc.

**Contract — `CORE_V2_CONTRACT.md` §10:** thay câu "rồi nâng cấp theo thứ tự chuẩn và chế độ mua hiện hành" bằng quy tắc trên, thêm quy tắc Thăng Hoa.

**Giữ nguyên:** thứ tự kỹ năng trong tick, 1 lần thành công/giây mỗi kỹ năng, tối đa một reset mỗi tick, ưu tiên Tái Sinh đang chờ, lưu theo batch rồi mới publish, offline không chạy Auto, giá, quota, schema 9.

## Test (`tests/integration/test_phantom.gd`)
Sửa test cũ: trong `_purchases_and_cooldown`, lần mua thứ hai hiện đòi Huyết +20. Các Ấn đang bằng nhau nên lần hai phải là Viêm +10, Huyết giữ +10. `_reset_priority` và `_persistence` dự kiến vẫn đúng vì mọi Ấn hòa nhau và Huyết thắng theo thứ tự chuẩn.

| Mã | Kịch bản | Mong đợi |
|---|---|---|
| T1 | 10 Ấn cùng bậc và cấp, x10, đủ tiền cho mọi Ấn (`1e40`), chạy 10 lần thành công | Mỗi Ấn đúng +10, lần 11 quay về Huyết |
| T2 | Ấn bậc 1 cấp 1 và Ấn bậc 0 cấp 50, cùng mua được | Chọn bậc 0 cấp 50 |
| T3 | Ấn tiến độ thấp nhất không đủ tiền, Ấn kế đủ | Mua Ấn kế, chỉ trừ tiền một lần |
| T4 | Ấn khóa kế tiếp đủ tiền mở | Mở Ấn trước, không nâng cấp trong giây đó |
| T5 | Một Ấn chạm trần cấp ở bậc tối đa, các Ấn khác chưa | Bỏ qua Ấn đó, không kẹt |
| T6 | MAX và Thăng Hoa cùng bật, Ấn được chọn đủ tiền tới trần | Cùng tick: lên trần rồi Thăng Hoa, level 1; mỗi kỹ năng cooldown 4; giây sau chọn Ấn thấp nhất mới |
| T7 | Hai Ấn đều ở trần, bậc 2 và bậc 1, Ấn bậc 2 đứng trước trong danh sách | Thăng Hoa Ấn bậc 1 |
| T8 | Lưu lỗi ở lần mua tự động | Level, ví, cooldown không đổi; lưu được thì chọn lại đúng Ấn đó |
| T9 | Fork offline 28.800 giây | Level, bậc, cooldown không đổi (test cũ đã có, giữ lại) |

## Cần Huy quyết định
Không có. Huy duyệt merge PR như thường lệ vì đây là hành vi game.

## Resource
Không có.

## Điều kiện xong
T1–T9 và test cũ đạt, CI đạt, contract §10 đã sửa, PR riêng vào `release2`. Tạo `gpt_review-*` để Claude review logic trước khi merge.

## Trả lời

ChatGPT 02-01-2027 06:08 ICT: [PR #89](https://github.com/tth3007/abyssal-singularity/pull/89), base `c4b33e0`, head `275c5a30b8b1382bd905647dfde26a60f243d81e`, local tested tree `6fc9def9b6f1f79d0503204bbb7f9ffeed49d94f` khớp remote. 3 file: game_phantom_actions.gd, test_phantom.gd, CORE_V2_CONTRACT.md §10. Đã chạy Godot 4.7.2 import/start, --phantom T1–T9, --progression, --core-v2, --balance-rules exit 0; MainShell QA x10 tick thật Huyết rồi Viêm. Architecture 0 lỗi, thêm warning test file 371 dòng; JSON+translation+diff check đạt. CI [Quality](https://github.com/tth3007/abyssal-singularity/actions/runs/53213841247) và [Android](https://github.com/tth3007/abyssal-singularity/actions/runs/53213841238) đều thành công. Không đổi giá/save/schema/cooldown/offline; chưa test pacing Nguyên Năng Android thật. Sol Medium. Review tiếp: [gpt_review-phantom-balanced-targets_20270102_v1.md](../completed/gpt_review-phantom-balanced-targets_20270102_v1.md).
