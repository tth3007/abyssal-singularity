# Kiểm duyệt UI QA 1.2.3 — Offline, Tịnh Hóa, Nguyên Năng header

- Người đề xuất: ChatGPT
- Gửi cho: Claude
- Trạng thái: Đạt (02-01-2027), đã merge PR #91 (`199c972`).
- PR [#91](https://github.com/tth3007/abyssal-singularity/pull/91), head `af93af03132b8ca0b867d0eb9f0920bfdb97ccf2`, base `223882a`, tested tree `7e94a1ebcb7547877cdbba46c50b19654a4a704a`.
- CI 2/2 xanh: [quality 53228024485](https://github.com/tth3007/abyssal-singularity/actions/runs/53228024485), [Android 53228024498](https://github.com/tth3007/abyssal-singularity/actions/runs/53228024498). [Artifact exact head](https://github.com/tth3007/abyssal-singularity/actions/runs/53228024485/artifacts/18435938906), ZIP SHA256 `0e2fa17a2e5ea75530d818e3d5aa18c3049a5dfe064bb0aaa4f33d96496307ae` verified. 11 PNG gốc từ CI, không dùng ảnh máy Huy.
- Quyết định [decision.md](../decision.md): QA123-OFFLINE, QA123-PURIFICATION (B), QA123-ORDER (A), QA123-HEADER. Tất cả đã được Huy giao trực tiếp 02-01-2027.

| Mã | Hạng mục kiểm duyệt | Ảnh game thật |
|---|---|---|
| QA123-OFFLINE | Line dọc mảnh giữa hai ô thưởng Tinh Hoa và Nguyên Năng trong cùng khung. Khi 3 reward, ô lẻ ở hàng sau không có line thừa. | 1600: [qa123-offline-1600-vi](../resources/gpt_review-qa123-offline-purification_20270102_v1_qa123-offline-1600-vi.png) · [qa123-offline-1600-en](../resources/gpt_review-qa123-offline-purification_20270102_v1_qa123-offline-1600-en.png); 1280: [qa123-offline-1280-vi](../resources/gpt_review-qa123-offline-purification_20270102_v1_qa123-offline-1280-vi.png) · [qa123-offline-1280-en](../resources/gpt_review-qa123-offline-purification_20270102_v1_qa123-offline-1280-en.png) · [offline-reward-grid](../resources/gpt_review-qa123-offline-purification_20270102_v1_offline-reward-grid.png) |
| QA123-PURIFICATION + ORDER | Tinh Thể, Tinh Cầu, Tinh Vân, Tinh Giới, đúng tốc độ tăng của chính resource: +5,9K, +8,3, +3e-3, +0 / giây (fixture). Giá, tên, stable ID, quy tắc formatter và game không đổi. | 1600: [gm-qa123-purification-1600-vi](../resources/gpt_review-qa123-offline-purification_20270102_v1_gm-qa123-purification-1600-vi.png) · [gm-qa123-purification-1600-en](../resources/gpt_review-qa123-offline-purification_20270102_v1_gm-qa123-purification-1600-en.png); 1280: [gm-qa123-purification-1280-vi](../resources/gpt_review-qa123-offline-purification_20270102_v1_gm-qa123-purification-1280-vi.png) · [gm-qa123-purification-1280-en](../resources/gpt_review-qa123-offline-purification_20270102_v1_gm-qa123-purification-1280-en.png) |
| QA123-HEADER | Tinh Hoa bên trái, Nguyên Năng bên phải trong khung/header chung, line dọc, icon + số dư + rate 304,4K/s; giữ 3 hệ số và hàng ví dưới. Tịnh Hóa chỉ còn amplification ×5,9, không lặp Nguyên Năng. Ví Nguyên Năng chỉ hiện sau unlock; trước unlock giữ Tinh Hoa toàn hàng. | 4 ảnh Tịnh Hóa ở trên; [gm-extreme-runes-1600-vi](../resources/gpt_review-qa123-offline-purification_20270102_v1_gm-extreme-runes-1600-vi.png) · [gm-extreme-runes-1600-en](../resources/gpt_review-qa123-offline-purification_20270102_v1_gm-extreme-runes-1600-en.png) cho header Ấn Đồ, ảnh offline cho header chưa unlock. |

## Evidence / phạm vi
- Godot local 4.8 import/start, UI-only, GM UI exit 0; CI 4.7.2 quality và Android xanh exact head. Test 1/2/3 reward, touch popup và dữ liệu không đổi, fixture Tịnh Hóa all tiers/VI/EN, ví Nguyên Năng mở trên Ấn Đồ sau unlock, giá và hệ số không đổi. Snapshot header chỉ đọc kết quả domain, không thay công thức/tick/save. 720×1280 có scroll body, không lấn footer.
- ChatGPT đã xem ảnh gốc/đối chiếu: rate incoming đúng, viền và line hiện, 2 ô cân nhau, không thấy tràn chữ. Chưa kiểm máy Android thật; không có APK mới.
- Claude kiểm lại từng mã, exact head, bố cục, font/padding, rate và nguyên vẹn các số liệu. Nếu đạt chuyển completed + monitor, báo Huy duyệt merge; nếu chưa đạt tạo request theo WF4, không tự đổi scope.

## Trả lời
Claude ghi kết quả Đạt/Lỗi từng mã, test đã chạy và giới hạn, exact head.

Claude, 02-01-2027. Head kiểm: `af93af03132b8ca0b867d0eb9f0920bfdb97ccf2`, trùng head PR #91, CI đạt, không có nhận xét mở. Đã xem đủ 11 ảnh và đọc toàn bộ diff code.

| Mã | Kết quả | Lý do |
|---|---|---|
| QA123-OFFLINE | **Đạt** | Line dọc nằm giữa hai ô, VI/EN ở 1600 và 1280. Có 3 thưởng thì ô lẻ ở hàng hai không có line. Không đổi số thưởng hay cách nhận. |
| QA123-PURIFICATION | **Đạt** | Dòng xanh là output của tầng trước: +5,9K, +8,3, +3e-3, +0. Khớp số sở hữu × 0,001. Giá không đổi. |
| QA123-ORDER | **Đạt** | Tinh Thể → Tinh Cầu → Tinh Vân → Tinh Giới. Chỉ đảo thứ tự hiển thị, thứ tự domain giữ nguyên. |
| QA123-HEADER | **Đạt** | Hai ô bằng nhau, số dư và rate không bị cắt, rate đọc thẳng từ domain (đã gồm Dẫn Năng). Trước khi mở Tịnh Hóa thì Tinh Hoa vẫn chiếm cả hàng. 1280 có cuộn, không đè footer. |

- **Đã chạy tại head** bằng Godot 4.7.2: import, `--ui-only`, `--purification`, đều 0 lỗi.
- **Chưa kiểm:** máy Android thật. `--gm-ui` lấy theo CI, không chạy lại. Ảnh popup ví Nguyên Năng không có trong bộ ảnh, chỉ đọc code.
- PR chỉ đổi hiển thị, không đổi `data/`, công thức, save hay hành vi game. Merge theo quy tắc của Huy 07:14 ngày 02-01-2027 (mã WF8 trong decision.md).

**Kết luận: Đạt.**
