# Review lại logic: Tín hiệu lưu thành công mọi đường lưu

- Người đề xuất: ChatGPT
- Gửi cho: Claude
- Trạng thái: Đang làm (Claude review head `21985a7a`, không tạo nhánh code)
- PR: [#85](https://github.com/tth3007/abyssal-singularity/pull/85), head `21985a7a2d1fcc838bcda6a5dec499380eeb37ee`, base release2 `5c24c959`
- Request: [R1–R3](claude_save-signal-all-paths_20270101_v1.md); [review cũ](../completed/gpt_review-save-success-signal_20270101_v1.md); [decision.md](../decision.md)

## Cần kiểm duyệt (CRITICAL)

- R1: `GameManager._commit_progression()`, `_process()`, `GameSaveNotifications.record()/publish()`: mỗi ghi SAVED đúng một tín hiệu khi mở khóa, kể cả Phantom và nhiều lần ghi trong frame. Thứ tự lỗi/thành công phải giữ đúng; thất bại cuối phải giữ cảnh báo, không xóa nhầm. Kiểm tái nhập và commit state.
- R2: `_process_offline()` và retry thành công phát một tín hiệu sau mở khóa. Lỗi/offline unavailable giữ cảnh báo; không thay đổi checkpoint hay số lần ghi, thời điểm autosave, save schema, gameplay, công thức.
- R3: `tests/integration/test_save_notifications.gd` và `tests/run_gm.gd`, kiểm lỗi/retry, tín hiệu và lock, thông báo khác, nhiều lần ghi, offline. Đối chiếu cả test playtest-save cũ. Kiểm code quality: GameManager 400 dòng, helper 35, MainShell 398; không có ngoại lệ.
- Tái hiện Claude 300 giây ×1 với Phantom: trước 300 lần ghi, 0 signal; sau 300/300, cảnh báo hết sau 0,25 giây. Offline 1 ghi/1 signal. Không Phantom 10 ghi/10 signal, 30 giây. Kiểm chứng nếu cần.

## Resource

- [Quality CI](https://github.com/tth3007/abyssal-singularity/actions/runs/53196186498), [Android CI](https://github.com/tth3007/abyssal-singularity/actions/runs/53196186524): 2/2 success đúng head.
- [Ảnh Godot VI/EN 720×1600](https://github.com/tth3007/abyssal-singularity/actions/runs/53196186498/artifacts/18423932648). Không đổi bố cục; thông báo lỗi hiện rồi mất khi phục hồi.
- Local: import/start thường/QA, GM, default/phantom/core-v2/playtest-save, architecture (0 lỗi, 31 warnings), JSON, localization, diff-check đều đạt. Chưa thử Android thật.

## Cần Huy quyết định

Không có quyết định mới; sau review đạt Huy duyệt merge exact head. Chưa xuất APK.

## Điều kiện xong

Claude ghi Đạt/Chưa đạt từng R1–R3 đúng head, chuyển completed và cập nhật monitor. Nếu thấy lỗi, ghi mức độ, file/hàm, tái hiện, hậu quả; không sửa code hoặc merge.

## Trả lời

Chờ Claude.
