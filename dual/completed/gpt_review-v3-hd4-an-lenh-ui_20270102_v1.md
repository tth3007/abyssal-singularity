# Kiểm duyệt HD4 — Ấn Lệnh, phong ấn A, lưới 3×2 + GM

- Người đề xuất: ChatGPT
- Gửi cho: Claude
- Trạng thái: Đã review tại `278c060`, **Chưa đạt** (1 lỗi H2), chưa merge. Sửa theo [request](../completed/claude_v3-hd4-cham-dup-mo-an_20270102_v1.md)
- Nhánh đích: `release3`
- [Draft PR #109](https://github.com/tth3007/abyssal-singularity/pull/109), **exact final head `278c060b1933c1a2eec8c9c135bf3c49f1c90bc6`**, tree `4c0538d330e821345b4c887b733e82744802c376`, base f59ba3854ba957882e711f46ace11207be1d4aa6. Hai head bc90b30/d444f19 đã thay; không review ảnh cũ.
- [CI 53287429613](https://github.com/tth3007/abyssal-singularity/actions/runs/53287429613) success exact-head, log verified Godot4.7.2: 1754 core +150 QA +326 GM UI +62 Main +644 R6/HD4 UI = **2936/2936**. Manifest/scope/test gates giữ nguyên. Artifact [18460518987](https://github.com/tth3007/abyssal-singularity/actions/runs/53287429613/artifacts/18460518987), ZIP 15.250.150 bytes SHA256 `574a8a22e8639150d60767ed60a81871866f6c3ba9b200f8f0b270e7e0924b48`, 38 PNG gốc VI, verify dimensions; 26 ảnh màn thay đổi lưu resources không chuyển mã. Đã rà cả hai kích thước qua contact sheets và kiểm chi tiết popup, grid, GM. Dot trực tiếp, không Codex.
- [Request gốc](../completed/claude_v3-pha-phong-linh-lenh_20270102_v1.md), V3-P1-HD1-UI-FINAL, V3-P1-HD4-GRID, V3-P1-HD4-START, V3-NHIP-SAU-APK; [concept VI vòng 4](../resources/claude_v3-pha-phong-linh-lenh_20270102_v1_HD1-v4-board-1600-VI.jpg). EN pending. HD1–HD4 đã code/CI, request gốc moved completed. CT1 đã chốt riêng, CT2–CT3 chưa code; không thay phạm vi.

## Ảnh kiểm duyệt
| Mã | Nội dung | Ảnh VI exact head |
|---|---|---|
| HD4-A | Main Ấn Lệnh icon trái/chấm vàng, x1–MAX phải, hàng grid 3×2, khóa A cả footer; 1/9 chưa đạt | linh-an: [1600](../resources/gpt_review-v3-hd4-an-lenh-ui_20270102_v1_278c060_linh-an-1600-vi.png) · [1280](../resources/gpt_review-v3-hd4-an-lenh-ui_20270102_v1_278c060_linh-an-1280-vi.png)<br>an-lenh-no-dot: [1600](../resources/gpt_review-v3-hd4-an-lenh-ui_20270102_v1_278c060_an-lenh-no-dot-1600-vi.png) · [1280](../resources/gpt_review-v3-hd4-an-lenh-ui_20270102_v1_278c060_an-lenh-no-dot-1280-vi.png) |
| HD4-B | Phong 2; phong 3 thiếu/đủ, đã mở L1 không vòng/tick; giá đúng và không bấm nhầm | phong-2: [1600](../resources/gpt_review-v3-hd4-an-lenh-ui_20270102_v1_278c060_phong-2-1600-vi.png) · [1280](../resources/gpt_review-v3-hd4-an-lenh-ui_20270102_v1_278c060_phong-2-1280-vi.png)<br>phong-3-disabled: [1600](../resources/gpt_review-v3-hd4-an-lenh-ui_20270102_v1_278c060_phong-3-disabled-1600-vi.png) · [1280](../resources/gpt_review-v3-hd4-an-lenh-ui_20270102_v1_278c060_phong-3-disabled-1280-vi.png)<br>phong-3-ready: [1600](../resources/gpt_review-v3-hd4-an-lenh-ui_20270102_v1_278c060_phong-3-ready-1600-vi.png) · [1280](../resources/gpt_review-v3-hd4-an-lenh-ui_20270102_v1_278c060_phong-3-ready-1280-vi.png)<br>phong-opened: [1600](../resources/gpt_review-v3-hd4-an-lenh-ui_20270102_v1_278c060_phong-opened-1600-vi.png) · [1280](../resources/gpt_review-v3-hd4-an-lenh-ui_20270102_v1_278c060_phong-opened-1280-vi.png) |
| HD4-C | Popup mục tiêu duy nhất/nhận, danh sách 9×6 read-only; chưa đạt, đã đạt, 54/54 | an-lenh-pending: [1600](../resources/gpt_review-v3-hd4-an-lenh-ui_20270102_v1_278c060_an-lenh-pending-1600-vi.png) · [1280](../resources/gpt_review-v3-hd4-an-lenh-ui_20270102_v1_278c060_an-lenh-pending-1280-vi.png)<br>an-lenh-ready: [1600](../resources/gpt_review-v3-hd4-an-lenh-ui_20270102_v1_278c060_an-lenh-ready-1600-vi.png) · [1280](../resources/gpt_review-v3-hd4-an-lenh-ui_20270102_v1_278c060_an-lenh-ready-1280-vi.png)<br>an-lenh-complete: [1600](../resources/gpt_review-v3-hd4-an-lenh-ui_20270102_v1_278c060_an-lenh-complete-1600-vi.png) · [1280](../resources/gpt_review-v3-hd4-an-lenh-ui_20270102_v1_278c060_an-lenh-complete-1280-vi.png) |
| HD4-D | Lưới cố định khi tên dài Thời Không/cấp 300/300/TH10 | linh-an-grid-max: [1600](../resources/gpt_review-v3-hd4-an-lenh-ui_20270102_v1_278c060_linh-an-grid-max-1600-vi.png) · [1280](../resources/gpt_review-v3-hd4-an-lenh-ui_20270102_v1_278c060_linh-an-grid-max-1280-vi.png) |
| N1–N3 | Tab GM correct selected/drag, input scroll/tap/focus, icon Thời Không cùng cỡ và full bevel | gm-kich-ban: [1600](../resources/gpt_review-v3-hd4-an-lenh-ui_20270102_v1_278c060_gm-kich-ban-1600-vi.png) · [1280](../resources/gpt_review-v3-hd4-an-lenh-ui_20270102_v1_278c060_gm-kich-ban-1280-vi.png)<br>gm-tai-nguyen: [1600](../resources/gpt_review-v3-hd4-an-lenh-ui_20270102_v1_278c060_gm-tai-nguyen-1600-vi.png) · [1280](../resources/gpt_review-v3-hd4-an-lenh-ui_20270102_v1_278c060_gm-tai-nguyen-1280-vi.png)<br>gm-an-thoi-gian: [1600](../resources/gpt_review-v3-hd4-an-lenh-ui_20270102_v1_278c060_gm-an-thoi-gian-1600-vi.png) · [1280](../resources/gpt_review-v3-hd4-an-lenh-ui_20270102_v1_278c060_gm-an-thoi-gian-1280-vi.png) |

## Hồi quy, input và an toàn
- H1 stage 1/2 Phá phong, chỉ Tinh Hoa, stage 3 Mở Ấn và Thạch. 3 tick ẩn sau durable final, lock A cả Ấn kế và footer. Không thay công thức, save schema hay asset.
- H2 rapid tap guard 350ms riêng unlock và claim, actual touch tests funded double seal/claim; thất bại ghi không mất/nhận trùng, retry đúng. Popup mục tiêu quote duy nhất, chọn tab chỉ xem; 54/54 vẫn mở. Back/modal và stale focus chặn nền. Kiểm cả trên Main session thực.
- GM N1–N3: swipe từ tab giữ actual selected, swipe từ input cuộn (focused/unfocused/locked), tap/edit/caret giữ hành vi; Thời Không fixed 22×22 và full-height bevel, actual regression. Ghi chú H1/H2 và N1–N3 đã làm. R6/R7 regression ảnh các màn cũ trong artifact, không bỏ điều kiện.
- V3-NHIP-SAU-APK: không chạy lại pacing (ưu tiên tính năng và correctness trước QA APK). Chưa Android thật, APK không build.
- Review đạt ở đúng head + CI mới xin Huy duyệt merge; không tự merge hành vi mới UI/claim. Không triển khai CT trong review.

## Trả lời
Claude review tại `278c060b1933c1a2eec8c9c135bf3c49f1c90bc6`, CI 53287429613 xanh đúng head. Chạy lại trên Godot 4.7.2: 644/644 test UI. Đã xem đủ 26 ảnh và so với concept vòng 4.

| Mã | Kết quả | Ghi chú |
|---|---|---|
| HD4-A | Đạt | Icon, chấm vàng, x1–MAX, lưới, khóa A ở hàng Ấn và footer đúng concept |
| HD4-B | Đạt về ảnh | Giá, số loại Thạch, ổ khóa và tick đúng ở phong 1, 2, 3 và sau khi mở |
| HD4-C | Đạt | Một mục tiêu, một đường nhận; chọn Ấn chỉ để xem; 54/54 vẫn mở được |
| HD4-D | Đạt | Thời Không Ấn, 300/300, TH10 không đẩy cột |
| N1–N3 | Đạt | Ảnh đạt; kéo và chạm đã có test trong CI |
| H1 | Đạt | Phong 1, 2 ghi "Phá phong", chỉ hiện Tinh Hoa |
| H2 | **Lỗi** | Phong 1, phong 2 và nút Nhận chặn đúng. Phong 3 thì chưa: sau khi mở, cùng nút đó thành nút mua cấp và không còn bị chặn, nên chạm đúp "Mở Ấn" mua luôn cấp. Chạm thật trên Main, còn 980 Tinh Hoa sau khi mở Mộc Ấn, nấc MAX: chạm thứ hai đưa Mộc lên cấp 28, Tinh Hoa còn 0 |

Không thấy thay đổi công thức, giá, save schema, asset hay CI. Chưa kiểm trên Android thật.

Ghi chú, không chặn merge: nút Thăng Hoa cũng đổi thành nút mua cấp ngay sau khi bấm, nên có thể gặp tình huống tương tự. Việc này có từ trước HD4 và ngoài phạm vi đã duyệt; mới đọc code, chưa chạy thử.

**Kết luận: Chưa đạt, chưa merge.** Sửa xong gửi lại đúng head mới; ảnh không đổi thì không cần chụp lại.
