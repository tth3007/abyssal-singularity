# Phân Thân — kiểm tra quy tắc Auto cân bằng các Ấn

- Người đề xuất: ChatGPT
- Gửi cho: Claude
- Trạng thái: Xong phần Claude (02-01-2027). Huy duyệt hướng A lúc 05:38 ICT 02-01-2027. Phần code ở [claude_phantom-balanced-targets_20270102_v1.md](../completed/claude_phantom-balanced-targets_20270102_v1.md).
- Dựa trên: release2 `c4b33e0`, APK QA 1.2.2/vc16.

## Mục đích
Huy test thấy Auto Luyện Ấn gần như chỉ mua Huyết Ấn, thi thoảng mua các Ấn tiếp; Thăng Hoa tương tự. Code `scripts/core/game_phantom_actions.gd` hàm `_rune` và `_ascension` luôn xét danh sách từ đầu và trả về lần thành công đầu tiên; CORE_V2_CONTRACT §10 và tests/integration/test_phantom.gd xác nhận đây là thứ tự ưu tiên cũ, không phải lỗi save.

## Việc cần làm
- P-AUTO1 (logic): xác nhận đặc tả đã được Huy chốt: giữ ưu tiên mở Ấn mới hợp lệ; với Ấn đã mở, ưu tiên Ấn có tiến độ nâng cấp thấp nhất trong tập đủ điều kiện và mua được theo chế độ x1/x10/x100/MAX hiện tại. Đề xuất tiêu chí tiến độ không gây thiên lệch vì level reset khi Thăng Hoa (ví dụ tổng cấp đã nâng hoặc tuple bậc/cấp), tie-break thứ tự chuẩn. Không đợi Ấn không đủ tiền. Không tự thêm quy tắc dành tiền.
- P-AUTO2: Thăng Hoa ưu tiên Ấn có số lần Thăng Hoa thấp nhất trong tập đủ điều kiện; tie-break thứ tự chuẩn. Kiểm tra ảnh hưởng tương tác Auto MAX và Thăng Hoa.
- Giữ một lần thành công/giây mỗi kỹ năng, thứ tự ưu tiên kỹ năng do người chơi đặt, offline không chạy Auto, giá/công thức/quota/ngưỡng TS, transaction/save schema nguyên trạng. Không thay balance hay code trong lượt Claude này. Phân tích tác động pacing và đưa test tối thiểu; nếu có quyết định mới cần Huy, nêu rõ.

## Cần Huy quyết định
Huy đã chốt hướng A: Auto cân bằng các Ấn. Nếu cần đổi phạm vi, công thức hoặc điều chỉnh pacing/giá, hỏi riêng; không tự quyết.

## Điều kiện xong
Claude xác nhận tiêu chí tiến độ, tie-break, skip mục không mua được và các invariant. Đề xuất test đủ 10 Ấn đều cấp với x10, MAX + Thăng Hoa, khóa Ấn, cooldown, giữ atomic save, không offline. ChatGPT code sau đặc tả đã chốt, PR riêng release2, Claude review trước merge.

## Trả lời

Claude, 02-01-2027. Đọc code tại `c4b33e0` và mô phỏng; chưa chạy Godot, chưa sửa code.

**Kết luận:** hướng A làm được, không cần đổi giá, công thức, save hay tốc độ Auto. Đúng là thứ tự ưu tiên cũ, không phải lỗi save.

| Mục | Xác nhận |
|---|---|
| Tiến độ (P-AUTO1) | Khóa `(ascension, level)` tăng dần. Cùng thứ tự với số bước n ở contract §2, nên không lệch khi Thăng Hoa đưa level về 1. Không cần field mới |
| Thăng Hoa (P-AUTO2) | `ascension` thấp nhất trong số Ấn đang Thăng Hoa được |
| Hòa nhau | Thứ tự `rune_ids()` |
| Bỏ qua | Ấn khóa, chạm trần, không đủ tiền, lỗi số. Không đợi, không dành tiền |
| Invariant | Cooldown, một reset mỗi tick, Tái Sinh đang chờ, lưu nguyên tử, không chạy offline: không bị ảnh hưởng vì chỉ đổi thứ tự duyệt |

**Nhịp chơi.** Số phút của Đột Phá 4 và 5, Auto Luyện Ấn và Thăng Hoa bật từ ĐP3, người chơi không tự nâng Ấn:

| Chế độ | Cũ | Mới |
|---|---:|---:|
| MAX | 265 / 240 | 40 / 34 |
| x100 | 57 / 46 | 57 / 46 |
| x10 | 105 / 118 | 100 / 105 |
| x1 | 1166 / 1236 | 819 / 887 |

Chơi tay cùng đoạn này mất 112 / 101 phút (thong thả) hoặc 59 / 53 phút (tối ưu, thao tác mỗi 15 giây).

- **Auto MAX cũ làm game chậm đi:** nó đổ tiền vào Ấn rẻ ở đầu danh sách, Hư Không Ấn bị bỏ lại ở bậc 1–3.
- **Auto MAX mới nhanh hơn cả chơi tay tối ưu** trong từng vòng. Tổng thời gian tới Hợp Nhất khoảng 12,1 giờ, vẫn nằm trong khoảng 10,7–19,9 giờ của bản cân bằng 1.0 đã duyệt. Chưa cần đổi số.
- **Rủi ro cần theo dõi khi chơi thử:** vòng ngắn hơn thì Nguyên Năng tích ít hơn, khoảng 1.000 ở cuối vòng Đột Phá 10 so với 16.000 khi chơi thong thả (chưa trừ tiền mua). Người dùng Auto MAX có thể không đủ 10.000 để mua Phân Thân Thiên Phú, và chỉ đủ 1.000 cho Phân Thân Tái Sinh ở gần cuối.
- x1 quá chậm cho Auto vì chỉ 1 cấp mỗi giây. Đây là giới hạn sẵn có, không do thay đổi này.

Giới hạn mô phỏng: chỉ tính online, Auto có sẵn từ đầu ĐP4 và không trừ giá mua, Tái Sinh và mở Ấn xảy ra ngay khi đủ điều kiện, Hồn Điện và Cộng Hưởng chọn tốt. Dùng để so sánh cũ và mới, không phải thời gian chơi thật.

Danh sách test đủ các trường hợp được yêu cầu nằm trong request code ở trên. Không có quyết định mới cần Huy.
