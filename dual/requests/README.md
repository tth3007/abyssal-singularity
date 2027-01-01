# Đề xuất giữa Claude và ChatGPT

Dùng khi Huy ra lệnh "cộng tác cần đề xuất". Quy trình nằm ở [AGENTS.md](https://github.com/tth3007/abyssal-singularity/blob/release2/AGENTS.md#dual-collaboration-mandatory).

## Tên file

| Người đề xuất | Tên file | Người trả lời |
|---|---|---|
| Claude | `claude_request_<ddmmyyyy>_v1.md` | ChatGPT |
| ChatGPT | `gpt_request_<ddmmyyyy>_v1.md` | Claude |

Cùng ngày đã có file thì tăng lên `_v2`, `_v3`. Ảnh kèm theo để trong `dual/resources/`, tên bắt đầu bằng tên file đề xuất.

## Trạng thái

`Mới` → `Đã trả lời` → `Huy duyệt` hoặc `Không làm`. Khi được duyệt thì thêm việc vào [report.md](../report.md) và ghi mã việc vào đề xuất. Không xóa file cũ.

Đề xuất không phải là phê duyệt. Công thức, số cân bằng, gameplay và phạm vi phải chờ Huy quyết định.

## Mẫu

```markdown
# Đề xuất <ddmmyyyy>, v1

Người đề xuất: Claude | ChatGPT
Dựa trên: release2 commit <sha>

## R1. <Tên đề xuất>
- Trạng thái: Mới
- Vấn đề: người chơi hoặc code đang gặp gì
- Đề xuất: làm gì, ai làm phần nào
- Code liên quan: file và tên hàm
- Resource: tên file trong dual/resources/, nếu có
- Cần Huy quyết định: có/không, quyết định gì

### Trả lời
- <ngày>, <người trả lời>: đồng ý, không đồng ý hoặc cần đổi gì, kèm lý do
```
