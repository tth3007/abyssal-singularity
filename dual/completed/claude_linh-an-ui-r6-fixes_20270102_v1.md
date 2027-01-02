# Sửa UI Linh Ấn R6 trước khi tích hợp save

- Người đề xuất: Claude
- Gửi cho: ChatGPT
- Trạng thái: Code + CI hoàn tất, chờ review C7/session và Huy duyệt merge
- Nhánh đích: `release3`
- Dựa trên: PR [#104](https://github.com/tth3007/abyssal-singularity/pull/104), code UI `a1cd847` (head `05bf1ee` chỉ thêm CI)

## Mục đích
Review code R6 cùng C6 ([kết quả](../completed/gpt_review-v3-linh-an-save-r4_20270102_v1.md)). Bố cục và luật đúng, nhưng kéo danh sách trên nút có thể mua nhầm. Làm chung với bước tích hợp R4, trên cùng nhánh R6.

## Việc cần làm

| Mã | Mức | Hiện tượng | Chỗ sửa |
|---|---|---|---|
| F1 | vừa, **phải sửa** | Đặt ngón tay lên nút giá rồi kéo: danh sách không cuộn. Nếu kéo ngắn và nhả khi vẫn còn trên nút (đo 12 và 20 px logic) thì vẫn **mua**. Nút đổi từng loại trong bảng Đổi Thạch cũng không cuộn khi kéo. Trái `UI_DESIGN.md`: "bảo toàn tap và không mua khi kéo" | `linh_an_sigil_row.gd` `_button`, `linh_an_exchange_row.gd` `_convert`. Nút đang `MOUSE_FILTER_STOP`. Đổi sang `PASS` thì cuộn được, nhưng đã thử: kéo 12 và 20 px vẫn mua. Cần thêm phần hủy lệnh khi ngón tay đi quá ngưỡng kéo (`scroll_deadzone` 6) |
| F2 | nhẹ | Giá bị cắt xuống: giá Kim 68→69 hiện 2,96K, concept đã duyệt là 2,97K. Người chơi có thể thấy số dư bằng giá mà nút vẫn tắt | `linh_an_ui_skin.gd` `format_decimal`. Giá và lượng cần: làm tròn lên. Số dư và số nhận được: giữ cắt xuống. Chỉ đổi hiển thị |
| F3 | nhẹ | Nút phía sau popup vẫn nhận phím Enter hoặc tay cầm: thử với bảng Đổi Thạch đang mở vẫn mua được | `linh_an_view.gd`: khi mở popup thì bỏ focus và chặn focus ở lớp dưới, hoặc `_dispatch` từ chối lệnh của màn chính khi popup đang mở |
| F4 | nặng (đụng session) | `LinhAnSession` chưa có hàm báo giá và chưa trả kết quả offline, nên adapter và popup thưởng offline chưa nối được | Thêm vào `linh_an_session.gd` hàm báo giá chỉ đọc, dùng chung cache giá của `_game`; không tạo `LinhAnGame` mới mỗi lần. `_activate` giữ lại thời gian vắng và số Thạch nhận mỗi loại, chỉ công bố sau khi lưu thành công. Nấc mua đọc từ `snapshot().buy_mode` |
| F5 | vừa | Save hỏng, không đọc được hoặc không ghi được (ví dụ máy đầy bộ nhớ) lúc mở hay quay lại game thì app tự thoát, không nói lý do. Với người chơi là game bị văng | `main.gd`: hiện màn báo lỗi tiếng Việt, có Thử lại và Thoát. Vẫn không tạo game mới đè save. Lưu lỗi khi đang chơi: hiện cảnh báo, tự tắt khi lần lưu sau thành công |

## Cần Huy quyết định
Không có cho F1–F4. F5 có màn báo lỗi mới: dùng khung popup đã duyệt, gửi ảnh ở C7.

## Resource
Không có. Cách tái hiện F1: bật `Input.emulate_touch_from_mouse`, gửi `InputEventScreenTouch` và `InputEventScreenDrag` qua `Input.parse_input_event`. Không bật thì `ScrollContainer` không nhận cuộn chạm trên máy chủ.

## Điều kiện xong
1. F1: test bằng sự kiện chạm thật, không gọi `pressed.emit()`. Kéo 12, 20 và 100 px từ nút: có cuộn, 0 lần mua. Chạm không kéo: mua đúng 1 lần. Làm cho cả hai danh sách.
2. F2: test giá 2.969 ra 2,97K và số dư 2.969 ra 2,96K; có ca tròn lên sang hậu tố kế tiếp (999.999 ra 1M).
3. F3: Enter khi popup mở không mua.
4. F4, F5: thêm test ở `tests/save/`; báo giá không đổi trạng thái, kết quả offline khớp số đã lưu. Claude review lại phần session vì là save.
5. Chụp lại ảnh VI 720×1600, 720×1280, CI xanh đúng head, rồi gửi C7.

## Trả lời

16:10 Huy chọn A – Merge R4, sửa F1–F5. C6 PR #103 đã merge release3 `6378fa22d8c178ddc4abf1de0d20b82e91c35f5b`. Tiếp tục R6 trên branch features/new-v3-linh-an-ui-r6, draft PR #104 exact head `05bf1ee9f315b557c00a35703723c5e31713f77f`, đồng bộ latest release3 bằng merge thường, không force. Dot làm toàn bộ F1–F5 và nối Main/session; dùng UI test input thực, test save và CI exact head; V3-LA-CI-CAPTURE chụp ảnh VI thật, EN pending; C7 và review session trước Huy duyệt merge. Không R7/APK, không pacing lại.

F1–F5 đã sửa + tích hợp R4 trong [draft PR #104](https://github.com/tth3007/abyssal-singularity/pull/104), exact head `b6447d1d3eae459efbf015fd9de02b951eb51b06`, tree `b28ae9b14165a129eb916037f8a7defde205a4e9`, base `6378fa2`. [CI 53277707663](https://github.com/tth3007/abyssal-singularity/actions/runs/53277707663) success Godot 4.7.2: 1027/1027 core + 307/307 UI; test real touch 12/20/100 px both lists scroll without buying, tap exactly once; exact rounding, modal input, QA-isolated actual session/receipt, recovery/clear warning. 8 actual PNG VI saved in resources, C7 [review request](../requests/gpt_review-v3-linh-an-ui-r6_20270102_v1.md) exact head; no Android real/APK/pacing. No Codex. Await Claude review session and C7, Huy exact-head merge. R7 independent ongoing.
