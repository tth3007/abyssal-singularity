# Linh Ấn R7 — GM/QA independent modules

Phạm vi R7 đã được Huy chốt: công cụ cho bản QA V3, giữ một tiến trình QA duy nhất, không chuyển save giữa các profile, không sử dụng save V1/V2. Public không có lối vào GM.

## Module và tích hợp sau R6

- `scripts/qa/linh_an/linh_an_qa_store.gd`: kế thừa `LinhAnStore`, luôn profile `qa` ở `user://core_v3/qa`. Chỉ thêm root riêng `user://r7-test-<pid>-<nonce>/qa` cho harness; không cho chọn profile/đường dẫn khác. Read/write xác minh lại namespace trước khi vào store R4, dùng cơ chế file tạm + verify + backup + atomic rename cũ.
- `LinhAnQaSession`: phiên chơi bình thường kế thừa `LinhAnSession`, constructor nhận đúng kiểu `LinhAnQaStore`. Main QA sau Huy chốt cờ đóng gói tạo một instance QA ngay từ composition root, dùng nó cho mọi gameplay lẫn GM. Main public tiếp tục phiên real thông thường và không tạo GM. Không tạo store/session thứ hai khi mở GM.
- Các lệnh GM: `set_essence(value)`, `set_stones(id, value)`, `set_wallet(essence, balances)` (toàn bộ 9 khóa), `set_progress(id, level, ascensions)`, `open_all_sigils()`, `prepare_kim_ascension()`, `advance_online_ms(elapsed)`, `simulate_offline_ms(elapsed)`, `reset_qa()`. Số lớn canonical, không ép float. Ấn khóa không có Thạch, mở theo prefix; reset là cách duy nhất khóa lại. Preset mở 9 Ấn chỉ mở các hàng chưa mở; preset Kim dùng đúng quote domain hiện tại, không tự Thăng Hoa, không hạ số dư.
- Mọi lệnh GM làm trên staged copy (kể cả phần foreground chờ xử lý); validate `LinhAnState.is_valid()` rồi dùng `_save` R4. I/O lỗi không publish state hoặc mốc monotonic mới. Tua ngoại tuyến gọi cùng `_activate` với UTC mô phỏng, clamp 8 giờ; không chỉnh đồng hồ máy. Khi ghép R6, receipt committed được giữ bởi `LinhAnSession`, Main tiêu thụ như resume thật.
- `LinhAnQaView.bind(config, qa_session)` nhận cùng phiên đang chơi; 3 tab VI, input trống, confirm reset, kéo không kích hoạt hành động. Signals `state_changed` (refresh game), `close_requested` (đóng GM), `offline_simulated` (đóng GM và lấy receipt offline R6). `handle_back()` đóng đúng một lớp. Entry icon GM nhỏ trong Cài đặt QA-only và kết nối main sẽ ghép sau R6, không tự bật trong public.

## Kiểm thử độc lập

Godot 4.7.2 và GL Compatibility, dùng XDG_DATA_HOME tuyệt đối trống trước khi chạy (không test với save người chơi):

```sh
export XDG_DATA_HOME="$(mktemp -d)"
godot --headless --import
godot --headless --script res://tests/qa/linh_an_qa_checks.gd
godot --headless --script res://tests/qa/linh_an_qa_ui_checks.gd
```

Khi có renderer, chụp 3 tab + confirm reset ở 720×1600 và 720×1280 bằng `res://tests/qa/linh_an_qa_capture.gd -- <output-dir>`. Chưa nối Main/cờ đóng gói; ảnh harness không thay cho ảnh game thật tích hợp. Không đổi CI, asset hoặc giá/công thức; không cần chạy pacing end-to-end. Sau R6 merge ghép Main/session, test rollback và offline receipt cùng CI exact-head.
