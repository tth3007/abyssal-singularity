# Data Design — Core V3
Nguồn số duy nhất là [CORE_V3_CONTRACT.md](CORE_V3_CONTRACT.md). Config R2 ở `data/linh_an/sigils.json`, schema version 1, nguồn số duy nhất là bảng §1.2 đã duyệt. Chưa có player state hay gameplay mutation.

- Tách config, dữ liệu người chơi và dữ liệu hiển thị. Config Phần 1 đọc từ JSON, có kiểm tra schema: đủ 9 Ấn, đúng thứ tự, ID duy nhất, số dương cho chu kỳ/tỉ lệ/giá nâng; giá mở Ấn đầu là 0, các Ấn sau dương.
- ID ổn định: `kim`, `moc`, `thuy`, `hoa`, `tho`, `nhat`, `nguyet`, `tinh`, `thoi_khong`. Mỗi Ấn có đúng một loại Thạch cùng ID. Không dùng tên hiển thị làm khóa.
- Save V3 có schema riêng bắt đầu từ 1, tách khỏi V1/V2 (contract §1.7). Không migrate, ghi đè hay xóa save cũ.
- Offline theo contract §1.6. Phần 2, 3, 4 chưa có data; không bê bảng cân bằng V2.


## R2 schema và API
- Root: `schema_version` (nguyên 1), `initial_sigil` (kim), `initial_essence` (chuỗi nguyên không âm), `sigils` (9 mục theo đúng thứ tự).
- Mục Ấn: `id`, `name_vi`, `stone_name_vi` (tên đầy đủ Huy duyệt), `stone_short_vi` (nhãn gọn theo bảng), `cycle_seconds` (JSON số nguyên dương), `exchange_rate`, `unlock_essence`, `unlock_stones_each_prior`, `base_upgrade_cost` (chuỗi BigDecimal canonical nguyên). Schema từ chối trường thiếu/thừa, ID sai/thừa/trùng hoặc sai thứ tự, tên rỗng, số sai kiểu/âm/thập phân, giá mở Ấn đầu khác 0 và giá/tỉ lệ không dương. Chu kỳ kiểm số hữu hạn, nguyên 1–86400 giây trước khi ép int.
- `LinhAnConfigLoader.load_file()` trả `Result` chứa config hoặc error; không trả một phần. `parse_text()`/ `validate()` có thể test trực tiếp; `LinhAnConfig.find_sigil(id)` trả definition hoặc null. BigDecimal xử lý chính xác, không dùng JSON float cho tiền/Thạch; config static tách khỏi save.
- Main composition root load config trước khi báo ready. Config lỗi làm startup exit 1, không tạo game/save mới. R3 mới sở hữu state, mặc định level 1, Thăng Hoa 0, số dư Thạch 0; giá MAX cache và công thức theo contract. Tên EN pending.
