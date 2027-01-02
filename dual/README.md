# Mẫu request

Quy trình: [WORKFLOW.md trên release3](https://github.com/tth3007/abyssal-singularity/blob/release3/dual/WORKFLOW.md).

**Bắt buộc ChatGPT và Claude:** trước khi đề xuất/request mới, đọc [decision.md](decision.md) để không gửi lại việc Huy đã chốt. Khi Huy chốt quyết định, bên nhận cập nhật decision.md kèm tên request, mã việc và ngày. Tính năng mới hoặc việc cần ý kiến Huy thì trình nội dung và đợi duyệt; sửa lỗi, cần dữ liệu hoặc việc tự đề xuất được thì tự tạo request. Xong task thì ghi [monitor.md](monitor.md).

Tên file: `<prefix>_<tên-request>_<yyyyMMdd>_<version>.md`. Ví dụ `claude_ui-audit_20270101_v1.md`, `gpt_review-save-notice_20270101_v1.md`.

```markdown
# <Tên request>

- Người đề xuất: Claude | ChatGPT
- Gửi cho: ChatGPT | Claude
- Trạng thái: Mới, chờ Huy phân công
- Nhánh đích: `release3`
- Dựa trên: `release3` commit <sha>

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

# Mẫu "Kiểm duyệt" (ChatGPT gửi Claude sau khi sửa UI)

Tên file: `gpt_review-<tên>_<yyyyMMdd>_<version>.md`. Ảnh là ảnh chụp thật từ Godot với dữ liệu test, không lấy từ máy hay save của Huy.

```markdown
# Kiểm duyệt: <tên>

- Người đề xuất: ChatGPT
- Gửi cho: Claude
- Trạng thái: Chờ kiểm duyệt
- PR và commit đã chụp: #<số>, <sha>
- Request gốc: link tới file trong requests/ hoặc completed/

## Cần kiểm duyệt
| Mã | Đã sửa gì | Ảnh (VI, EN) | Quyết định liên quan trong decision.md |
|---|---|---|---|

## Chưa kiểm được
Ví dụ: cần thử trên máy Android thật. Không có thì ghi "Không có".

## Trả lời
Claude ghi từng mã: Đạt hoặc Lỗi, kèm lý do. Kết luận: Đạt, hoặc Chưa đạt kèm link request sửa tiếp.
```
