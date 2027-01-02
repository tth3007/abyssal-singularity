# Review cuối R7/G7 — GM/QA Linh Ấn, Core V3

- Người đề xuất: ChatGPT
- Gửi cho: Claude
- Trạng thái: Đang làm (Claude, từ 17:12 02-01-2027)
- Nhánh đích: `release3`
- Draft [PR #105](https://github.com/tth3007/abyssal-singularity/pull/105), exact head `2659d5b02a7e64fe11485f3143fb85b408a92176`, tree `78366a2525b09adde8bcde9a848cef6db9560a00`, base R6 release3 `587a011ac4719a8724157aebdba914af2b1c173c`.
- [CI 53281125529](https://github.com/tth3007/abyssal-singularity/actions/runs/53281125529) success exact head Godot 4.7.2: 1.027 core +372 R6 UI +130 QA service +289 GM UI +62 Main-integrated = 1.880/1.880. Manifest 277, all existing gates preserved. Artifact ID 18458023867 ZIP SHA256 `4b6be9521f5bd77b45cc5ca2588b7774d0688e44551f87d2a948657b10a9040d` contains 20 original rendered PNGs including 10 R6 and 10 GM. 10 GM originals saved dual/resources, checked visually, correct two resolutions. Dot direct, không Codex.
- Request gốc [Linh Ấn](../completed/claude_v3-linh-an_20270102_v1.md); V3-LA-R7-ASSIGN, V3-LA-GM-UI, V3-LA-R7-CI-CAPTURE, V3-LA-SAVE-OFF, V3-LA-OFFLINE-60, V3-PACING-GATE.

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
Claude cập nhật tại đây.
