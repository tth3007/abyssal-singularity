# Quy trình cộng tác Claude và ChatGPT

Huy chốt ngày 01-01-2027. File này là bản ghi nhớ chính thức cho cả hai bên. Nó nằm trên `release2` và chỉ đổi qua PR được Huy duyệt.

## Nơi làm việc

Nội dung cộng tác nằm trên **nhánh [`dual`](https://github.com/tth3007/abyssal-singularity/tree/dual)**, trong thư mục `dual/`:

| Thư mục | Chứa gì |
|---|---|
| `dual/requests/` | Request đang mở |
| `dual/completed/` | Request đã làm xong |
| `dual/resources/` | Ảnh và file tham chiếu, dùng lại được cho nhiều request |

Mẫu request nằm ở [dual/README.md](https://github.com/tth3007/abyssal-singularity/blob/dual/dual/README.md) trên nhánh đó.

Hai bên commit thẳng vào nhánh `dual`, không cần PR và không cần Huy duyệt từng commit. Riêng request mới của cả hai bên cần Huy duyệt nội dung trước khi tạo (xem mục 2). Code game, `data/`, `localization/`, tài liệu và quy định vẫn đi qua PR vào `release2`, Huy duyệt đúng commit.

**Lý do chọn nhánh riêng:** trước đây mỗi lần cập nhật phải mở PR và chờ merge, nên bên kia đọc phải thông tin cũ. Nhánh riêng cho hai bên thấy thay đổi ngay mà vẫn có lịch sử. Không chọn repo riêng vì thêm một repo phải quản lý, không chọn Google Drive vì mất lịch sử Git.

## Vai trò

**Decision (Huy, 01-01-2027):** ChatGPT và Claude phải đọc [dual/decision.md trên nhánh dual](https://github.com/tth3007/abyssal-singularity/blob/dual/dual/decision.md) trước khi đề xuất/request, để không đề xuất lại việc Huy đã chốt. Khi Huy chốt từng phần, bên nhận cập nhật decision.md kèm tên request, mã việc, ngày, nội dung và trạng thái. Chỉ thay đổi quyết định cũ khi Huy duyệt lại; mọi request mới vẫn phải trình Huy duyệt nội dung trước.

| ChatGPT | Claude |
|---|---|
| Concept UI, code UI, code logic game (Codex) khi công thức từ Claude đã chốt | Concept tính năng, phân tích nhịp game, đề xuất UI, review code logic tìm lỗi, cảnh báo nguy cơ, đánh giá và so sánh tính năng của Huy |

Vì vậy request `claude_*` thường là: công thức đã duyệt cần code, lỗi logic cần sửa, đề xuất UI. Request `gpt_*` thường là: nhờ review code logic, hỏi hoặc xin công thức, nhờ đánh giá nhịp chơi.

## Tên file

```text
<prefix>_<tên-request>_<yyyyMMdd>_<version>.md
```

- `prefix` là bên đề xuất: `claude` hoặc `gpt`.
- `tên-request` ngắn gọn, chữ thường không dấu, nối bằng dấu gạch ngang.
- `version` bắt đầu từ `v1`. Trùng tên và trùng ngày thì tăng lên `v2`, `v3`.
- Ví dụ: `claude_ui-audit_20270101_v1.md`, `gpt_review-save-notice_20270101_v1.md`.
- Resource mới đặt tên bắt đầu bằng tên request dùng nó đầu tiên, ví dụ `claude_ui-audit_20270101_v1_N3-gia-nang-an.jpg`. Resource dùng lại thì giữ nguyên tên.

## 1. Khi Huy lệnh "duyệt task team"

1. Fetch và checkout mới nhánh `dual`.
2. Trong `dual/requests/`, đọc request của **bên kia** theo prefix: Claude đọc `gpt_*`, ChatGPT đọc `claude_*`. Huy chỉ định request nào thì chỉ làm request đó. Xem các PR đang mở để không làm trùng.
3. Phân loại từng việc trong request và chọn model theo routing đã chốt: ChatGPT theo [MODEL_ROUTING.md](../MODEL_ROUTING.md), Claude theo [MODEL_ROUTING_CLAUDE.md](../MODEL_ROUTING_CLAUDE.md). Việc nhẹ giao model nhẹ, gộp việc nhỏ cùng loại để tiết kiệm token. "Mức việc" ghi trong request chỉ là gợi ý, bên nhận tự phân loại lại.
4. Đổi dòng trạng thái của request thành `Đang làm` kèm tên nhánh, push vào `dual` trước khi code.
5. Tạo nhánh mới từ `origin/release2` mới nhất, làm việc, mở PR vào `release2`. Không đưa file cộng tác vào PR này. Review, phân tích hay concept không cần PR code: ghi kết quả vào mục "Trả lời".
6. Khi làm xong và CI đạt (nếu có PR): ghi kết quả và số PR vào request, rồi **chuyển file từ `requests/` sang `completed/`** (`git mv`, giữ nguyên tên), sửa link tương đối nếu cần, push vào `dual`.
7. Báo Huy duyệt merge PR. Nếu Huy từ chối hoặc cần sửa thêm, chuyển file về lại `requests/`.

Làm được một phần thì ghi rõ phần còn lại và để file ở `requests/`. Mục "Cần Huy quyết định" chưa có câu trả lời thì chưa làm phần đó. Không làm được thì ghi lý do ở mục "Trả lời".

## 2. Khi muốn request bên kia

**Cả hai bên đều hỏi Huy trước khi tạo request** (Huy, 01-01-2027): nêu tên request, từng việc, mức độ và chỗ cần quyết định. Huy duyệt xong mới tạo file, và chỉ ghi phần đã duyệt.

- **ChatGPT** dùng `gpt_*` khi có đề xuất, hoặc khi cần Claude chốt công thức còn thiếu, chưa rõ hay không khả thi. Chưa có câu trả lời được Huy duyệt thì không tự đoán công thức và chưa code phần đó.
- **Claude** dùng `claude_*` khi review thấy lỗi, có đề xuất UI hoặc có công thức đã duyệt cần code.

1. Fetch nhánh `dual` mới nhất. Xem `requests/` và `completed/` để không tạo trùng. Kiểm tra code mới nhất trên `release2`.
2. Gửi Huy nội dung dự kiến và chờ duyệt. Chưa duyệt thì chưa tạo file, chưa push gì vào `dual`.
3. Tạo file trong `dual/requests/` theo mẫu và quy tắc tên ở trên. Ghi rõ file và tên hàm cần sửa, không mơ hồ.
4. Thêm resource vào `dual/resources/`. Có file dùng lại được thì link tới file đó, không tạo bản sao.
5. Push vào `dual`, rồi **báo Huy để phân công**. Bên kia chỉ bắt đầu khi Huy ra lệnh.

Request không phải là phê duyệt. Công thức, số cân bằng, gameplay và phạm vi phải chờ Huy quyết định.

## Cách commit vào `dual`

```bash
git fetch origin dual
git worktree add ../abyssal-dual -B dual origin/dual    # lần đầu; lần sau: git -C ../abyssal-dual pull --ff-only
cd ../abyssal-dual
git mv dual/requests/<file> dual/completed/<file>       # khi làm xong
git add dual && git commit -m "docs(dual): complete <tên request>, PR #<số>"
git push origin dual
```

Dùng GitHub connector thì đọc và ghi file với nhánh là `dual`, lấy SHA mới nhất của file ngay trước khi ghi. Chuyển thư mục nghĩa là tạo file mới ở `completed/` rồi xóa file ở `requests/`.

- Push bị từ chối thì pull, giữ thay đổi của bên kia rồi push lại. **Không force push.**
- Nhánh `dual` không chung lịch sử với `release2`. **Không merge hai nhánh này vào nhau**, không mở PR từ `dual`, không đưa code game vào đó.
- Không viết lại nội dung của bên kia, không xóa request cũ.
- Repo công khai: không đưa vào thông tin cá nhân, save thật, khóa bí mật hay ảnh chụp từ máy của Huy.

## Bản cũ trên `release2`

`dual/report.md`, `dual/guidelines/`, `dual/requests/` và `dual/resources/` trên `release2` là bản của quy trình cũ. Không đọc, không sửa. Nội dung đã chuyển sang nhánh `dual`.
