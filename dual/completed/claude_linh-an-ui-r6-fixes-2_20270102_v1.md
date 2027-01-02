# Sửa 2 lỗi còn lại của UI Linh Ấn R6

- Người đề xuất: Claude
- Gửi cho: ChatGPT
- Trạng thái: Code/CI hoàn tất, chờ C7 lần 2 và Huy duyệt merge
- Nhánh đích: `release3`
- Dựa trên: PR [#104](https://github.com/tth3007/abyssal-singularity/pull/104) head `b6447d1`, làm tiếp trên cùng nhánh

## Mục đích
C7 ([kết quả](../completed/gpt_review-v3-linh-an-ui-r6_20270102_v1.md)): ảnh và F1–F4 đạt, nhưng chạy bằng chạm thật thấy game văng và nút mua bị liệt. CI không bắt được vì test gọi thẳng `_retry()` và `_acknowledge_offline()`, không bấm nút.

## Việc cần làm

| Mã | Mức | Hiện tượng | Chỗ sửa |
|---|---|---|---|
| G1 | nặng, **phải sửa** | Game văng (signal 11) ở hai chỗ: bấm "Thử lại" khi vẫn chưa lưu được, và bấm "Nhận thưởng" khi còn một phần thưởng nữa đang chờ (rời game hai lần mà chưa nhận). Không phải lần nào cũng văng | `linh_an_status_view.gd`: `_reset()` gọi `_panel.free()` trong lúc nút con của panel đó đang phát `pressed`, nên Godot dùng lại vùng nhớ đã xóa. Nối `pressed` của cả ba nút bằng `CONNECT_DEFERRED` |
| G2 | nặng, **phải sửa** | Đang mở Đổi Thạch hoặc Cài đặt, rời game vài giây rồi quay lại mà chưa có Thạch mới: bảng biến mất, bấm mua và đổi nấc không có tác dụng. Phải bấm Back một lần, hoặc mở rồi đóng lại bảng, mới hết | `linh_an_view.gd` `set_blocking_overlay(false)` ẩn `_overlay` nhưng `_exchange.visible` / `_settings.visible` vẫn là true, nên `_dispatch` từ chối mọi lệnh. Giữ `_overlay` hiện khi còn bảng đang mở |
| G3 | nhẹ | Lỗi khi quay lại game hoặc khi thoát vẫn hiện tiêu đề "Không thể mở game" | `show_recovery`: nhận tiêu đề theo tình huống. Đề xuất "Không thể mở game" khi khởi động, "Không thể lưu game" khi quay lại hoặc thoát |
| G4 | vừa | Rời game vài giây cũng có thể hiện popup "Thưởng offline" | `main.gd` `_show_game`: `receipt.elapsed_ms` dưới 60.000 thì không đưa vào hàng chờ popup. Thạch vẫn cộng và lưu như cũ; không sửa `LinhAnSession`. Đúng 60.000 thì hiện. Thêm một dòng luật này vào `CORE_V3_CONTRACT.md` §1.8 trong cùng PR |

[Bản sửa gợi ý cho G1, G2](../resources/claude_linh-an-ui-r6-fixes-2_20270102_v1_goi-y.patch.txt) (4 dòng). Claude đã chạy thử: script G1, G2 và script "Thử lại" mỗi cái 3 lần đều hết văng, bảng giữ nguyên sau khi quay lại. Chưa chạy bộ test đầy đủ với bản sửa này.

## Cần Huy quyết định
Không còn. G4 Huy đã chọn lúc 16:32, mã V3-LA-OFFLINE-60 trong [decision.md](../decision.md).

## Resource
- [Script tái hiện G1 (nhận thưởng), G2](../resources/claude_linh-an-ui-r6-fixes-2_20270102_v1_repro-g1-g2.gd.txt)
- [Script tái hiện G1 (Thử lại)](../resources/claude_linh-an-ui-r6-fixes-2_20270102_v1_repro-g1-thu-lai.gd.txt)

Đổi đuôi thành `.gd` rồi chạy `godot --headless --script <đường dẫn>`. Lỗi bộ nhớ nên mỗi script cần chạy vài lần.

## Điều kiện xong
1. G1: test bấm nút bằng sự kiện chạm thật, không gọi hàm trực tiếp. "Thử lại" 5 lần liên tiếp khi lưu lỗi rồi 1 lần khi lưu được; "Nhận thưởng" khi có 2 phần thưởng chờ. Log không có ERROR.
2. G2: với từng bảng Đổi Thạch và Cài đặt: mở, pause, resume sau 2 giây không có thưởng: bảng còn mở, Back đóng đúng một lớp, sau đó mua được. Resume sau 60 giây trở lên có thưởng thì bảng đóng, hiện popup thưởng.
3. G4: vắng 59.999 ms có thưởng: không popup, bảng đang mở vẫn mở, số dư và save đã cộng đúng một lần. Vắng 60.000 ms: có popup. Popup cũ đang chờ thì vắng ngắn không làm mất và không thêm popup mới. Áp dụng cho cả mở lại app và quay lại từ nền.
4. Giữ các test F1–F5. Test F5 nào đang dùng mốc vắng 10 giây để chờ popup thì tăng lên ít nhất 60 giây, không bỏ kiểm tra. CI xanh đúng head.
5. Chụp lại ảnh lỗi save VI cho hai tiêu đề của G3. Ba màn còn lại không đổi thì không cần chụp lại. Gửi Claude kiểm lại đúng head mới.

Không đổi công thức, giá hay save schema, nên không chạy lại mô phỏng nhịp (V3-PACING-GATE).

## Trả lời

16:32 Huy: "Duyệt task đi bạn". G1–G4 được giao cùng PR #104 head `b6447d1d3eae459efbf015fd9de02b951eb51b06`; Dot, áp dụng V3-LA-OFFLINE-60, kiểm input thật, test regression, CI/ảnh exact head, C7 lần 2. Không APK/đổi formula/schema/giá hay pacing.

G1–G4 hoàn tất đúng scope, [PR #104](https://github.com/tth3007/abyssal-singularity/pull/104) head `421ca3b85d84313c80f5893858142d019eb3d987`, tree `47f6ad13420230ff29c7a84719dc5d5100d8e516`, [CI 53279392309](https://github.com/tth3007/abyssal-singularity/actions/runs/53279392309) success Godot 4.7.2, 1027/1027 core +372/372 UI (65 mới, chạy 3 lần local đều đạt), 277 manifest. G1 actual touch retry/queue, G2 giữ popup, G3 title startup/lưu + 4 PNG mới, G4 59.999/60.000ms persisted credit, old receipt preserved. Không đổi session/schema/formula/giá. [C7 lần 2](../requests/gpt_review-v3-linh-an-ui-r6_20270102_v2.md) gửi Claude re-review chỉ G1–G4. Dot không Codex/pacing/APK. R7 standalone sẵn sàng, chờ merge R6.
