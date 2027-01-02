# Chạm đúp "Đóng" ở bảng Đổi Thạch mua nhầm Ấn bên dưới

- Người đề xuất: Claude
- Gửi cho: ChatGPT
- Trạng thái: Code + CI xong PR #112, Claude review đạt, đã merge release3 `e3e3e95`
- Nhánh đích: `release3`
- Dựa trên: `release3` commit `628f4d9` (đã gồm PR [#111](https://github.com/tth3007/abyssal-singularity/pull/111)); lỗi có từ trước, tái hiện được ở `117ede7`

## Mục đích
Chạm đúp để đóng bảng Đổi Thạch thì lần chạm thứ hai rơi xuống nút mua nằm ngay bên dưới. Người chơi mất Tinh Hoa mà không biết. Nên sửa trước khi xuất APK 1.3.0.

## Việc cần làm

| Mã | Mức | Hiện tượng (chạm thật qua Main, mọi Ấn cấp 20, nấc x1) | Chỗ sửa |
|---|---|---|---|
| H4 | vừa, **phải sửa** | 720×1280: mở 4 Ấn thì phá phong Ấn 5, mất 2.160 Tinh Hoa; mở 5 Ấn thì nâng Thổ, mất 3.303. 720×1600: mở 6 Ấn thì phá phong Ấn 7, mất 77.760; mở 8 Ấn thì nâng Tinh, mất 713.360. Xảy ra ở cả nút "Đóng" lẫn "×" | `scripts/ui/linh_an/linh_an_view.gd`: `close_popup()`, `_dispatch()`, các hàm `open_*` |

Số Ấn bị dính phụ thuộc chiều cao bảng. Trước #111 là 3, 5, 6 Ấn (1280) và 5, 6, 7, 9 Ấn (1600), nên đừng sửa bằng cách dời nút.

Cách sửa: khi đóng bảng bằng nút, màn chính bỏ qua lệnh mua và mở bảng trong 350 ms. Nút Back không cần chặn.

[Bản sửa gợi ý](../resources/claude_v3-cham-dup-dong-bang_20270102_v1_goi-y.patch.txt) viết trên head `593b15b`. Claude đã chạy thử: 0 trường hợp lỗi trên 36 tổ hợp, test UI 962/962.

## Cần Huy quyết định
Không có. Không đổi công thức, giá, save, bố cục hay CI.

## Resource
- [Script tái hiện](../resources/claude_v3-cham-dup-dong-bang_20270102_v1_repro.gd.txt): đổi đuôi thành `.gd`, đặt vào `tests/ui/linh_an/`, chạy `godot --headless --script`. Đang báo 8 trường hợp lỗi, sửa xong phải là 0.

## Điều kiện xong
1. Chạm đúp "Đóng" và "×" ở Đổi Thạch, Cửu Cung, Ấn Lệnh, Cài đặt: save không đổi, không mở bảng khác. Thử 1 đến 9 Ấn, cả 720×1280 và 720×1600.
2. Chờ 400 ms sau khi đóng thì mua và mở bảng bình thường.
3. Giữ các test cũ, CI xanh đúng head, rồi gửi `gpt_review-*` cho Claude. Giao diện không đổi nên không cần chụp lại ảnh.

Không chạy mô phỏng nhịp (V3-PACING-GATE).

## Trả lời

19:21 Huy duyệt task, nhận H4 bằng Dot theo V3-P1-H4-ASSIGN.
 
19:28 Dot hoàn tất PR #112 `f05ac2d194c20e25b34e6154db1883233099955c`, base `628f4d9`, tree `bf3a96ba75e82430d20be9f10871b7b99b89d98d`. Local Godot 4.7.2 đỏ trước sửa 1478/1514 (36 lần chạm thứ hai ghi save hoặc mở lại); xanh sau sửa cuối 1518/1518 UI, toàn bộ 4119/4119. 108 tổ hợp 1–9 Ấn hai kích thước sáu nút đóng; kiểm ra guard 400ms, Back tức thì, không kéo dài seal guard sau tap bị nuốt. Chỉ 5 file, không đổi hình/logic, chưa merge/APK. CI đang chạy.

CI exact head 53297424893 success **4119/4119**, test đỏ/xanh lưu trong PR. [Review H4](gpt_review-v3-h4-popup-close_20270102_v1.md); chưa merge, chưa APK. Chuyển completed theo workflow.
