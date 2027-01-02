# Code Quality — Core V3

R1 bootstrap, kiểu số lớn và test runner đã merge. R2 kiểm schema lúc tải config JSON. CI chỉ release3, giữ hash manifest và cây asset của R5; Godot import/start/runner phải thành công, error/warning làm đỏ job. Không xuất APK hoặc thay CI V1/V2.

V3-CI-R2: chỉ cho phép `.gd`/`.tscn` và sidecar `.uid` trong `scripts/`, `scenes/`, `tests/`, JSON hợp lệ trong `data/`; giữ docs/metadata đã biết, không thư mục lạ, autoload, export presets. Không bỏ validation để làm CI xanh. Các module tiếp theo giữ typed GDScript, modular/DI, validation, tests biên/hồi quy theo contract. Chỉ triển khai đúng phạm vi Huy đã duyệt; không dùng kết quả lịch sử V2.
