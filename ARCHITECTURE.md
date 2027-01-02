# Core V3 — Bootstrap R1, config R2 và logic Linh Ấn R3

## Chạy thử

Dùng Godot 4.7.2 stable, GL Compatibility. Từ thư mục gốc, chạy lần lượt trên checkout sạch.
Godot có thể cập nhật metadata `.import` cục bộ. Dùng bản sao khi kiểm tra và giữ nguyên tài nguyên đã duyệt trong Git.

```sh
sha256sum --strict --quiet -c ASSET_MANIFEST.sha256
godot --headless --import
godot --headless --quit-after 2
godot --headless --script res://tests/run.gd
```

Trong Editor, mở `project.godot`, chờ import và nhấn F5. Màn hình trống là chủ ý. Main kiểm config 9 Ấn và tạo phiên Linh Ấn trong bộ nhớ trước khi báo ready.
Dòng `Core V3 ready | Linh An config: 9 sigils` xác nhận config hợp lệ và main scene đã khởi tạo đồng hồ.
Runner in `Core V3 PASS` và trả 0 khi mọi kiểm tra đạt, trả 1 nếu kiểm tra sai hoặc suite bị ngắt.

## Điểm vào và phụ thuộc

- `project.godot` → `scenes/main.tscn` → `scripts/bootstrap/main.gd`. Node gốc tạo `SystemTimeSource`, truyền vào `SessionClock` và giữ đồng hồ trong vòng đời scene. Không có autoload.
- `scripts/time/time_source.gd` định nghĩa hai phép đọc. Chỉ adapter `system_time_source.gd` gọi Godot Time. `session_clock.gd` lấy hiệu hai mốc monotonic theo mili giây từ lúc khởi tạo. `utc_seconds()` trả giây Unix UTC nguyên, có thể nhảy hoặc lùi. Test truyền nguồn giả để di chuyển hai mốc độc lập.
- `scripts/numbers/big_decimal.gd` là kiểu giá trị độc lập với scene và thời gian. `tests/run.gd` chạy trực tiếp qua SceneTree và kiểm tải theme, font và atlas.
- Các feature sau sẽ nhận phụ thuộc từ điểm khởi tạo, giữ luật trong domain riêng. UI chỉ gửi intent và đọc view model. R3 có domain Linh Ấn, chưa có save, offline hoặc UI.

## Hợp đồng BigDecimal

`parse` nhận chuỗi thập phân ASCII không âm ở dạng chuẩn. Phần nguyên bắt buộc, chỉ số 0 được bắt đầu bằng 0 nếu không có phần lẻ. Phần lẻ sau dấu chấm phải có chữ số và kết thúc bằng chữ số khác 0. Ví dụ hợp lệ gồm `"0"`, `"0.5"`, `"9007199254740993.5"`. Sai định dạng hoặc sai kiểu trả `null`. `serialize()` trả chuỗi chuẩn, dùng chuỗi ngay cả trong JSON để giữ nguyên mọi chữ số.

- `compare` trả −1, 0 hoặc 1. `add`, `subtract`, `multiply` tạo kết quả mới chính xác, trừ quá số dư trả `null`.
- `divide_floor` và `divide_ceil` trả thương nguyên làm tròn xuống hoặc lên. Chia 0 trả `null`. Kiểm tra lỗi trước khi dùng kết quả. Nhân các thừa số thập phân hữu hạn trước khi làm tròn, chia cho một để làm tròn kết quả cuối. Khi cộng các số hạng đã làm tròn, mỗi số hạng có bước làm tròn riêng.
- Mỗi chữ số chiếm một byte trong `PackedByteArray`, kèm số chữ số lẻ. Phép nhân chuyển nhớ ngay, giá trị trung gian mỗi ô tối đa 99. Chia dài trừ tối đa 9 lần mỗi vị trí. Kích thước phụ thuộc bộ nhớ, không chuyển giá trị qua float hay int64. Cộng/trừ tuyến tính, nhân và chia dài có thể tốn thời gian bậc hai. Tránh tính lại chuỗi phép toán lớn mỗi frame.

## CI

`.github/workflows/v3-asset-baseline.yml` chạy cho PR đích `release3` tại SHA đầu nhánh PR và push vào `release3`. Gate giữ manifest và ba cây tài nguyên tại mốc R5 `b6bf6f6`, bao gồm metadata ngoài manifest. Khi bổ sung tài nguyên cần review lại các hash tương ứng. CI V3-CI-R2 nhận runtime/scene/test trong thư mục hợp lệ và JSON trong data; kiểm syntax JSON (kể cả duplicate keys và non-finite), không thư mục lạ; vẫn kiểm import, manifest sau import, khởi động scene và chạy runner. Lỗi hay cảnh báo Godot cũng làm job thất bại. Không export.


