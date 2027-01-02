# Core V3 — Bootstrap R1, config R2, logic R3, save/offline R4 và UI R6

## Chạy thử

Dùng Godot 4.7.2 stable, GL Compatibility. Từ thư mục gốc, chạy lần lượt trên checkout sạch. Main ghi save ngay khi mở. Trên Linux dùng thư mục dữ liệu tạm riêng khi kiểm thử.
Godot có thể cập nhật metadata `.import` cục bộ. Dùng bản sao khi kiểm tra và giữ nguyên tài nguyên đã duyệt trong Git.

```sh
export XDG_DATA_HOME="$(mktemp -d)"
sha256sum --strict --quiet -c ASSET_MANIFEST.sha256
godot --headless --import
godot --headless --quit-after 2
godot --headless --script res://tests/run.gd
```

Trong Editor, mở `project.godot`, chờ import và nhấn F5. Main kiểm config 9 Ấn và tải hoặc khởi tạo save Linh Ấn trước khi mở UI R6 và báo ready. Nếu tải lỗi, hiển thị màn khôi phục thay vì tự thoát.
Dòng `Core V3 ready | Linh An config: 9 sigils` xác nhận config hợp lệ và main scene đã lưu kết quả offline.
Runner in `Core V3 PASS` và trả 0 khi mọi kiểm tra đạt, trả 1 nếu kiểm tra sai hoặc suite bị ngắt.

## Điểm vào và phụ thuộc

- `project.godot` → `scenes/main.tscn` → `scripts/bootstrap/main.gd`. Node gốc tạo `SystemTimeSource`, truyền vào `SessionClock` và giữ đồng hồ trong vòng đời scene. Không có autoload.
- `scripts/time/time_source.gd` định nghĩa ba phép đọc. Chỉ adapter `system_time_source.gd` gọi Godot Time. `session_clock.gd` lấy hiệu hai mốc monotonic theo mili giây từ lúc khởi tạo. `utc_seconds()` trả giây Unix UTC nguyên dùng cho log. `utc_ms()` dùng cho save, có thể nhảy hoặc lùi. Test truyền nguồn giả để di chuyển hai mốc độc lập.
- `scripts/numbers/big_decimal.gd` là kiểu giá trị độc lập với scene và thời gian. `tests/run.gd` chạy trực tiếp qua SceneTree và kiểm tải theme, font và atlas.
- Các feature sau sẽ nhận phụ thuộc từ điểm khởi tạo, giữ luật trong domain riêng. UI chỉ gửi intent và đọc view model. R4 nối domain Linh Ấn với thời gian và lưu trữ, R6 ghép UI qua adapter chỉ đọc snapshot và gửi intent.

## Hợp đồng BigDecimal

`parse` nhận chuỗi thập phân ASCII không âm ở dạng chuẩn. Phần nguyên bắt buộc, chỉ số 0 được bắt đầu bằng 0 nếu không có phần lẻ. Phần lẻ sau dấu chấm phải có chữ số và kết thúc bằng chữ số khác 0. Ví dụ hợp lệ gồm `"0"`, `"0.5"`, `"9007199254740993.5"`. Sai định dạng hoặc sai kiểu trả `null`. `serialize()` trả chuỗi chuẩn, dùng chuỗi ngay cả trong JSON để giữ nguyên mọi chữ số.

- `compare` trả −1, 0 hoặc 1. `add`, `subtract`, `multiply` tạo kết quả mới chính xác, trừ quá số dư trả `null`.
- `divide_floor` và `divide_ceil` trả thương nguyên làm tròn xuống hoặc lên. Chia 0 trả `null`. Kiểm tra lỗi trước khi dùng kết quả. Nhân các thừa số thập phân hữu hạn trước khi làm tròn, chia cho một để làm tròn kết quả cuối. Khi cộng các số hạng đã làm tròn, mỗi số hạng có bước làm tròn riêng.
- Mỗi chữ số chiếm một byte trong `PackedByteArray`, kèm số chữ số lẻ. Phép nhân chuyển nhớ ngay, giá trị trung gian mỗi ô tối đa 99. Chia dài trừ tối đa 9 lần mỗi vị trí. Kích thước phụ thuộc bộ nhớ, không chuyển giá trị qua float hay int64. Cộng/trừ tuyến tính, nhân và chia dài có thể tốn thời gian bậc hai. Tránh tính lại chuỗi phép toán lớn mỗi frame.

## CI

`.github/workflows/v3-asset-baseline.yml` chạy cho PR đích `release3` tại SHA đầu nhánh PR và push vào `release3`. Gate giữ manifest và ba cây tài nguyên tại mốc R5 `b6bf6f6`, bao gồm metadata ngoài manifest. Khi bổ sung tài nguyên cần review lại các hash tương ứng. CI V3-CI-R2 nhận runtime/scene/test trong thư mục hợp lệ và JSON trong data; kiểm syntax JSON (kể cả duplicate keys và non-finite), không thư mục lạ; vẫn kiểm import, manifest sau import, khởi động scene và chạy runner. Lỗi hay cảnh báo Godot cũng làm job thất bại. Không export.


