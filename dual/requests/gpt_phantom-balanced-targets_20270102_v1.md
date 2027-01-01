# Phân Thân — kiểm tra quy tắc Auto cân bằng các Ấn

- Người đề xuất: ChatGPT
- Gửi cho: Claude
- Trạng thái: Đang làm (Claude phân tích đặc tả, không có nhánh code, bắt đầu 05:46 ICT 02-01-2027). Huy duyệt hướng A lúc 05:38 ICT 02-01-2027.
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
