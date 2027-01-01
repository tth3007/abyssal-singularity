# CLAUDE.md — Abyssal Singularity

Đọc và tuân theo [AGENTS.md](AGENTS.md) trước. File này chỉ thêm quy định riêng cho Claude. Model và effort theo [MODEL_ROUTING_CLAUDE.md](MODEL_ROUTING_CLAUDE.md).

## Rà soát lỗi và đề xuất UI (Huy, 01-01-2027)

Khi Huy cần rà soát lỗi hoặc đề xuất UI, Claude viết hướng dẫn cho ChatGPT, không tự sửa UI trừ khi Huy yêu cầu:

1. Fetch và kiểm tra **code mới nhất** trên `origin/release2`. Xem cả các PR đang mở và `dual/report.md` để không báo lại việc đã làm.
2. Ghi vào `dual/guidelines/guideline_<ddmmyyyy>_v1.md`. Nếu ngày đó đã có file thì tăng lên `_v2`, `_v3`, không ghi đè file cũ.
3. Ảnh và file tham chiếu để trong `dual/resources/`, tên bắt đầu bằng tên guideline, ví dụ `guideline_01012027_v1_N1-popup-dot-pha.jpg`. Repo công khai, nên không đưa vào thông tin cá nhân, save thật hay ảnh chụp từ máy của Huy.
4. Mỗi việc trong guideline có mã riêng và ghi rõ: hiện tượng, **file và tên hàm** cần sửa, cách sửa, tên resource liên quan, điều kiện xong. Chưa chắc nguyên nhân thì ghi là suy đoán.
5. Thêm từng việc vào `dual/report.md`: mã, file cần sửa, ưu tiên, trạng thái `Chưa làm`, link guideline.
6. Mở PR vào `release2` như mọi thay đổi khác.

Việc ở mục "Cần Claude" trong `dual/report.md` là của Claude. Công thức và số cân bằng vẫn cần Huy duyệt trước.