## R2 config composition
`data/linh_an/sigils.json` → `scripts/config/linh_an_config_loader.gd` → `LinhAnConfig` và `SigilDefinition`. JSON load/schema validation tại main, fail startup khi sai. Main truyền config vào LinhAnSession và LinhAnStore. BigDecimal lưu giá và tỉ lệ chính xác. Test độc lập `tests/linh_an_config_tests.gd` được runner R1 gọi. Hợp đồng data xem DATA_DESIGN.md.

## R3 — Logic Linh Ấn

Phiên chỉ tạo `LinhAnGame` sau khi loader R2 trả config hợp lệ. Các module trong `scripts/linh_an/` không phụ thuộc scene, đồng hồ hay file. Mỗi phiên có `LinhAnState` và cache giá riêng. Config, BigDecimal và trạng thái công khai được bên gọi coi là chỉ đọc. Chỉ game thay đổi trạng thái trong luồng chính.

- `state.sigils[id]` giữ `level` (0 là khóa), `ascensions`, `phase_units` (nửa mili giây), `stones` và `claimed`. `state.focused_id` trỏ tới một Ấn đã mở. Các Ấn mở tạo thành một dãy liên tiếp từ Kim. Cấp sau Thăng Hoa nằm từ trần cũ đến trần mới. Trạng thái khóa phải trống, tiến độ nhỏ hơn chu kỳ, Thạch nguyên và Tinh Hoa theo nửa đơn vị. Kiểm tra toàn bộ trước mỗi thao tác.
- `advance_ms(elapsed)` nhận số mili giây dương do phiên cung cấp, tính theo thương và dư cho từng Ấn. Dùng cấp khi trả Thạch. Tính tổng bậc Cửu Cung một lần trước vòng lặp. Tách thương trước khi nhân tốc độ Tụ Linh, nhân số lượt với sản lượng thực nhận bằng BigDecimal. Không giới hạn thời lượng online. Không tự mua, mở, đổi hay Thăng Hoa.
- `quote_upgrade(id, mode)` nhận 1, 10, 100 hoặc `LinhAnState.BUY_MAX`. `LinhAnPrices` giữ tích chưa làm tròn, cộng dồn từng giá sau khi làm tròn lên, tối đa 299 giá mỗi Ấn. Giá Thăng Hoa nhân 10 trước khi làm tròn. Mỗi giá tính một lần khi cần. Khi cache đã có, mua theo nấc lấy hiệu hai tổng, MAX tìm nhị phân trên các tổng. Chỉ cần báo giá lại khi trạng thái liên quan thay đổi.
- `quote_unlock(id)` chỉ cho Ấn kế, kiểm từng loại cũ. `quote_ascension(id)` kiểm cả hai tài nguyên, giữ cấp và tiến độ. `set_percent(25|50|100)` và `set_keep(bool)` đổi lựa chọn trong phiên, mặc định 50 và bật. `quote_exchange(id)` và `quote_exchange_all()` tính phần giữ, lượng đổi và tỉ lệ trên cùng trạng thái trước giao dịch.
- `LinhAnQuote` trả số cấp, Tinh Hoa cần trả (`cost`) hoặc nhận (`gain`), lượng Thạch trừ theo ID (`stones`), kèm `reserves` và `rates` khi đổi. Yêu cầu sai trả `null`. Thiếu tiền vẫn có báo giá, MAX không mua được trả 0 cấp. `LinhAnGame.can(quote)` cho biết có thể thực hiện tại lúc báo giá, kể cả trường hợp null hoặc đổi 0 đều trả false.
- Mỗi `apply_*` nhận cùng tham số với `quote_*`, tự báo giá mới và chuẩn bị mọi số dư trước khi ghi. Không nhận giá từ UI. Không signal, callback hay await giữa các bước ghi. Trả false nếu không hợp lệ hoặc không có thay đổi. Tính nguyên tử ở R3 giới hạn trong bộ nhớ.

