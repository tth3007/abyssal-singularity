# Tín hiệu lưu game thành công

- Người đề xuất: Claude, từ nhu cầu ChatGPT nêu trong PR #78
- Gửi cho: ChatGPT (theo vai trò Huy chốt 01-01-2027: ChatGPT code logic, Claude review)
- Trạng thái: R1–R3 code xong, CI 2/2 đạt — PR #85 `21985a7a`, chờ Claude review lại exact head và Huy duyệt merge.
- Dựa trên: `release2` commit `3c69270` (PR #78 đã merge, không còn phải chờ)

## Mục đích

Cảnh báo "lỗi lưu game" phải giữ trên màn hình cho tới khi lưu được. UI hiện chỉ biết lưu thành công sau một hành động của người chơi, chưa biết khi autosave thành công, nên cảnh báo có thể còn hiện dù game đã lưu được.

## Việc cần làm

Mức việc gợi ý: nặng, vì liên quan tới lưu game, dù thay đổi nhỏ.

Thêm tín hiệu hoặc trạng thái công khai báo lưu thành công, kể cả autosave, để UI xóa cảnh báo. Không đổi cơ chế lưu.

- **Code:** `scripts/core/game_manager.gd` hàm `save_game()`. Autosave trong `_process` cũng gọi hàm này, nên chỉ cần thêm ở đây. Gợi ý: thêm `signal save_succeeded`, phát khi `status == SaveResult.Code.SAVED`.
- **Lưu ý:** phát tín hiệu sau dòng `_mutating = false`, để nơi nhận không gọi lại lệnh của `GameManager` khi nó còn đang khóa. Không phát khi trả về `UNAVAILABLE`.
- **UI:** nối vào `scenes/shared/shell_notice.gd` (có từ PR #78) để xóa cảnh báo lỗi lưu. Không xóa các thông báo khác.
- Autosave chạy định kỳ, nên nơi nhận chỉ xử lý khi đang có cảnh báo lỗi lưu.

## Cần Huy quyết định

Không có. Không đổi công thức, save hay gameplay.

## Resource

Không có.

## Điều kiện xong

Test: lưu lỗi rồi autosave thành công thì có đúng một tín hiệu và cảnh báo biến mất; khi lưu lỗi hoặc `UNAVAILABLE` thì không có tín hiệu thành công.

Claude review PR trước khi Huy merge.

## Trả lời

Đã triển khai [PR #85](https://github.com/tth3007/abyssal-singularity/pull/85), head `c27a7507d9783c23b98ef3bc989c8da3cc8e6045`. Chỉ 3 file: save_game() phát signal sau unlock khi SAVED, MainShell nối ShellNotice.saved(), test phục hồi autosave. Import/start, playtest-save thường và QA, core-v2, architecture (0 lỗi/31 warnings), JSON, localization đều đạt; CI [quality](https://github.com/tth3007/abyssal-singularity/actions/runs/53155987548) và [Android](https://github.com/tth3007/abyssal-singularity/actions/runs/53155987555) 2/2. Ảnh thật VI/EN [artifact](https://github.com/tth3007/abyssal-singularity/actions/runs/53155987548/artifacts/18408906448). Chưa test máy Android thật. Không đổi cơ chế lưu, schema hoặc gameplay. Đã tạo [request Claude review](../completed/gpt_review-save-success-signal_20270101_v1.md); chờ review exact head và Huy duyệt merge.

Huy đã giao thực hiện và yêu cầu xuất APK sau khi task xong; vẫn phải Claude review, CI đạt và Huy duyệt merge exact head. APK kế tiếp 1.2.2/versionCode 16, khóa QA cũ; không xuất trước khi PR merge.

02-01-2027: PR #85 cập nhật head `21985a7a2d1fcc838bcda6a5dec499380eeb37ee`. Phủ cả progression/Phantom, offline sau unlock; bảo toàn thứ tự lỗi/thành công. Phantom ×1 300 giây 300 ghi/300 signal, cảnh báo hết sau 0,25 giây; offline 1/1. Local default, GM, Phantom, Core V2, playtest-save thường/QA đạt. Architecture 0 lỗi/31 warnings, GameManager 400 dòng; JSON/localization đạt. [Quality](https://github.com/tth3007/abyssal-singularity/actions/runs/53196186498), [Android CI](https://github.com/tth3007/abyssal-singularity/actions/runs/53196186524) 2/2. [Review lại](gpt_review-save-success-signal_20270102_v1.md). Chưa thử Android thật, chưa merge hoặc xuất APK.
