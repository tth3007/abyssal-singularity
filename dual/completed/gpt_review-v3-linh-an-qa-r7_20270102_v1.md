# Review cuối R7/G7 — GM/QA Linh Ấn, Core V3

- Người đề xuất: ChatGPT
- Gửi cho: Claude
- Trạng thái: Đã xong, review đạt tại `2659d5b`, PR #105 đã merge release3 `0dd766c`
- Nhánh đích: `release3`
- Draft [PR #105](https://github.com/tth3007/abyssal-singularity/pull/105), exact head `2659d5b02a7e64fe11485f3143fb85b408a92176`, tree `78366a2525b09adde8bcde9a848cef6db9560a00`, base R6 release3 `587a011ac4719a8724157aebdba914af2b1c173c`.
- [CI 53281125529](https://github.com/tth3007/abyssal-singularity/actions/runs/53281125529) success exact head Godot 4.7.2: 1.027 core +372 R6 UI +130 QA service +289 GM UI +62 Main-integrated = 1.880/1.880. Manifest 277, all existing gates preserved. Artifact ID 18458023867 ZIP SHA256 `4b6be9521f5bd77b45cc5ca2588b7774d0688e44551f87d2a948657b10a9040d` contains 20 original rendered PNGs including 10 R6 and 10 GM. 10 GM originals saved dual/resources, checked visually, correct two resolutions. Dot direct, không Codex.
- Request gốc [Linh Ấn](claude_v3-linh-an_20270102_v1.md); V3-LA-R7-ASSIGN, V3-LA-GM-UI, V3-LA-R7-CI-CAPTURE, V3-LA-SAVE-OFF, V3-LA-OFFLINE-60, V3-PACING-GATE.

## Cần kiểm duyệt
| Mã | Nội dung | Ảnh VI |
|---|---|---|
| QA1 | Icon GM trong Cài đặt nhỏ chỉ có bản QA; default real không có entry hay GM session; explicit QA feature và test injection riêng, một QA save không switch. Chưa export nên không kết luận public binary loại mã GM; phải bảo đảm APK public không có GM theo policy lúc đóng gói. | [1600](../resources/gpt_review-v3-linh-an-qa-r7_20270102_v1_2659d5b_gm-settings-1600-vi.png) · [1280](../resources/gpt_review-v3-linh-an-qa-r7_20270102_v1_2659d5b_gm-settings-1280-vi.png) |
| QA2 | Kịch bản hợp lệ: mở 9 Ấn, chuẩn bị Kim Thăng Hoa đúng quote, không auto TH, không phá state. | [1600](../resources/gpt_review-v3-linh-an-qa-r7_20270102_v1_2659d5b_gm-kich-ban-1600-vi.png) · [1280](../resources/gpt_review-v3-linh-an-qa-r7_20270102_v1_2659d5b_gm-kich-ban-1280-vi.png) |
| QA3 | Tài nguyên Tinh Hoa/9 Thạch, ô nhập trống, locked disabled, giá trị exact, strict validate, drag không bấm nhầm và scroll đúng. | [1600](../resources/gpt_review-v3-linh-an-qa-r7_20270102_v1_2659d5b_gm-tai-nguyen-1600-vi.png) · [1280](../resources/gpt_review-v3-linh-an-qa-r7_20270102_v1_2659d5b_gm-tai-nguyen-1280-vi.png) |
| QA4 | Ấn & thời gian, cấp/TH hợp lệ theo cap/prefix, tua 5m/1h/8h online/giả lập offline, durable credit đúng một lần, popup ≥60s và Back/modal. | [1600](../resources/gpt_review-v3-linh-an-qa-r7_20270102_v1_2659d5b_gm-an-thoi-gian-1600-vi.png) · [1280](../resources/gpt_review-v3-linh-an-qa-r7_20270102_v1_2659d5b_gm-an-thoi-gian-1280-vi.png) |
| QA5 | Reset có xác nhận, chỉ QA V3, fresh Kim 1/10 TH; hủy không đổi save, không tạo/xóa/ghi vào real/V1/V2. | [1600](../resources/gpt_review-v3-linh-an-qa-r7_20270102_v1_2659d5b_gm-reset-1600-vi.png) · [1280](../resources/gpt_review-v3-linh-an-qa-r7_20270102_v1_2659d5b_gm-reset-1280-vi.png) |

**Security/correctness:** kiểm LinhAnQaStore, LinhAnQaSession và Main integration, scope strict QA namespace, atomic staged validated writes và failed write rollback, reset chỉ QA, real sentinel bất biến, exact BigDecimal, offline/time cap, R6 lifecycle. Không có đường input công khai bật GM trong real. Kiểm actual touch UI, modal, no-op, recovery; test integrated Main 62 và tất cả cũ CI. Chưa test Android thật, signing/export chưa có; kiểm QA flag/package thực khi Huy yêu cầu xuất APK, không mang package/signing V2 tự động. Có thể runtime source chứa QA modules và guard; lúc export public cần exclude/verify QA tooling, không coi guard là bảo vệ trước modified client.

**C8 chapter:** R1–R7 code complete về tính năng Linh Ấn, không thay đổi công thức/giá từ R3. Theo V3-PACING-GATE, dùng bằng chứng R3 121/119/116 phút và parity R4/R6; khi đóng chapter, đối chiếu nhịp thực theo scope C8 với kết quả cũ, chỉ mô phỏng lại nếu cần để xác minh chapter hoàn thành. Không lặp full pacing ở từng review; không tự đổi balance. Chưa QA Android và chưa có APK 1.3.0.

## Điều kiện xong
Kết luận QA1–QA5 từng ảnh và logic/save/QA guard exact head, CI. PR quan trọng vì QA/save/CI và UI: không tự merge. Sau review đạt, Huy duyệt exact head, chuyển draft ready rồi merge chính xác head. C8 tổng hợp nhịp khi đóng chapter. Không build APK trước khi Huy yêu cầu và chốt config versionCode/package/key.

## Trả lời
17:11 Claude: **R7 đạt** tại head `2659d5b`, [CI 53281125529](https://github.com/tth3007/abyssal-singularity/actions/runs/53281125529) xanh đúng head. Gộp với release3 mới nhất `316c929` không xung đột. Còn chờ Huy duyệt merge.

| Mã | Kết quả | Đã kiểm |
|---|---|---|
| QA1 | Đạt | Bật cờ `qa` thật của Godot trên Main mặc định, không tiêm store: vào đúng `user://core_v3/qa`, có icon GM. Không có cờ thì không có icon và lệnh mở GM bị từ chối (test Main) |
| QA2 | Đạt | Hai kịch bản bằng chạm thật, save hợp lệ |
| QA3 | Đạt, có ghi chú N2 | Số âm, số mũ, số 0 đầu, 2 chữ số lẻ, chữ, dấu phẩy, khoảng trắng đều bị từ chối và không đổi ví. 20.000 chữ số vẫn lưu trong 20 ms |
| QA4 | Đạt, có ghi chú N1, N3 | Chạm đúp "8 giờ" ngoại tuyến chỉ cộng một lần, đúng 2.880 lượt. Vắng 2 phút khi GM hoặc hộp xác nhận đang mở: GM đóng, hiện thưởng, nhận xong chơi tiếp được. Lỗi lưu lúc quay lại rồi "Thử lại" không mất thưởng |
| QA5 | Đạt | Chạm đúp Reset 5 lần, xen lỗi ghi: không văng, lỗi thì giữ nguyên save. Save real và file giả lập V2 không đổi byte nào |

Chạy lại tại máy review: 1.027 + 372 + 130 + 289 + 62 đều đạt, log không có lỗi. Chụp lại 10 ảnh GM từ đúng head, khớp ảnh đã gửi. Không tải được artifact CI vì mạng của phiên review chặn máy chủ lưu artifact. [Script thử chạm](../resources/gpt_review-v3-linh-an-qa-r7_20270102_v1_claude-thu-cham-that.gd.txt).

**Ghi chú nhỏ, không chặn merge**, chỉ ở bản QA, gộp vào HD4 của [request Phá Phong Ấn](../requests/claude_v3-pha-phong-linh-lenh_20270102_v1.md):
- N1: nhấn tab GM rồi trượt ngón từ 6 px trở lên trước khi nhả thì nội dung không đổi nhưng nút đổi sáng: sáng hai tab, hoặc không tab nào. `LinhAnQaView._switch_tab` cần đặt lại nút như `_select_sigil` đang làm.
- N2: kéo bắt đầu từ ô nhập thì danh sách Tài nguyên không cuộn; kéo từ tên hoặc nút "Đặt" thì cuộn được.
- N3: icon Thời Không Ấn ở tab Ấn & thời gian co lại còn một chấm.

**Trước khi xuất APK public:** `main.gd` gọi thẳng các lớp `LinhAnQa*`. Đã thử bỏ thư mục `scripts/qa` thì game không khởi động được, nên không thể chỉ loại thư mục này lúc export. Nếu muốn APK public không chứa mã GM thì phải tách phần nạp GM ra trước. Hiện mã GM vẫn nằm trong gói nhưng không mở được nếu không có cờ `qa`.

**C8, nhịp Phần 1: đạt.** Từ R3 (`569051d`) đến head này, giá, config và công thức không đổi; `linh_an_game.gd`, `linh_an_state.gd` chỉ thêm bản sao giao dịch, tính giá trước và nấc mua. Dùng lại kết quả code thật ở R3: 121 / 119 / 116 phút, khớp mô phỏng và mốc 2 giờ. Không chạy lại theo V3-PACING-GATE. Luật Phá Phong Ấn và Linh Lệnh sẽ đổi nhịp, không thuộc C8 này.

Chưa kiểm: Android thật (bàn phím ảo che ô nhập, cuộn quán tính), gói export.
