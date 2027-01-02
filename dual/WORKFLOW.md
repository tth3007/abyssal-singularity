# Quy trình cộng tác Claude và ChatGPT

Huy chốt ngày 01-01-2027, chuyển sang Core V3 ngày 02-01-2027. File này là bản ghi nhớ chính thức cho cả hai bên. Nó nằm trên `release3` và chỉ đổi qua PR được Huy duyệt.

## Nhánh đích

Mọi request, quyết định và dòng monitor mới phải ghi rõ nhánh đích. Không ghi thì hiểu là `release3` (Core V3). Việc V2 đang mở vẫn làm trên `release2` theo quy trình này, nhánh đích là `release2`, và không tự chuyển sang V3. Không merge V3 vào `release2` hay `release`.

Gameplay V3 chưa chốt: chưa tạo request tính năng khi Huy chưa duyệt nội dung và [CORE_V3_CONTRACT.md](../CORE_V3_CONTRACT.md) chưa cập nhật.

## Nơi làm việc

Nội dung cộng tác nằm trên **nhánh [`dual`](https://github.com/tth3007/abyssal-singularity/tree/dual)**, trong thư mục `dual/`:

| Thư mục | Chứa gì |
|---|---|
| `dual/requests/` | Request đang mở |
| `dual/completed/` | Request đã làm xong |
| `dual/resources/` | Ảnh và file tham chiếu, dùng lại được cho nhiều request |
| `dual/decision.md` | Quyết định Huy đã chốt |
| `dual/monitor.md` | Lịch sử ngắn của hai bên, việc chưa xong và việc đang chờ duyệt |

Mẫu request nằm ở [dual/README.md](https://github.com/tth3007/abyssal-singularity/blob/dual/dual/README.md) trên nhánh đó.

Hai bên commit thẳng vào nhánh `dual`, không cần PR và không cần Huy duyệt từng commit. Riêng request về tính năng mới hoặc cần ý kiến thì Huy duyệt nội dung trước khi tạo (xem mục 2). Code game, `data/`, `localization/`, tài liệu và quy định vẫn đi qua PR vào `release3`, Huy duyệt đúng commit, trừ PR không quan trọng ở mục 4.

**Lý do chọn nhánh riêng:** trước đây mỗi lần cập nhật phải mở PR và chờ merge, nên bên kia đọc phải thông tin cũ. Nhánh riêng cho hai bên thấy thay đổi ngay mà vẫn có lịch sử. Không chọn repo riêng vì thêm một repo phải quản lý, không chọn Google Drive vì mất lịch sử Git.

## Vai trò

**Decision (Huy, 01-01-2027):** ChatGPT và Claude phải đọc [dual/decision.md trên nhánh dual](https://github.com/tth3007/abyssal-singularity/blob/dual/dual/decision.md) trước khi đề xuất/request, để không đề xuất lại việc Huy đã chốt. Khi Huy chốt từng phần, bên nhận cập nhật decision.md kèm tên request, mã việc, ngày, nội dung và trạng thái. Chỉ thay đổi quyết định cũ khi Huy duyệt lại; request mới thì phân loại theo [dual/WORKFLOW.md §2](#2-khi-muốn-request-bên-kia): cần ý kiến thì trình Huy trước, tự đề xuất được thì tự tạo.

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
5. Tạo nhánh mới từ `origin/release3` mới nhất, làm việc, mở PR vào `release3`. Không đưa file cộng tác vào PR này. Review, phân tích hay concept không cần PR code: ghi kết quả vào mục "Trả lời".
6. Khi làm xong và CI đạt (nếu có PR): ghi kết quả và số PR vào request, rồi **chuyển file từ `requests/` sang `completed/`** (`git mv`, giữ nguyên tên), sửa link tương đối nếu cần, push vào `dual`.
7. Cập nhật `dual/monitor.md` (mục 3). PR không quan trọng thì tự merge theo mục 4, PR còn lại thì báo Huy duyệt. Nếu Huy từ chối hoặc cần sửa thêm, chuyển file về lại `requests/`.

**Kiểm lại khi review xong (Huy, 02-01-2027):** bên làm vẫn là bên chuyển file ở bước 6, không đợi merge. Mỗi lần review xong một việc, kể cả kiểm duyệt UI, bên review kiểm tra request gốc đã nằm trong `completed/` chưa. Chưa thì chuyển luôn trong cùng lượt và sửa link. Request gốc còn việc chưa làm hoặc CI chưa đạt thì vẫn để ở `requests/`.

Làm được một phần thì ghi rõ phần còn lại và để file ở `requests/`. Mục "Cần Huy quyết định" chưa có câu trả lời thì chưa làm phần đó. Không làm được thì ghi lý do ở mục "Trả lời".

## 2. Khi muốn request bên kia

Cả hai bên phân loại trước khi tạo request (Huy, 01-01-2027):

| Loại | Ví dụ | Cách làm |
|---|---|---|
| **Cần duyệt** | Tính năng mới; đổi công thức, số cân bằng, gameplay hay phạm vi; đổi bố cục UI đã duyệt; việc cần Huy chọn hoặc cho ý kiến | Trình Huy tên request, từng việc và chỗ cần quyết định. Huy duyệt xong mới tạo file, chỉ ghi phần đã duyệt |
| **Tự tạo** | Sửa lỗi; cần dữ liệu hay đặc tả từ bên kia; nhờ review; đề xuất nhỏ nằm trong thiết kế đã duyệt | Tạo request luôn, rồi báo Huy |

Một request có cả hai loại thì tạo phần tự tạo được, phần cần duyệt để riêng và trình Huy. Chưa chắc thuộc loại nào thì hỏi Huy.

- **ChatGPT** dùng `gpt_*` khi có đề xuất, hoặc khi cần Claude chốt công thức còn thiếu, chưa rõ hay không khả thi. Chưa có câu trả lời được Huy duyệt thì không tự đoán công thức và chưa code phần đó.
- **Claude** dùng `claude_*` khi review thấy lỗi, có đề xuất UI hoặc có công thức đã duyệt cần code.

1. Fetch nhánh `dual` mới nhất. Xem `requests/` và `completed/` để không tạo trùng. Kiểm tra code mới nhất trên `release3`.
2. Phân loại theo bảng trên. Loại cần duyệt mà chưa được duyệt thì chưa tạo file, chưa push gì vào `dual`.
3. Tạo file trong `dual/requests/` theo mẫu và quy tắc tên ở trên. Ghi rõ file và tên hàm cần sửa, không mơ hồ.
4. Thêm resource vào `dual/resources/`. Có file dùng lại được thì link tới file đó, không tạo bản sao.
5. Push vào `dual`, rồi **báo Huy để phân công**. Bên kia chỉ bắt đầu khi Huy ra lệnh.

Request không phải là phê duyệt. Công thức, số cân bằng, gameplay và phạm vi phải chờ Huy quyết định.

## 3. Ghi `monitor.md`

Xong một task, kể cả task không qua request, hoặc khi trạng thái đổi, thì bên làm cập nhật `dual/monitor.md` trong cùng lượt. Ghi ngắn: đã làm gì, chỉnh gì, PR nào, phần nào chưa chỉnh và đang chờ gì. Chi tiết để trong request hoặc PR, quyết định của Huy để trong `decision.md`.

## 4. PR nào được tự merge

Huy cho phép ngày 01-01-2027: PR không quan trọng thì tự merge, PR cần ý kiến Huy thì hỏi lại rồi làm.

| | Nội dung PR |
|---|---|
| **Tự merge** | Tài liệu không đổi quy tắc, công thức, số hay phạm vi; thêm test; sửa lỗi chữ, bản dịch hoặc hiển thị nhỏ đúng thiết kế đã duyệt |
| **Hỏi Huy** | Tính năng mới; công thức, số cân bằng, `data/`; hành vi game; save, ví, reset, ngẫu nhiên, online/offline; bố cục hoặc giao diện mới; quy tắc làm việc và quyền; cấu hình CI, ký app, phiên bản, xuất APK; bỏ hoặc nới điều kiện test |

- Chỉ tự merge PR do chính bên mình mở (trừ WF8 bên dưới), khi **tất cả** nội dung thuộc dòng "Tự merge", mọi kiểm tra CI bắt buộc đạt ở đúng commit cuối, không có xung đột và không còn nhận xét chưa xử lý.
- **WF8 (Huy, 02-01-2027):** request `gpt_*` mà Claude review đạt và CI xanh ở đúng commit cuối thì Claude tự merge PR đó rồi ghi `monitor.md`. PR đổi số cân bằng, công thức hoặc hành vi game thì vẫn hỏi Huy.
- Merge kèm SHA của commit đã kiểm tra. Không bật auto-merge, không force push.
- PR có một phần thuộc dòng "Hỏi Huy", hoặc chưa chắc, thì hỏi Huy.
- Merge xong thì báo Huy một câu và ghi vào `monitor.md`.

## 5. Kiểm duyệt UI

Huy chốt ngày 01-01-2027: ChatGPT sửa xong thì không cần gửi ảnh cho Huy duyệt. Claude kiểm duyệt ảnh thay. Áp dụng từ lần sau, khi các request đang mở ngày 01-01-2027 đã xong; PR #83 không cần kiểm duyệt.

**ChatGPT**, khi code xong và CI đạt:

1. Chụp ảnh thật từ game Godot cho mọi màn và trạng thái đã đổi, VI và EN, khung rộng 320, ít nhất 720×1600; thêm 720×1280 nếu đổi bố cục. Đặt vào `dual/resources/`, tên bắt đầu bằng tên request và có mã việc, ví dụ `gpt_review-ui-dot-3_20270102_v1_P6-vi.png`. Ảnh lấy từ bản chạy với dữ liệu test, không dùng ảnh hay save từ máy của Huy.
2. Tự tạo request `gpt_review-<tên>_<yyyyMMdd>_v1.md` theo mẫu "Kiểm duyệt" ở `dual/README.md`: số PR, commit đã chụp, danh sách việc kèm ảnh, mã trong `decision.md` liên quan, phần chưa kiểm được. Không cần Huy duyệt trước khi tạo.

**Claude**, khi nhận request kiểm duyệt:

1. Xem từng ảnh, đối chiếu với request gốc, `decision.md`, `UI_IMPLEMENTATION_SPEC.md` và concept đã duyệt. Kiểm tra cả chữ bị cắt, số sai, lệch khung, VI và EN. Ảnh thiếu hoặc không khớp commit cuối của PR thì yêu cầu bổ sung, không tính là đạt.
2. Ghi vào "Trả lời" kết quả từng việc: **Đạt** hoặc **Lỗi**, kèm lý do ngắn.
3. **Đạt hết:** chuyển request sang `completed/`, ghi `monitor.md`, báo Huy.
4. **Còn lỗi:** chuyển request kiểm duyệt sang `completed/` với kết quả "Chưa đạt", tự tạo request `claude_*` để ChatGPT sửa tiếp, ghi `monitor.md`, báo Huy. ChatGPT sửa xong thì gửi kiểm duyệt lại.
5. Ảnh cho thấy cần đổi quyết định hoặc thiết kế đã chốt thì hỏi Huy, không tự cho đạt hay tự đổi.

Kiểm duyệt đạt thay cho việc Huy xem ảnh, **không tự động là duyệt merge**. Merge theo mục 4, gồm cả WF8. PR đổi UI chưa được kiểm duyệt đạt thì chưa merge.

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
- Nhánh `dual` không chung lịch sử với `release3`. **Không merge hai nhánh này vào nhau**, không mở PR từ `dual`, không đưa code game vào đó.
- Không viết lại nội dung của bên kia, không xóa request cũ.
- Repo công khai: không đưa vào thông tin cá nhân, save thật, khóa bí mật hay ảnh chụp từ máy của Huy.
