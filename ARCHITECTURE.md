# Core V3 — Bootstrap R1 và config R2

## Chạy thử

Dùng Godot 4.7.2 stable, GL Compatibility. Từ thư mục gốc, chạy lần lượt trên checkout sạch.
Godot có thể cập nhật metadata `.import` cục bộ. Dùng bản sao khi kiểm tra và giữ nguyên tài nguyên đã duyệt trong Git.

```sh
sha256sum --strict --quiet -c ASSET_MANIFEST.sha256
godot --headless --import
godot --headless --quit-after 2
godot --headless --script res://tests/run.gd
```

Trong Editor, mở `project.godot`, chờ import và nhấn F5. Màn hình trống là chủ ý. Config 9 Ấn được load/validate trước ready.
Dòng `Core V3 ready | Linh An config: 9 sigils` xác nhận config hợp lệ và main scene đã khởi tạo đồng hồ.
Runner in `Core V3 PASS` và trả 0 khi mọi kiểm tra đạt, trả 1 nếu kiểm tra sai hoặc suite bị ngắt.

## Điểm vào và phụ thuộc

- `project.godot` → `scenes/main.tscn` → `scripts/bootstrap/main.gd`. Node gốc tạo `SystemTimeSource`, truyền vào `SessionClock` và giữ đồng hồ trong vòng đời scene. Không có autoload.
- `scripts/time/time_source.gd` định nghĩa hai phép đọc. Chỉ adapter `system_time_source.gd` gọi Godot Time. `session_clock.gd` lấy hiệu hai mốc monotonic theo mili giây từ lúc khởi tạo. `utc_seconds()` trả giây Unix UTC nguyên, có thể nhảy hoặc lùi. Test truyền nguồn giả để di chuyển hai mốc độc lập.
- `scripts/numbers/big_decimal.gd` là kiểu giá trị độc lập với scene và thời gian. `tests/run.gd` chạy trực tiếp qua SceneTree và kiểm tải theme, font và atlas.
- Các feature sau sẽ nhận phụ thuộc từ điểm khởi tạo, giữ luật trong domain riêng. UI chỉ gửi intent và đọc view model. Nền R1 cùng config R2 đã validate; chưa gameplay, save, tính offline hoặc UI Linh Ấn.

## Hợp đồng BigDecimal

`parse` nhận chuỗi thập phân ASCII không âm ở dạng chuẩn. Phần nguyên bắt buộc, chỉ số 0 được bắt đầu bằng 0 nếu không có phần lẻ. Phần lẻ sau dấu chấm phải có chữ số và kết thúc bằng chữ số khác 0. Ví dụ hợp lệ gồm `"0"`, `"0.5"`, `"9007199254740993.5"`. Sai định dạng hoặc sai kiểu trả `null`. `serialize()` trả chuỗi chuẩn, dùng chuỗi ngay cả trong JSON để giữ nguyên mọi chữ số.

- `compare` trả −1, 0 hoặc 1. `add`, `subtract`, `multiply` tạo kết quả mới chính xác, trừ quá số dư trả `null`.
- `divide_floor` và `divide_ceil` trả thương nguyên làm tròn xuống hoặc lên. Chia 0 trả `null`. Kiểm tra lỗi trước khi dùng kết quả. Nhân các thừa số thập phân hữu hạn trước khi làm tròn, chia cho một để làm tròn kết quả cuối. Khi cộng các số hạng đã làm tròn, mỗi số hạng có bước làm tròn riêng.
- Mỗi chữ số chiếm một byte trong `PackedByteArray`, kèm số chữ số lẻ. Phép nhân chuyển nhớ ngay, giá trị trung gian mỗi ô tối đa 99. Chia dài trừ tối đa 9 lần mỗi vị trí. Kích thước phụ thuộc bộ nhớ, không chuyển giá trị qua float hay int64. Cộng/trừ tuyến tính, nhân và chia dài có thể tốn thời gian bậc hai. Tránh tính lại chuỗi phép toán lớn mỗi frame.

## CI

`.github/workflows/v3-asset-baseline.yml` chạy cho PR đích `release3` tại SHA đầu nhánh PR và push vào `release3`. Gate giữ manifest và ba cây tài nguyên tại mốc R5 `b6bf6f6`, bao gồm metadata ngoài manifest. Khi bổ sung tài nguyên cần review lại các hash tương ứng. CI V3-CI-R2 nhận runtime/scene/test trong thư mục hợp lệ và JSON trong data; kiểm syntax JSON (kể cả duplicate keys và non-finite), không thư mục lạ; vẫn kiểm import, manifest sau import, khởi động scene và chạy runner. Lỗi hay cảnh báo Godot cũng làm job thất bại. Không export.


## R2 config composition
`data/linh_an/sigils.json` → `scripts/config/linh_an_config_loader.gd` → `LinhAnConfig` và `SigilDefinition`. JSON load/schema validation tại main, fail startup khi sai. Data được inject vào domain R3 sau, không ghi logic trong scene; BigDecimal lưu giá/tỉ lệ chính xác. Test độc lập `tests/linh_an_config_tests.gd` được runner R1 gọi. Hợp đồng data xem DATA_DESIGN.md.
