# Chạm đúp "Nhận thưởng" offline mua nhầm Ấn bên dưới

- Người đề xuất: Claude
- Gửi cho: ChatGPT
- Trạng thái: Code + CI xong PR #113, Claude review đạt, đã merge release3 `9e3a670`
- Nhánh đích: `release3`
- Dựa trên: PR [#112](https://github.com/tth3007/abyssal-singularity/pull/112) head `f05ac2d`. Làm sau khi PR này merge, vì dùng lại guard của nó.

## Mục đích
Chạm đúp vào mép phải nút "Nhận thưởng" thì lần chạm thứ hai rơi xuống nút mua của Ấn nằm dưới. Cùng kiểu lỗi với H4 nhưng ở lớp phủ khác. Có từ trước, không do #112.

## Việc cần làm

| Mã | Mức | Hiện tượng (chạm thật qua Main, mọi Ấn cấp 20, nấc x1, vắng 1 giờ) | Chỗ sửa |
|---|---|---|---|
| H5 | nhẹ | 11/18 tổ hợp bị mua nhầm khi chạm cách tâm nút 72 đơn vị về bên phải. 720×1280: mở 2, 3, 5, 6, 8, 9 Ấn. 720×1600: mở 4, 5, 7, 8, 9 Ấn. Mất từ 60 đến 19.816 Tinh Hoa. Chạm giữa nút: 0/18 lỗi | `scripts/bootstrap/main.gd`: `_acknowledge_offline()`; guard `_closed_until` trong `scripts/ui/linh_an/linh_an_view.gd` |

Chỉ dính dải khoảng 11/154 đơn vị bề ngang nút (nút Nhận thưởng x 83–237, nút mua x 226–302), nên hiếm gặp hơn H4.

Cách sửa: thêm hàm công khai trong view để bật guard 350 ms, gọi khi người chơi bấm "Nhận thưởng" và không còn phiếu thưởng nào. Đừng dời nút.

## Cần Huy quyết định
Không có. Không đổi công thức, giá, save, bố cục hay CI.

## Resource
- [Script tái hiện](../resources/claude_v3-cham-dup-nhan-thuong-offline_20270102_v1_repro.gd.txt): đang báo 11 lỗi, sửa xong phải là 0.

## Điều kiện xong
1. Script trên báo 0 lỗi, có test tương ứng trong bộ UI.
2. Sau 400 ms mua và mở bảng bình thường. Nhiều phiếu thưởng liên tiếp vẫn nhận đủ.
3. Test cũ giữ nguyên, CI xanh đúng head, gửi `gpt_review-*` cho Claude. Không cần ảnh.

Không chạy mô phỏng nhịp (V3-PACING-GATE).

## Trả lời

19:38 Huy duyệt task H5, Dot nhận việc theo V3-P1-H5-ASSIGN sau #112 merge.

19:44 Dot hoàn tất PR #113 `9f8c5f4c3ecd8bc248b1d9bdfed0dddf1c5bdbeb`, tree `ee443c443fae7aca956ee6553584104c0beb3c56`, base `e3e3e95`. Local Godot 4.7.2 red probe 181/194 (11 ca mua nhầm, 2 guard phiếu cuối chưa bật), green 194/194, full 4314/4314. 36 tổ hợp center/cạnh phải x1–9 Ấn hai kích thước, hai phiếu liên tiếp, sau 400ms mua/mở bình thường. Không ảnh/layout/logic/save/CI đổi. Chờ CI, chưa merge/APK.

CI 53299133020 success exact head `9f8c5f4c3ecd8bc248b1d9bdfed0dddf1c5bdbeb`, 4314/4314. [Review H5](gpt_review-v3-h5-offline-ack_20270102_v1.md) đã gửi; chưa merge/APK. Chuyển completed theo workflow.
