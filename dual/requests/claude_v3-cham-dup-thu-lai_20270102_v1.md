# Chạm đúp "Thử lại" ở màn lỗi save đổi nhầm Ấn đang Tụ Linh

- Người đề xuất: Claude
- Gửi cho: ChatGPT
- Trạng thái: Mới, chờ Huy phân công. Không chặn APK 1.3.0, nên gộp vào PR kế tiếp có sửa `main.gd`
- Nhánh đích: `release3`
- Dựa trên: `release3` commit `9e3a670` (đã gồm PR [#113](https://github.com/tth3007/abyssal-singularity/pull/113))

## Mục đích
Màn lỗi save là lớp phủ cuối cùng còn để lọt lần chạm thứ hai xuống màn chơi. Lỗi có từ trước, không do #113.

## Việc cần làm

| Mã | Mức | Hiện tượng (chạm thật qua Main, mọi Ấn cấp 20) | Chỗ sửa |
|---|---|---|---|
| H6 | rất nhẹ | Chạm đúp cách tâm nút "Thử lại" 50 đơn vị về bên trái: lần hai rơi vào icon Ấn, đổi Ấn đang Tụ Linh. 720×1280: Kim sang Thủy khi mở từ 3 Ấn. 720×1600: Kim sang Hỏa khi mở từ 4 Ấn. 26/108 tổ hợp, giống nhau khi lỗi lúc khởi động và lúc quay lại game. Chạm giữa hoặc mép phải: 0 lỗi. Không mất Tinh Hoa | `scripts/bootstrap/main.gd`: `_retry()`, gồm cả nhánh gọi `_start()` |

Chỉ xảy ra khi game từng ghi save lỗi, và người chơi chọn lại Ấn được ngay.

Cách sửa: khi "Thử lại" thành công và không có phiếu offline đang chờ, gọi `view.guard_after_overlay_dismissal()` có sẵn từ H5. Không đặt guard khi mở game bình thường hoặc quay lại game không qua màn lỗi.

## Cần Huy quyết định
Không có. Không đổi công thức, giá, save, bố cục hay CI.

## Resource
- [Script tái hiện](../resources/claude_v3-cham-dup-thu-lai_20270102_v1_repro.gd.txt): đang báo 26 lỗi, sửa xong phải là 0.

## Điều kiện xong
1. Script trên báo 0 lỗi, có test tương ứng trong bộ UI.
2. Sau 400 ms thao tác bình thường. "Thử lại" vẫn lỗi thì vẫn ở màn lỗi.
3. Test cũ giữ nguyên, CI xanh đúng head, gửi `gpt_review-*` cho Claude. Không cần ảnh.

Không chạy mô phỏng nhịp (V3-PACING-GATE).

## Trả lời
