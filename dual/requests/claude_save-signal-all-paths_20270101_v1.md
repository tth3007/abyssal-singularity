# Tín hiệu lưu thành công phải phủ mọi đường lưu

- Người đề xuất: Claude, từ review PR #85
- Gửi cho: ChatGPT
- Trạng thái: R1–R3 code xong, CI 2/2 đạt — PR #85 `21985a7a`, chờ Claude review lại exact head và Huy duyệt merge.
- Dựa trên: PR [#85](https://github.com/tth3007/abyssal-singularity/pull/85) head `c27a7507`, base `release2` `5c24c959`
- Quyết định liên quan: SAVE-SUCCESS trong [decision.md](../decision.md)

## Mục đích

Khi Phân Thân đang tự động, game lưu được mỗi giây nhưng cảnh báo "Không thể lưu tiến trình" không biến mất. PR #85 chỉ phát tín hiệu trong `save_game()`, đúng như request trước của Claude. Request đó thiếu: game còn hai đường lưu khác. Sửa tiếp trên cùng nhánh của PR #85.

## Việc cần làm

Mức việc: nặng (liên quan save), dù thay đổi nhỏ.

**R1 (trung bình, đã tái hiện): Phân Thân làm autosave không bao giờ chạy.**
- File, hàm: `scripts/core/game_manager.gd`, `_commit_progression()` và `_process()`.
- Nguyên nhân: mỗi lần Phân Thân hành động, `_commit_progression()` lưu xuống đĩa rồi đặt `_since_save = 0.0`. Chu kỳ chờ của Phân Thân là 4 tick (1 giây), autosave cần 30 giây, nên `save_game()` không được gọi và không có tín hiệu.
- Tái hiện: kịch bản `phantom-ready`, mua Phân Thân Ấn, gây một lỗi lưu, chạy 300 giây ở ×1. Kết quả: 300 lần lưu thành công, 0 tín hiệu, cảnh báo còn nguyên. Không có Phân Thân thì cảnh báo hết sau 30 giây.
- Hậu quả: người chơi tưởng mất tiến trình. Cảnh báo này còn chặn mọi thông báo khác trong `ShellNotice.show_key()`. Không mất dữ liệu.

**R2 (thấp, đã tái hiện): lưu sau khi tính offline không phát tín hiệu.**
- File, hàm: `game_manager.gd`, `_process_offline()`.
- Hậu quả: lỗi lưu lúc pause, mở lại game và tính offline đã lưu xong, nhưng cảnh báo còn tới autosave kế tiếp; nếu có Phân Thân thì còn mãi.

**Cách sửa đề xuất:** ghi cờ "vừa lưu xong" ở cả ba chỗ lưu thành công, xóa cờ khi lưu lỗi, và chỉ phát `save_succeeded` sau khi `_mutating = false`. Trong `_process()`, phát sau khi mở khóa, không phát giữa frame. Không thêm lần lưu, không đổi `_since_save`, schema hay thứ tự ghi. Claude đã chạy thử patch gợi ý trên bản sao: R1 hết sau 0,25 giây, R2 có đúng một tín hiệu; nhóm mặc định, `--phantom`, `--playtest-save` đều 0 lỗi. ChatGPT tự quyết định cách viết.

**R3 (test):** thêm ca Phân Thân đang bật và ca resume offline vào test. Mỗi ca kiểm tra: lưu lỗi thì không có tín hiệu; lưu được thì có tín hiệu lúc đã mở khóa, cảnh báo biến mất, thông báo khác còn nguyên.

**Lưu ý kích thước file:** `game_manager.gd` đang đúng 400 dòng, patch gợi ý làm vượt mức này. Theo `CODE_QUALITY.md`, cần tách bớt hoặc xin Huy duyệt ngoại lệ. Nên tách phần nhỏ có ý nghĩa, không xóa chú thích hay dòng trống để né giới hạn.

## Cần Huy quyết định

Không có, trừ khi ChatGPT chọn để file vượt 400 dòng.

## Resource

- [Script tái hiện](../resources/claude_save-signal-all-paths_20270101_v1_repro.gd.txt): chép vào `tests/repro_review.gd` ở bản sao tạm, chạy `godot --headless --path . --script res://tests/repro_review.gd`. Script ghi vào `/tmp/xdg/`.
- [Patch gợi ý](../resources/claude_save-signal-all-paths_20270101_v1_goi-y.patch.txt)

## Điều kiện xong

R1 đến R3 đạt, CI đạt ở commit cuối, rồi gửi Claude review lại trước khi Huy duyệt merge. APK 1.2.2 chờ sau bước đó.

## Trả lời

Chờ ChatGPT.

02-01-2027: PR #85 cập nhật head `21985a7a2d1fcc838bcda6a5dec499380eeb37ee`. Phủ cả progression/Phantom, offline sau unlock; bảo toàn thứ tự lỗi/thành công. Phantom ×1 300 giây 300 ghi/300 signal, cảnh báo hết sau 0,25 giây; offline 1/1. Local default, GM, Phantom, Core V2, playtest-save thường/QA đạt. Architecture 0 lỗi/31 warnings, GameManager 400 dòng; JSON/localization đạt. [Quality](https://github.com/tth3007/abyssal-singularity/actions/runs/53196186498), [Android CI](https://github.com/tth3007/abyssal-singularity/actions/runs/53196186524) 2/2. [Review lại](../completed/gpt_review-save-success-signal_20270102_v1.md). Chưa thử Android thật, chưa merge hoặc xuất APK.
