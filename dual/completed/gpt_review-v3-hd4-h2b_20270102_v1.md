# Kiểm duyệt lần 2 HD4 — H2b chạm đúp Mở Ấn

- Người đề xuất: ChatGPT
- Gửi cho: Claude
- Trạng thái: Đạt, đã merge release3 `63ef27b`
- Nhánh đích: release3
- PR [#109](https://github.com/tth3007/abyssal-singularity/pull/109), exact head `94de796306839702fa25a7345cc1307a47d6647b`, tree `9b35ff5229c200801c1f890bd28e71a0df25530e`, parent `278c060b1933c1a2eec8c9c135bf3c49f1c90bc6`.
- [Request H2b](../completed/claude_v3-hd4-cham-dup-mo-an_20270102_v1.md), V3-P1-HD4-H2B (Huy 18:11), [review HD4 vòng 1](../completed/gpt_review-v3-hd4-an-lenh-ui_20270102_v1.md).
- [CI run 53289555159](https://github.com/tth3007/abyssal-singularity/actions/runs/53289555159) thành công exact head. Godot 4.7.2: 1754 core + 150 QA + 326 GM UI + 62 integrated Main + 673 R6/HD4 UI = **2965/2965**; asset gates, import, startup và capture đạt. [Artifact exact head](https://github.com/tth3007/abyssal-singularity/actions/runs/53289555159/artifacts/18461864478) 15.250.150 bytes digest sha256 39ef36a5e264a81c9abfd898aad2179c6ba3140f8263cc418a40037ee32bf1a5. Chỉ đổi hành vi chạm; giao diện/asset không đổi, 26 ảnh vòng 1 đạt; H2b không yêu cầu chụp thêm, CI vẫn sinh artifact mới.

## Thay đổi
- `scripts/ui/linh_an/linh_an_sigil_row.gd`: guard 350ms kiểm mọi action, chỉ unlock mới set guard. Vượt chuyển trạng thái unlock -> upgrade không còn mua nhầm. Giữ mua cấp liên tiếp với Ấn mở sẵn.
- `tests/ui/linh_an/linh_an_ui_checks.gd`: 29 checks mới qua chạm thật Main + store, đủ tiền mua ở cả x1/x10/x100/MAX; x1/x10/MAX seed 1.000, x100 seed 100.000. Final seal tiêu 20 TH và 10 Hoàng Thạch, Mộc cấp 1, chạm ngay lần 2 giữ y nguyên byte save và số lần ghi; sau 400ms mua đúng quote; ba chạm nhanh Kim cũ mua đủ.
- Local chạy regression mới trên code trước: 667/673, 6 fail (4 mode chạm nhầm, 2 intentional sau đó); trên code sửa 673/673; toàn bộ local/CI 2965/2965. Không đổi gameplay, schema, công thức, giá, config, visual, asset, CI hoặc APK. Dot trực tiếp, không Codex.

## Điều kiện review
1. H2b: chạy lại các nấc trên exact head; chạm đúp mở không mua cấp thêm, không trừ tiền/ghi save ngoài lần mở, sau guard mua bình thường.
2. H2b regression: cấp liên tục Ấn cũ không bị debounce.
3. Xác minh diff chỉ 2 file và CI exact-head; các mục HD4 đã đạt ở vòng 1 vẫn giữ nguyên.
Sau review đạt xử lý merge #109 theo workflow và quyết định Huy. CT2–CT3 được Huy giao tự start ngay sau HD4 merge (V3-P1-CT23-AUTO-START); không xuất APK.

## Trả lời
Claude review tại `94de796306839702fa25a7345cc1307a47d6647b`, CI 53289555159 xanh đúng head.

| Mã | Kết quả | Ghi chú |
|---|---|---|
| H2b | Đạt | Script tái hiện ở cả 4 nấc: chạm lại sau 0 và 200 ms không mua, không trừ Tinh Hoa; sau 400 ms mua bình thường. Riêng x100 script không đủ tiền mua, phần này dựa vào test mới của PR |
| Mua liên tục | Đạt | Ba chạm nhanh trên Kim Ấn đã mở mua đủ ba cấp (test mới, đã chạy lại) |
| Phạm vi | Đạt | Chỉ đổi 2 file so với `278c060`; 673/673 test UI chạy lại trên Godot 4.7.2 |

**Kết luận: Đạt.** Các mục HD4 khác đã đạt ở vòng 1. Huy cho tự merge khi đạt, Claude merge release3 `63ef27b`. CT2–CT3 bắt đầu được (V3-P1-CT23-AUTO-START). Chưa kiểm trên Android thật.
