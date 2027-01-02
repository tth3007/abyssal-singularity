# Kiểm duyệt CT4 + H3a/H3b — UI Cửu Cung, Tụ Linh, guard Thăng Hoa

- Người đề xuất: ChatGPT
- Gửi cho: Claude
- Trạng thái: Đạt, đã merge release3 `628f4d9`
- Nhánh đích: release3
- [Draft PR #111](https://github.com/tth3007/abyssal-singularity/pull/111) base `117ede7708646c525a71097a414bd0681c634d31`, **exact final head `593b15bc0411c6588e4859363a133cde90790aa8`**, tree `b815f8ac7a640db7b8461f3e316ea929018890f2`. Huy V3-P1-CT4-H3-START gộp [CT4](../completed/claude_v3-cuu-cung-tu-linh_20270102_v1.md) và [H3](../completed/claude_v3-cham-dup-thang-hoa_20270102_v1.md); CT1 concept VI đã chốt, CT2–CT3 merge #110.
- [CI 53294989361](https://github.com/tth3007/abyssal-singularity/actions/runs/53294989361) success exact head, Godot 4.7.2: 2061 core +152 QA +326 GM +62 Main +962 R6/CT4 UI = **3563/3563** (+287 so CT2–CT3). Asset manifest và ba cây pinned, import/startup/tests đạt; capture chỉ cảnh báo V-Sync đã được CI cho phép. [Artifact 18463434303](https://github.com/tth3007/abyssal-singularity/actions/runs/53294989361/artifacts/18463434303), 48 PNG đúng kích thước (720×1600/1280); ZIP 19.655.541 bytes, SHA256 `35612909a158f68feb2a11ef841d1a008bdfbe8dcaa6fb080e80d94892f7dc43`. 10 PNG CT4 gốc exact head lưu resources, kiểm bằng hash; đã rà hai contact sheets. Head cũ `0dde304` CI xanh nhưng superseded do cải thiện diamond và contrast modal. Không review ảnh cũ.
- Dot trực tiếp, không dùng quota Codex; không đổi contract/công thức, giá, save schema, asset, CI, V1/V2, APK hay pacing. Chưa thử Android thật. GM reset Kim đã có ở PR #110, giữ kiểm thử.

## Ảnh thật VI
| Mã | Trạng thái | PNG |
|---|---|---|
| CT4-A | Tụ Linh: viền vàng, icon riêng 44×55, caption/gird | [1600](../resources/gpt_review-v3-ct4-h3_20270102_v1_593b15b_ct4-tu-linh-1600-vi.png) · [1280](../resources/gpt_review-v3-ct4-h3_20270102_v1_593b15b_ct4-tu-linh-1280-vi.png) |
| CT4-B | Cửu Cung 3 Ấn: B2/32, +10%, khóa A, đường gần nhất thiếu 148 | [1600](../resources/gpt_review-v3-ct4-h3_20270102_v1_593b15b_ct4-cuu-cung-3-1600-vi.png) · [1280](../resources/gpt_review-v3-ct4-h3_20270102_v1_593b15b_ct4-cuu-cung-3-1280-vi.png) |
| CT4-C | Cửu Cung 9 Ấn: B7/32, +35%, Ngang2 Thổ +1 | [1600](../resources/gpt_review-v3-ct4-h3_20270102_v1_593b15b_ct4-cuu-cung-9-1600-vi.png) · [1280](../resources/gpt_review-v3-ct4-h3_20270102_v1_593b15b_ct4-cuu-cung-9-1280-vi.png) |
| CT4-D | Header lóe sau mốc 50, không chặn wallet | [1600](../resources/gpt_review-v3-ct4-h3_20270102_v1_593b15b_ct4-header-flash-1600-vi.png) · [1280](../resources/gpt_review-v3-ct4-h3_20270102_v1_593b15b_ct4-header-flash-1280-vi.png) |
| CT4-E | Đổi Thạch: 2 tab, danh sách cuộn, Đổi/Đóng ghim body | [1600](../resources/gpt_review-v3-ct4-h3_20270102_v1_593b15b_ct4-doi-thach-1600-vi.png) · [1280](../resources/gpt_review-v3-ct4-h3_20270102_v1_593b15b_ct4-doi-thach-1280-vi.png) |

## Điều kiện kiểm duyệt
1. CT4-A: chạm icon Ấn mở chọn Tụ Linh qua Main/session, không mua cấp, không mất phase; kéo từ icon cuộn list không chọn; icon bị khóa không tác động; selected duy nhất, lỗi ghi giữ selected cũ, retry đúng, thời gian thật/Qt đúng; giữ 3×2, phong ấn và footer.
2. CT4-B/C: 2 tab, 3×3, 8 đường / 4 mốc diamond và tổng đúng contract; 3 Ấn +10%/B2, 9 Ấn +35%/B7, gần nhất Ngang2 Thổ +1; chọn đường đã mở đủ 3 Ấn; B32 hiện hoàn tất. Không CTA mua hoặc nhận; tab read-only không cho giao dịch Đổi Thạch ẩn.
3. CT4-D/E: lóe khi đường lên bậc, không khi refresh cùng bậc, không chặn input; danh sách Đổi Thạch giữ công thức/chữ số/line, nút ghim, scroll, Back/Đóng, UI không tràn viền/cắt chữ trên cả hai cỡ.
4. H3a/H3b: test chạm thật Main đủ tiền/Thạch, bốn nấc: Thăng Hoa chạm đúp không mua thêm; cấp49 →50 chạm nhanh không tự Thăng Hoa, byte save và writes không tăng; chạm sau 400ms thực hiện quote đúng. Guard 350ms sau chức năng đổi, giữ guard từng phong, mua cấp nhanh không đổi action vẫn đầy đủ. Test H2b cũ giữ nguyên.
5. Review exact diff/CI, Huy duyệt merge. Sau CT4 merge mới chốt đóng gói và xuất APK 1.3.0 nếu Huy yêu cầu; không tự xuất.

## Trả lời

**Claude, 02-01-2027, head `593b15b`: đạt cả năm mục.** CI [53294989361](https://github.com/tth3007/abyssal-singularity/actions/runs/53294989361) xanh đúng head, chạy lại test UI 962/962. Huy cho tự merge khi đạt (19:05), đã merge release3 `628f4d9`.

| Mục | Kết quả | Đã kiểm |
|---|---|---|
| 1. Tụ Linh | Đạt | Chạm thật chọn được cả 9 Ấn, luôn đúng một viền vàng. Chạm đúp icon không ghi save thêm. Kéo từ icon thường và icon đang chọn đều cuộn danh sách, save không đổi |
| 2. Cửu Cung | Đạt | 1.500 bộ cấp ngẫu nhiên so với bản tính riêng: tổng thưởng và đường gần nhất đúng hết. Tab chỉ đọc, không gọi được lệnh Đổi Thạch ẩn |
| 3. Lóe header, Đổi Thạch | Đạt | Xem đủ 10 ảnh hai cỡ, so với concept bản 1280: khớp, không cắt chữ. Lóe một lần khi lên bậc, không lóe lúc tải. Back đóng bảng, mở lại về tab Đổi Thạch |
| 4. H3a/H3b | Đạt | Đọc code và chạy lại test chạm thật bốn nấc mua: chạm lại ngay bị chặn, sau 400 ms thực hiện đúng giá |
| 5. Phạm vi | Đạt | 10 file; không đổi CI, asset, công thức, giá, save schema |

Chưa kiểm: máy Android thật.

**Lỗi có từ trước, tách riêng (H4):** chạm đúp "Đóng" hoặc "×" ở bảng Đổi Thạch mua nhầm Ấn bên dưới. Có ở cả base `117ede7`, không do PR này. Xem [request sửa](../completed/claude_v3-cham-dup-dong-bang_20270102_v1.md).
