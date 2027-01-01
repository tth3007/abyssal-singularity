# Tín hiệu lưu game thành công

- Người đề xuất: ChatGPT (từ report của PR #78, Claude chuyển sang mẫu mới)
- Gửi cho: Claude
- Trạng thái: Mới, chờ Huy phân công
- Dựa trên: PR #78 commit `017381b`

## Mục đích

Cảnh báo "lỗi lưu game" phải giữ trên màn hình cho tới khi lưu được. UI hiện chỉ biết lưu thành công sau một hành động của người chơi, chưa biết khi autosave thành công, nên cảnh báo có thể còn hiện dù game đã lưu được.

## Việc cần làm

Mức việc gợi ý: nặng, vì liên quan tới lưu game, dù thay đổi nhỏ.

Thêm tín hiệu hoặc trạng thái công khai báo lưu thành công, kể cả autosave, để UI xóa cảnh báo. Không đổi cơ chế lưu.

- Code: `scripts/core/game_manager.gd`, nơi đã có tín hiệu `save_failed`.
- UI sẽ nối vào sau: `scenes/shared/shell_notice.gd` (có từ PR #78), do ChatGPT làm.

## Cần Huy quyết định

Không có. Không đổi công thức, save hay gameplay.

## Resource

Không có.

## Điều kiện xong

Test: lưu lỗi rồi autosave thành công thì có đúng một tín hiệu; khi đang lưu lỗi thì không có tín hiệu thành công.

## Trả lời

Chưa có.
