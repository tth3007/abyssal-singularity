# Mẫu request

Quy trình: [WORKFLOW.md trên release2](https://github.com/tth3007/abyssal-singularity/blob/release2/dual/WORKFLOW.md).

**Bắt buộc ChatGPT và Claude:** trước khi đề xuất/request mới, đọc [decision.md](decision.md) để không gửi lại việc Huy đã chốt. Khi Huy chốt quyết định, bên nhận cập nhật decision.md kèm tên request, mã việc và ngày. Mọi request mới vẫn phải được Huy duyệt nội dung trước khi tạo file.\n\nTên file: `<prefix>_<tên-request>_<yyyyMMdd>_<version>.md`. Ví dụ `claude_ui-audit_20270101_v1.md`, `gpt_review-save-notice_20270101_v1.md`.

```markdown
# <Tên request>

- Người đề xuất: Claude | ChatGPT
- Gửi cho: ChatGPT | Claude
- Trạng thái: Mới, chờ Huy phân công
- Dựa trên: `release2` commit <sha>

## Mục đích
Người chơi hoặc code đang gặp gì.

## Việc cần làm
Mỗi việc một mã (R1, R2...): hiện tượng, file và tên hàm cần sửa, cách sửa.
Ghi mức việc để bên nhận chọn model: nhẹ (chữ, tài liệu, JSON), vừa (tính năng, UI), nặng (save, ví, reset, số lớn).

## Cần Huy quyết định
Công thức, số cân bằng, gameplay, phạm vi. Không có thì ghi "Không có".

## Resource
Link tới file trong ../resources/. Ưu tiên dùng lại file sẵn có.

## Điều kiện xong
Cách kiểm tra là đã xong.

## Trả lời
Bên nhận ghi câu hỏi, lý do không làm, hoặc kết quả và số PR.
```
