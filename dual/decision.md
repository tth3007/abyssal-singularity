# Decision — các quyết định Huy đã chốt

**Quy tắc bắt buộc cho ChatGPT và Claude (Huy, 01-01-2027):** trước khi tạo hay đề xuất lại request, đọc file này cùng `requests/`, `completed/` và code mới nhất `release2`. Không đề xuất/request lại việc Huy đã chốt giữ nguyên, từ chối hoặc đã duyệt; nếu có bằng chứng mới mâu thuẫn thì nêu rõ và xin Huy xem xét, không tự đổi quyết định. Mọi quyết định mới của Huy phải được người nhận ghi vào đây, kèm tên request gốc (hoặc tên task nếu không thuộc request), mã việc, ngày, nội dung và trạng thái. Ghi thêm quyết định mới, không xóa lịch sử. Việc đã duyệt nội dung vẫn theo workflow hiện hành; request mới phải trình Huy duyệt trước khi tạo, code qua PR release2.

## 2027-01-01 — [claude_ui-improvements_20270101_v1.md](requests/claude_ui-improvements_20270101_v1.md)

| Mã | Quyết định | Chi tiết |
|---|---|---|
| P4 | Giữ nguyên — không làm | Mục chưa mở vẫn phong ấn, không bấm được. Điều kiện/mốc mở khóa tập trung ở UI milestone Tái Sinh/Đột Phá đã chốt. Không request lại việc chạm icon khóa để hiện điều kiện. |
| P5 | Giữ nguyên — không làm | Footer 5 icon giữ nguyên bố cục và không thêm chữ dưới icon. |
| P6 | Duyệt làm | Chấm báo nhỏ màu vàng khi đủ điều kiện Tái Sinh, Đột Phá, hoặc còn điểm Thiên Phú; không che icon, không đổi trạng thái khóa. |
| P7 | Duyệt làm | Back Android tại Cài đặt, Tái Sinh, Dị Điểm về Ấn Đồ trước, không thoát game ngay; ưu tiên đóng popup đang mở. |
| P8 | Duyệt làm | Nới vùng chạm chỉ số/ví nhưng giữ nguyên bố cục, hình dáng, kích thước header. Không để hitbox lấn nút khác. |
| N9g | Duyệt rà lỗi | Rà số/nhãn cực trị ở màn rộng 320, VI/EN, chỉ sửa hiển thị. |
| U5 | Duyệt rà lỗi | Kiểm tra hiển thị đúng contract, chỉ sửa khi sai. |

| P1 | Hoãn — làm sau | Hiển thị chi tiết từng thành phần hệ số Khuếch Đại/Lũy Thừa/Tốc Độ. Huy chốt hoãn lúc 21:25 ngày 01-01-2027; không triển khai hoặc tạo request P1 cho đến khi Huy yêu cầu tiếp. |

## 2027-01-01 — [claude_ui-audit_20270101_v1.md](completed/claude_ui-audit_20270101_v1.md), PR #78

| Mã | Quyết định đã chốt |
|---|---|
| N10 | Bỏ thông báo thiếu Tinh Hoa; nút mua/mở không đủ tài nguyên bị vô hiệu. Chỉ giữ thông báo lỗi khác, dạng toast nhỏ dưới header không giãn khung. |
| N12 | Tiêu đề màn thấp giữ icon chương gốc; nút Tinh Luyện ghim bên trong body, không tạo khung ngoài, nội dung cuộn được. |
| N8e | Giữ nguyên tên "Hợp Nhất" cho nâng cấp thứ 4 của Ám Điện. Không đề xuất đổi tên lại. |

PR #78 đã merge release2 `3c69270`.
