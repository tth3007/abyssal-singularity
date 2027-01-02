# Data Design — Core V3
Nguồn số duy nhất là [CORE_V3_CONTRACT.md](CORE_V3_CONTRACT.md). Config R2 ở `data/linh_an/sigils.json`, schema version 1, theo các mục 1.2, 1.10–1.11 và 1.13–1.15 đã duyệt.

- Tách config, dữ liệu người chơi và dữ liệu hiển thị. Config Phần 1 đọc từ JSON, có kiểm tra schema: đủ 9 Ấn, đúng thứ tự, ID duy nhất, số dương cho chu kỳ/tỉ lệ/giá nâng; giá mở Ấn đầu là 0, các Ấn sau dương.
- ID ổn định: `kim`, `moc`, `thuy`, `hoa`, `tho`, `nhat`, `nguyet`, `tinh`, `thoi_khong`. Mỗi Ấn có đúng một loại Thạch cùng ID. Không dùng tên hiển thị làm khóa.
- Save V3 có schema riêng bắt đầu từ 1, tách khỏi V1/V2 (contract §1.7). Không migrate, ghi đè hay xóa save cũ.
- Offline theo contract §1.6. Phần 2, 3, 4 chưa có data; không bê bảng cân bằng V2.


## R2 schema và API
- Root: `schema_version` (nguyên 1), `initial_sigil` (kim), `initial_essence` (chuỗi nguyên không âm), `sigils` (9 mục theo đúng thứ tự), `seal_percentages`, `milestones`, `line_levels`, `bonus_percent_per_tier`, `focus_units_per_ms`. Loader kiểm tra các tham số theo contract trước khi khởi tạo phiên.
- Mục Ấn: `id`, `name_vi`, `stone_name_vi` (tên đầy đủ Huy duyệt), `stone_short_vi` (nhãn gọn theo bảng), `cycle_seconds` (JSON số nguyên dương), `exchange_rate`, `unlock_essence`, `unlock_stones_each_prior`, `base_upgrade_cost` (chuỗi BigDecimal canonical nguyên). Schema từ chối trường thiếu/thừa, ID sai/thừa/trùng hoặc sai thứ tự, tên rỗng, số sai kiểu/âm/thập phân, giá mở Ấn đầu khác 0 và giá/tỉ lệ không dương. Chu kỳ kiểm số hữu hạn, nguyên 1–86400 giây trước khi ép int.
- `LinhAnConfigLoader.load_file()` trả `Result` chứa config hoặc error; không trả một phần. `parse_text()`/ `validate()` có thể test trực tiếp; `LinhAnConfig.find_sigil(id)` trả definition hoặc null. BigDecimal xử lý chính xác, không dùng JSON float cho tiền/Thạch; config static tách khỏi save.
- Main composition root load config trước khi báo ready. Config lỗi làm startup exit 1, không tạo game/save mới. R3 sở hữu state, mặc định level 1, Thăng Hoa 0, số dư Thạch 0; giá MAX cache và công thức theo contract. Tên EN pending.

## Save người chơi, schema 1–3

`LinhAnStore` dùng `user://core_v3/real` hoặc `user://core_v3/qa`. Thư mục gốc có thể truyền riêng cho test. Không tìm hay chuyển đổi save phiên bản cũ.

`LinhAnSave` ghi JSON ASCII gọn, khóa sắp theo `JSON.stringify` mặc định, rồi một LF và SHA-256 dạng hex của phần JSON để phát hiện lỗi dữ liệu. Kiểm tra checksum, kiểu, miền giá trị, `LinhAnState.is_valid()` và đối chiếu lại chuỗi chuẩn để loại cả khóa lặp, thừa và số bị làm tròn.

- `schema_version` = 1, `profile` khớp thư mục, `language` = `"vi"`, `saved_utc_ms` là số nguyên Unix UTC mili giây trong [0, 2^53−1].
- `essence` là chuỗi BigDecimal chuẩn không âm theo nửa đơn vị. `percent`, `keep`, `buy_mode` theo §1.4–1.5. Mặc định 50, true, 1 (x1). MAX lưu bằng `LinhAnState.BUY_MAX`.
- `sigils` gồm đúng 9 khóa ID của config. Mỗi mục có `unlocked` boolean khớp với `level > 0`, các số nguyên `level`, `ascensions`, `phase_ms` và `stones` là chuỗi BigDecimal nguyên không âm. Ấn khóa có mọi giá trị bằng 0. Kiểm tra thứ tự mở, trần và sàn cấp theo số lần Thăng Hoa, phase trong [0, chu kỳ). Không ép số dư qua float hay int64.

- Schema 2 thêm `broken_seals` và `claimed` của từng Ấn theo §1.12. Khi đọc schema 1, các trường này mặc định bằng 0.
- Schema 3 thêm `focused_id` của Ấn Tụ Linh đã mở và thay `phase_ms` bằng `phase_units` theo §1.15. Mỗi đơn vị bằng nửa mili giây. Bậc Cửu Cung luôn tính từ cấp hiện tại.
- Cả bản chính và bản sao phải khớp chuỗi chuẩn của schema nguồn. Với schema 1 và 2, giữ nguyên bản gốc để đối chiếu khi ghi, nhân đôi tiến độ và chọn Kim trước khi tính offline. Phiên chỉ ghi schema 3.

### Ghi và phục hồi

1. Đọc `player.sav`, nếu thiếu hoặc hỏng thì xét `player.bak`. Chỉ khởi tạo khi chưa có bản đã lưu. Lỗi truy cập, cả hai bản không hợp lệ hoặc bản đã lưu thay đổi ngoài phiên đều chặn ghi. File tạm đơn độc khi khởi tạo lần đầu chưa phải bản đã lưu.
2. Ghi `player.tmp`, flush, đóng, đọc lại và so khớp toàn bộ. Nếu bản chính hợp lệ, ghi và kiểm tra bản đó qua `backup.tmp` rồi đổi tên thành `player.bak`. Khi phục hồi từ backup, giữ nguyên backup tốt.
3. Đổi tên `player.tmp` thành `player.sav` trong cùng thư mục là điểm chốt. Lần tải kế tiếp bỏ qua file tạm. Trước khi chốt dùng bản cũ, sau khi chốt dùng bản mới. Backup có thể lùi một lần lưu nếu bản mới hỏng.
4. Thiết kế cho một phiên ghi đồng bộ. Khả năng chịu mất điện phụ thuộc hệ thống file và thiết bị. Godot FileAccess.flush và rename không cung cấp cam kết fsync thư mục.