Runner gọi `tests/linh_an/fixture_tests.gd` và `transaction_tests.gd`. Các hằng test ở `reference.gd` lấy từ [fixture của Claude](https://github.com/tth3007/abyssal-singularity/blob/6d83a219b02bc41425320185598058f8cb7092b2/dual/resources/claude_v3-linh-an_20270102_v1_so-doi-chieu.json). Bảy ca thời gian chỉ đối chiếu phép tính chu kỳ online.

## R4 — Phiên và vòng đời

- `main.gd` ghép config R2, `SessionClock`, `LinhAnStore` và `LinhAnSession` trên luồng chính. Main mặc định dùng real. Test truyền nguồn giờ giả và thư mục riêng trước khi thêm scene vào cây. Không có chuyển profile trong game.
- `start()` đọc save theo [schema 1–3](DATA_DESIGN.md), kiểm tra trước khi chạy và dựng cache giá tới trần hiện tại cho từng Ấn mở, kể cả giá Thăng Hoa hợp lệ. Game mới dùng state R3 và nhận 0 ms offline. Lỗi đọc hoặc ghi khi khởi động không phát sinh phiên mới, hiển thị khôi phục VI Thử lại/Thoát.
- `_process` gọi `tick()` lấy hiệu hai mốc monotonic ms, không dựa vào delta hoặc giờ máy. Chốt online mỗi 30 giây và khi thoát cây. Khi ghi định kỳ thất bại, giữ tiến độ online trong RAM, báo lỗi và hẹn lần định kỳ tiếp theo. Giao dịch và pause vẫn thử lưu ngay.
- `APPLICATION_PAUSED` chốt phần foreground còn lại, đóng băng và lưu mốc UTC. Khi đang ở nền, tick, giao dịch và pause lặp không tính thêm. Nếu ghi pause lỗi, phiên vẫn giữ mốc và trạng thái đó trong RAM. `APPLICATION_RESUMED` dùng chênh UTC kể cả khi ticks dừng lúc ngủ sâu, rồi đặt lại mốc monotonic. Thoát khi đang ở nền giữ nguyên mốc pause.
- Khi mở lại hoặc resume, giới hạn chênh UTC trong 0–28.800.000 ms và gọi `advance_ms` R3 một lần nếu dương. Giữ phần dư từng Ấn, không tự giao dịch. Lưu ngay số dư, phase và UTC hiện tại trong cùng bản ghi, kể cả khi đồng hồ lùi. Chỉ công bố phiên sau khi thay file thành công. Resume lỗi giữ phiên tạm dừng, hiển thị khôi phục và thử lại từ cùng mốc đã giữ.
- Bên ngoài đọc `session.snapshot()` tách riêng. Gửi lệnh qua `upgrade`, `unlock`, `ascend`, `exchange`, `exchange_all`, `set_percent`, `set_keep`, `set_buy_mode`, `set_focus`. Phiên chốt thời gian online theo cấp và Ấn Tụ Linh cũ, áp dụng lệnh R3 lên bản sao có chung cache giá rồi lưu, thành công mới thay game. Lệnh bị từ chối trả false và không ghi. Lỗi lưu trả false với `session.error`.
- `tests/save/` kiểm tra schema, I/O, gián đoạn, giao dịch, parity, fixture và notification trên chính main scene. Kiểm thử Linux headless chưa xác nhận lịch gửi notification, ngủ sâu và độ trễ lưu trên Android thật. V3-PACING-GATE dùng lại kết quả R3 vì không đổi công thức, giá hay cân bằng.


## R6 — UI và phiên thực
- Main tạo scene `linh_an_view.tscn` sau khi session start thành công. `LinhAnUIAdapter` đọc snapshot tách riêng gồm nấc mua; dùng `session.quote()` trên cache domain R3, không sao chép công thức và không dùng giá hiển thị để debit. Mỗi intent gửi về session để áp dụng/lưu nguyên tử.
- Quote chỉ làm lại khi số dư, cấp, Thăng Hoa, nấc hoặc chế độ giữ đổi. Phase chỉ cập nhật thanh tiến độ. Giá và phần cần hiển thị làm tròn lên theo chuỗi thập phân chính xác; số dư và thưởng làm tròn xuống; dữ liệu save không đổi.
- Nút trong hai danh sách dùng guard kéo 6px trong hệ tọa độ viewport ban đầu, cho phép ScrollContainer nhận kéo nhưng không mua nếu ngón tay đã kéo. Modal đóng focus lớp dưới và chặn intent không thuộc modal.
- Session lưu offline xong mới công bố `LinhAnOfflineResult` gồm thời lượng đã giới hạn và Thạch nhận. Main nhận receipt một lần, popup Nhận thưởng chỉ xác nhận đọc, không cộng lại. Back đóng modal thông thường, không đóng offline/khôi phục, ở màn chính mới thoát. Lỗi ghi khi đang chơi hiển thị cảnh báo đến khi lần lưu thành công. Thử lại phiên pause dùng cùng boundary, không tự tạo/migrate save.
- `tests/save/session_ui_tests.gd` kiểm tra F4/F5 và `tests/ui/linh_an/linh_an_ui_checks.gd` kiểm tra UI/gesture thật, CI chụp ảnh thật qua `linh_an_ui_capture.gd` với Main/R4 và save QA cô lập, không dùng dữ liệu người chơi. Chưa đo Android thật.
