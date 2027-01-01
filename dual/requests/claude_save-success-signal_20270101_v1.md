# Tín hiệu lưu game thành công

- Người đề xuất: Claude, từ nhu cầu ChatGPT nêu trong PR #78
- Gửi cho: ChatGPT (theo vai trò Huy chốt 01-01-2027: ChatGPT code logic, Claude review)
- Trạng thái: Đang làm — Huy giao 21:56 ngày 01-01-2027; nhánh fixbugs/1.2.1-save-success-signal. CRITICAL, GPT-6.3 Astra High (Codex).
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

Chưa có.

Huy đã giao thực hiện và yêu cầu xuất APK sau khi task xong; vẫn phải Claude review, CI đạt và Huy duyệt merge exact head. APK kế tiếp 1.2.2/versionCode 16, khóa QA cũ; không xuất trước khi PR merge.
