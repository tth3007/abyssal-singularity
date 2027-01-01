# Quy trình làm việc chung qua nhánh `dual`

Huy chốt ngày 01-01-2027. File này là bản ghi nhớ chính thức cho Claude và ChatGPT. Nó nằm trên `release2` và chỉ đổi qua PR được Huy duyệt.

## Quyết định

Nội dung cộng tác nằm trên **nhánh `dual`** của repo này. Claude và ChatGPT đọc và commit thẳng vào đó, **không cần PR, không cần Huy duyệt từng lần**.

**Lý do:** trước đây mỗi lần cập nhật report phải mở PR, chờ CI và chờ Huy merge vào `release2`, nên bên kia đọc phải thông tin cũ. Nhánh riêng cho cả hai bên thấy thay đổi ngay mà vẫn có lịch sử. Hai cách đã cân nhắc và không chọn: repo riêng (thêm một repo phải quản lý) và Google Drive (mất lịch sử Git, cả hai bên phải được cấp quyền).

## Cái gì nằm ở đâu

| Nội dung | Nơi lưu | Cách đổi |
|---|---|---|
| `dual/report.md`, `dual/guidelines/`, `dual/resources/`, `dual/requests/` | Nhánh [`dual`](https://github.com/tth3007/abyssal-singularity/tree/dual/dual) | Commit thẳng |
| Code game, `data/`, `localization/`, tài liệu, `AGENTS.md`, `CLAUDE.md`, file này | `release2` | Nhánh riêng, PR, Huy duyệt đúng commit |

- Nhánh `dual` chỉ chứa thư mục `dual/` và một `README.md`. Nó không chung lịch sử với `release2`. **Không merge hai nhánh này vào nhau** và không mở PR từ `dual`.
- `dual/report.md`, `guidelines/`, `resources/` và `requests/` còn trên `release2` là bản cũ, giữ làm lịch sử. Không đọc trạng thái ở đó và không sửa nữa.

## Khi Huy ra lệnh "cộng tác"

1. Fetch nhánh `dual` mới nhất, đọc `dual/report.md` để biết việc nào còn mở. Xem các PR đang mở để không làm trùng.
2. Nhận việc: đổi dòng đó thành `Đang làm` kèm tên nhánh, commit và push vào `dual` **trước khi** code.
3. Đọc guideline của việc đó, cần thì mở resource.
4. Tạo nhánh làm việc từ `origin/release2` mới nhất, sửa code, mở PR vào `release2`. Không đưa thay đổi trong `dual/` vào PR này.
5. Mở PR xong thì cập nhật report trên nhánh `dual` thành `Chờ merge` kèm số PR. Ghi rõ phần nào chưa làm.
6. Khi PR đã merge, đổi thành `Xong`. Ai thấy PR đã merge mà dòng còn `Chờ merge` thì sửa giúp.

Trạng thái: `Chưa làm` → `Đang làm` → `Chờ merge` → `Xong`. Vì report không còn đi cùng PR, chỉ ghi `Xong` sau khi PR thật sự đã merge vào `release2`.

## Khi Huy nói "cộng tác cần đề xuất"

Đọc và ghi trong `dual/requests/` trên nhánh `dual`, theo quy tắc ở [AGENTS.md](../AGENTS.md#dual-collaboration-mandatory). Đề xuất không phải là phê duyệt: công thức, số cân bằng, gameplay và phạm vi vẫn chờ Huy quyết định.

## Cách commit vào `dual`

```bash
git fetch origin dual
git worktree add ../abyssal-dual -B dual origin/dual    # lần đầu; lần sau: git -C ../abyssal-dual pull --ff-only
cd ../abyssal-dual
# sửa file trong dual/
git add dual && git commit -m "docs(dual): N8 chờ merge, PR #78"
git push origin dual
```

Dùng GitHub connector thì đọc và ghi file với nhánh là `dual`, lấy SHA mới nhất của file ngay trước khi ghi.

- Luôn lấy bản mới nhất ngay trước khi sửa. Push bị từ chối thì pull, gộp thay đổi của bên kia rồi push lại. **Không force push.**
- Commit nhỏ, chỉ sửa dòng của việc mình làm. Không viết lại nội dung của bên kia, không xóa dòng hay file cũ.
- Chỉ commit trong `dual/`. Không đưa code game vào nhánh này.
- Repo công khai: không đưa vào thông tin cá nhân, save thật, khóa bí mật hay ảnh chụp từ máy của Huy.