## R2 config composition
`data/linh_an/sigils.json` → `scripts/config/linh_an_config_loader.gd` → `LinhAnConfig` và `SigilDefinition`. JSON load/schema validation tại main, fail startup khi sai. Main truyền config vào LinhAnGame. BigDecimal lưu giá và tỉ lệ chính xác. Test độc lập `tests/linh_an_config_tests.gd` được runner R1 gọi. Hợp đồng data xem DATA_DESIGN.md.

## R3 — Logic Linh Ấn

`main.gd` chỉ tạo `LinhAnGame` sau khi loader R2 trả config hợp lệ. Các module trong `scripts/linh_an/` không phụ thuộc scene, đồng hồ hay file. Mỗi phiên có `LinhAnState` và cache giá riêng. Config, BigDecimal và trạng thái công khai được bên gọi coi là chỉ đọc. Chỉ game thay đổi trạng thái trong luồng chính.

- `state.sigils[id]` giữ `level` (0 là khóa), `ascensions`, `phase_ms`, `stones`. Các Ấn mở tạo thành một dãy liên tiếp từ Kim. Cấp sau Thăng Hoa nằm từ trần cũ đến trần mới. Trạng thái khóa phải trống, tiến độ nhỏ hơn chu kỳ, Thạch nguyên và Tinh Hoa theo nửa đơn vị. Kiểm tra toàn bộ trước mỗi thao tác.
- `advance_ms(elapsed)` nhận số mili giây **online** dương, tính theo thương và dư cho từng Ấn. Dùng cấp khi trả Thạch. Tách thương trước khi cộng tiến độ, nhân số lượt bằng BigDecimal. Không giới hạn thời lượng online. Không tự mua, mở, đổi hay Thăng Hoa.
- `quote_upgrade(id, mode)` nhận 1, 10, 100 hoặc `LinhAnState.BUY_MAX`. `LinhAnPrices` giữ tích chưa làm tròn, cộng dồn từng giá sau khi làm tròn lên, tối đa 299 giá mỗi Ấn. Giá Thăng Hoa nhân 10 trước khi làm tròn. Mỗi giá tính một lần khi cần. Khi cache đã có, mua theo nấc lấy hiệu hai tổng, MAX tìm nhị phân trên các tổng. Chỉ cần báo giá lại khi trạng thái liên quan thay đổi.
- `quote_unlock(id)` chỉ cho Ấn kế, kiểm từng loại cũ. `quote_ascension(id)` kiểm cả hai tài nguyên, giữ cấp và tiến độ. `set_percent(25|50|100)` và `set_keep(bool)` đổi lựa chọn trong phiên, mặc định 50 và bật. `quote_exchange(id)` và `quote_exchange_all()` tính phần giữ, lượng đổi và tỉ lệ trên cùng trạng thái trước giao dịch.
- `LinhAnQuote` trả số cấp, Tinh Hoa cần trả (`cost`) hoặc nhận (`gain`), lượng Thạch trừ theo ID (`stones`), kèm `reserves` và `rates` khi đổi. Yêu cầu sai trả `null`. Thiếu tiền vẫn có báo giá, MAX không mua được trả 0 cấp. `LinhAnGame.can(quote)` cho biết có thể thực hiện tại lúc báo giá, kể cả trường hợp null hoặc đổi 0 đều trả false.
- Mỗi `apply_*` nhận cùng tham số với `quote_*`, tự báo giá mới và chuẩn bị mọi số dư trước khi ghi. Không nhận giá từ UI. Không signal, callback hay await giữa các bước ghi. Trả false nếu không hợp lệ hoặc không có thay đổi. Tính nguyên tử ở R3 giới hạn trong bộ nhớ.

Runner gọi `tests/linh_an/fixture_tests.gd` và `transaction_tests.gd`. Các hằng test ở `reference.gd` lấy từ [fixture của Claude](https://github.com/tth3007/abyssal-singularity/blob/6d83a219b02bc41425320185598058f8cb7092b2/dual/resources/claude_v3-linh-an_20270102_v1_so-doi-chieu.json). Bảy ca thời gian chỉ đối chiếu phép tính chu kỳ online.

### Tích hợp còn chờ R4

Main chưa gọi `advance_ms` trong `_process`. R4 cần xác định khoảng foreground từ hiệu các mốc monotonic ms sau init, đặt lại mốc khi resume để không tính trùng khoảng vắng. Mốc lưu UTC cần độ chính xác mili giây, xử lý chỉnh lùi và giới hạn 8 giờ riêng cho offline theo §1.6. Theo V3-LA-SAVE-OFF, Thạch offline, tiến độ và mốc thời gian mới phải được ghi nguyên tử trong cùng lần lưu. Cần kiểm tra suspend/resume và ngủ sâu trên thiết bị. R3 không đọc hay ghi save.
