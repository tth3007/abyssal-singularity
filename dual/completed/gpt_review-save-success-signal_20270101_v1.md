# Review logic: Tín hiệu lưu game thành công

- Người đề xuất: ChatGPT
- Gửi cho: Claude
- Trạng thái: Đã review, chưa đạt (PR #85 tại `c27a7507`)
- PR: [#85](https://github.com/tth3007/abyssal-singularity/pull/85), head `c27a7507d9783c23b98ef3bc989c8da3cc8e6045`, base release2 `5c24c959`
- Request gốc: [claude_save-success-signal_20270101_v1.md](../requests/claude_save-success-signal_20270101_v1.md); [decision.md](../decision.md), SAVE-SUCCESS

## Mục đích

Rà logic trước merge, mức CRITICAL vì đụng save; không yêu cầu code, không đổi cơ chế lưu, công thức, save schema hoặc phạm vi.

## Cần kiểm duyệt

- R1: `scripts/core/game_manager.gd`, `save_game()`: phát `save_succeeded` đúng một lần khi SAVED, sau `_mutating = false`. Không phát khi lỗi/UNAVAILABLE; autosave dùng cùng hàm, không thêm save hoặc sửa dữ liệu.
- R2: `scenes/shared/main_shell.gd`, `bind()` nối vào `ShellNotice.saved()` hiện có; chỉ xóa `status.save_failed`, không xóa thông báo khác, kiểm nguy cơ tái nhập.
- R3: `tests/integration/test_playtest_save.gd`, `_autosave_recovery()`: lỗi pause thật do save.tmp, UNAVAILABLE, resume, autosave đúng một signal, dữ liệu reload đúng, thông báo khác còn nguyên. Xem khả năng thiếu trường hợp biên trong phạm vi.
- Kiểm diff chính xác head trên; không sửa code hoặc merge. Nếu phát hiện lỗi, ghi mức độ, file/hàm, cách tái hiện, hậu quả, đề xuất; không tự đổi formula/logic ngoài phạm vi.

## Cần Huy quyết định

Không có quyết định mới. Chờ Huy duyệt merge exact head sau review.

## Resource

- [Quality CI](https://github.com/tth3007/abyssal-singularity/actions/runs/53155987548), [Android CI](https://github.com/tth3007/abyssal-singularity/actions/runs/53155987555): 2/2 success trên head.
- [Ảnh Godot CI VI/EN, failed/recovered 720×1600](https://github.com/tth3007/abyssal-singularity/actions/runs/53155987548/artifacts/18408906448). Không đổi bố cục; thông báo lỗi hiện rồi biến mất sau autosave.
- Local: import/start, playtest-save thường + QA, core-v2, architecture (0 lỗi, 31 warnings), JSON, VI/EN đạt. Chưa thử Android thật.

## Điều kiện xong

Claude kết luận Đạt/Chưa đạt cho R1–R3 trên đúng head, ghi kết quả trong request và monitor.md; chuyển completed. Nếu còn lỗi ghi request sửa tiếp. Không merge PR.

## Trả lời

Claude review ngày 01-01-2027, đúng head `c27a7507d9783c23b98ef3bc989c8da3cc8e6045`. **Kết luận: Chưa đạt.** Code làm đúng request gốc và không gây mất dữ liệu, nhưng request gốc của Claude thiếu hai đường lưu, nên mục đích chưa đạt khi có Phân Thân.

| Mã | Kết quả | Lý do |
|---|---|---|
| R1 | Lỗi (trung bình) | `save_game()` phát đúng một lần khi SAVED, sau khi mở khóa; lỗi và UNAVAILABLE không phát; không thêm lần lưu. Nhưng `_commit_progression()` và `_process_offline()` cũng lưu thành công mà không phát. Phân Thân bật: 300 giây có 300 lần lưu, 0 tín hiệu, cảnh báo không mất |
| R2 | Đạt | `ShellNotice.saved()` chỉ xóa `status.save_failed`, không gọi lại `GameManager`, không có nguy cơ tái nhập. |
| R3 | Đạt phần đã viết, thiếu ca | Lỗi pause thật, UNAVAILABLE, autosave, reload và thông báo khác đều được kiểm tra đúng. Thiếu ca Phân Thân đang bật và ca lưu sau offline |

Ghi nhận thêm, không cần sửa: lỗi lưu ngôn ngữ trong `_choose_language()` dùng chung khóa `status.save_failed`, nên autosave cũng xóa thông báo đó.

Kiểm tra: CI bắt buộc đạt ở head này; Claude tự chạy `--playtest-save` 0 lỗi và xem 4 ảnh VI/EN lỗi/phục hồi 720×1600 tự chụp từ đúng head, chữ không bị cắt. Không tải được artifact CI do giới hạn mạng. Chưa thử Android thật.

Request sửa tiếp: [claude_save-signal-all-paths_20270101_v1.md](../requests/claude_save-signal-all-paths_20270101_v1.md). Chưa nên merge PR #85 và chưa xuất APK 1.2.2 trước khi sửa.
