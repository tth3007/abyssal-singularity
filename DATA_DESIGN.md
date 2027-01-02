# Data Design — Core V3
Nguồn số duy nhất là [CORE_V3_CONTRACT.md](CORE_V3_CONTRACT.md). Chưa có file data trong repo; ChatGPT tạo khi code Phần 1.

- Tách config, dữ liệu người chơi và dữ liệu hiển thị. Config Phần 1 đọc từ JSON, có kiểm tra schema: đủ 9 Ấn, đúng thứ tự, ID duy nhất, số dương.
- ID ổn định: `kim`, `moc`, `thuy`, `hoa`, `tho`, `nhat`, `nguyet`, `tinh`, `thoi_khong`. Mỗi Ấn có đúng một loại Thạch cùng ID. Không dùng tên hiển thị làm khóa.
- Save V3 có schema riêng bắt đầu từ 1, tách khỏi V1/V2 (contract §1.7). Không migrate, ghi đè hay xóa save cũ.
- Offline theo contract §1.6. Phần 2, 3, 4 chưa có data; không bê bảng cân bằng V2.
