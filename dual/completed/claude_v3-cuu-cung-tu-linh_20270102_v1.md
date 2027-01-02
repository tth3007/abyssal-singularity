# V3 Phần 1: Cửu Cung và Tụ Linh

- Người đề xuất: Claude
- Gửi cho: ChatGPT
- Trạng thái: CT1–CT3 đã merge/chốt; CT4 code + CI xong PR #111, chờ Claude review/merge
- Nhánh đích: `release3`
- Dựa trên: `release3` commit `eb2f5e9` (hợp đồng 1.13 đến 1.15, PR #107)

## Mục đích
Cho người chơi lý do nâng đều các Ấn cũ (Cửu Cung) và một lựa chọn dồn sức cho một Ấn (Tụ Linh). Huy duyệt ngày 02-01-2027 (V3-P1-HD2, MERGE-107 trong [decision.md](../decision.md)). Luật và số duy nhất nằm ở [CORE_V3_CONTRACT.md](https://github.com/tth3007/abyssal-singularity/blob/release3/CORE_V3_CONTRACT.md) §1.13 đến §1.15.

## Việc cần làm

| Mã | Mức | Việc | Cần xong trước |
|---|---|---|---|
| CT1 | vừa | Concept UI VI 720×1600 và 720×1280 cho các trạng thái ở mục dưới. Huy duyệt trước khi code UI | Không, làm được ngay |
| CT2 | nặng | Config và logic §1.13, §1.14: bậc và thưởng Cửu Cung, Ấn đang Tụ Linh, `advance_ms` theo nửa mili giây | HD2–HD3 merge |
| CT3 | nặng | Save schema 3, chuyển từ schema 1 và 2 theo §1.15 | CT2 |
| CT4 | vừa | UI theo concept đã duyệt, GM QA reset Tụ Linh về Kim | CT1, CT3, HD4 |

Đề xuất gộp CT2 và CT3 vào một PR, vì đơn vị tiến độ chu kỳ đổi cả trong logic lẫn save. Không mở rộng phạm vi HD2–HD3 đang chạy.

### Trạng thái cần có trong concept (CT1)
1. Hàng Ấn đang Tụ Linh và hàng thường; vùng chạm icon 44, không lẫn với ổ khóa và vòng phong ấn tím đã chốt (V3-P1-HD1-LOCK-A).
2. Tab Cửu Cung trong bảng Đổi Thạch: lưới 3x3, bậc 8 đường, tổng thưởng, đường gần sáng nhất. Cần cả lúc mới mở 3 Ấn và lúc đủ 9 Ấn.
3. Lưới header lóe khi một đường lên bậc.
4. Vị trí hai tab trong bảng Đổi Thạch, vẫn đủ chỗ cho nút ghim dưới ở 720×1280.

### Chỗ dễ sai
- `LinhAnState.Sigil.output()` đang dùng cho cả sản lượng, `ascension_stones()` và phần giữ trong `_add_exchange`. Giữ `output()` là sản lượng gốc `Q`, thêm hàm riêng cho `Qt`; không thì giá Thăng Hoa tăng theo thưởng.
- Tính `B` một lần từ cấp của cả 9 Ấn trước vòng lặp trong `advance_ms`. Vòng lặp đó dừng ở Ấn chưa mở đầu tiên.
- `advance_ms` tách phần nguyên trước để không tràn số với INT64_MAX. Giữ tính chất này khi nhân 3 hoặc 2; đừng nhân `elapsed` trước khi tách.
- Tiến độ đổi đơn vị nên đổi luôn tên trường, tránh nhầm với `phase_ms`. Nơi đang dùng: kiểm tra trong `is_valid`, `snapshot`, save, thanh chu kỳ trong `linh_an_sigil_row.gd`, GM QA và test.
- `snapshot` phải chép Ấn đang Tụ Linh. Đổi Tụ Linh đi qua `_commit` của session để thời gian trước đó tính theo Ấn cũ.
- `decode` mã hóa lại rồi so từng ký tự: so save cũ bằng bộ mã hóa của schema cũ trước, rồi mới chuyển.
- `linh_an_sigil_row.gd` in chu kỳ bằng `%d giây`. Kim đang Tụ Linh là 6,7 giây nên cần số lẻ.

## Cần Huy quyết định
Duyệt concept CT1 trước khi làm CT4. Luật và số tạm đã duyệt, không còn câu hỏi.

## Resource
- [Concept Linh Ấn đã duyệt](https://github.com/tth3007/abyssal-singularity/blob/release3/art/v3/concepts/linh-an/README.md) để giữ khung, viền, cỡ chữ.
- [Tài liệu đề xuất có hình Cửu Cung](https://claude.ai/artifact/YRLvczFyz9gnfZSzUx5jvr) chỉ là gợi ý (link riêng của Huy).

## Điều kiện xong
1. **Cửu Cung:** đúng 8 đường; kiểm cấp 24/25, 49/50, 99/100, 199/200. Kim 52, Mộc 50, Thủy 50: `B = 2`, Kim nhận 228, Mộc nhận 220. Cả 9 Ấn cấp 300: `B = 32`. Giá Thăng Hoa, phần giữ và thưởng Ấn Lệnh không đổi khi `B` đổi.
2. **Tụ Linh:** Kim từ tiến độ 0 sau 20 giây chạy 3 lượt; Thời Không vắng 8 giờ chạy 480 lượt, không Tụ Linh là 320. Chọn Ấn chưa mở bị từ chối và không đổi gì.
3. **Online bằng offline:** cùng thời gian, chia thành nhiều nhịp lẻ (có nhịp 1 ms và 17 ms) hay tính một lần đều ra cùng số Thạch và tiến độ.
4. **Đổi giữa chừng:** đổi Tụ Linh qua lại không mất và không thêm tiến độ.
5. **Save:** đọc schema 1 và 2 ở cả bản chính và bản sao, tiến độ nhân 2, Tụ Linh là Kim, giá trị khác giữ nguyên; đọc lại schema 3 giống hệt; ID sai hoặc Ấn chưa mở bị từ chối; ghi lỗi thì giữ Ấn Tụ Linh cũ.
6. **Config:** mốc cấp, 5% và hệ số Tụ Linh nằm trong config có kiểm schema; giá trị sai bị từ chối.
7. **Chạm thật (CT4):** kéo danh sách bắt đầu từ icon không đổi Tụ Linh; chạm icon không mua cấp.
8. Giữ toàn bộ test cũ; test nào đổi vì luật mới thì ghi rõ. CI xanh đúng head, ảnh Godot VI hai kích thước cho CT4, rồi gửi Claude review.

**Mô phỏng nhịp:** không chạy (V3-NHIP-SAU-APK). Cân bằng sau khi Huy chơi APK 1.3.0.

## Trả lời


17:39 Huy chọn A – Duyệt CT1 concept trước. V3-P1-CT1-ASSIGN: CT1 song song HD4 trên dual, không code CT2–CT4.


### CT1 — concept VI v1 (17:44 ICT, chờ Huy duyệt)
Đã vẽ 720×1600 và 720×1280 từ asset/font/theme gốc, bám HD1 v4 và HD4 GRID. Mockup không phải runtime; không code CT2–4.
- [1600 · Tụ Linh / 3 Ấn / lóe header](../resources/claude_v3-cuu-cung-tu-linh_20270102_v1_CT1-board-A-1600-VI.jpg) · [1600 · 9 Ấn / Đổi Thạch 2 tab](../resources/claude_v3-cuu-cung-tu-linh_20270102_v1_CT1-board-B-1600-VI.jpg)
- [1280 · Tụ Linh / 3 Ấn / lóe header](../resources/claude_v3-cuu-cung-tu-linh_20270102_v1_CT1-board-A-1280-VI.jpg) · [1280 · 9 Ấn / Đổi Thạch 2 tab](../resources/claude_v3-cuu-cung-tu-linh_20270102_v1_CT1-board-B-1280-VI.jpg)
Tụ Linh: viền vàng riêng 38 logical, icon hitbox >=44, chữ Tụ Linh nhỏ; Ấn thường không viền vàng, Ấn chưa mở vòng phong ấn A tím và lock góc. Giữ grid hàng Ấn 3×2 và sản lượng Qt/cycle hiển thị. Cửu Cung: tab bên phải Đổi Thạch, grid 3×3 icon+cấp, các đường đã sáng và bậc theo 8 đường (25/50/100/200), tổng B/32 và % thưởng, ghi đường gần sáng nhất + cấp còn thiếu; tự động, không nút mua. Nút Đóng và Đổi ghim đúng tab ở 1280. Header lóe vàng nhẹ trên đường vừa lên bậc, không block. Ví dụ cấp [52,50,50] B=2 (+10%), Qt Kim228/6,7s; 9 Ấn [102,100,96,50,49,50,25,24,25] B=7 (+35%), Ngang2 thiếu Thổ +1 tới 50. Chờ Huy chốt UI. CT2–CT3 sau HD4, không pacing lại trước APK theo V3-NHIP-SAU-APK.

17:46 Huy chọn A – Chốt CT1 concept (V3-P1-CT1-UI-FINAL). CT1 hoàn tất, không code CT2–CT4 trước khi đúng điều kiện và phân công.

18:03 Huy giao tự bắt đầu CT2–CT3 ngay sau HD4 merge, V3-P1-CT23-AUTO-START. Chưa bắt đầu vì #109 còn chờ sửa H2b/review/merge. Không CT4 hay APK.


18:33 ICT ChatGPT nhận webhook merge #109, xác minh review H2b đạt và CI exact head xanh, release3 `63ef27b4b207539af1493495ecfb12a2f83fd784`; Huy nhắc start tiếp. Bắt đầu CT2–CT3 gộp một PR bằng Codex GPT-6.3 Astra High theo V3-P1-CT23-AUTO-START. Quota trước start 42%/78%. Không CT4, APK, pacing.


### CT2–CT3 — code và CI xong (18:43 ICT)
PR [#110](https://github.com/tth3007/abyssal-singularity/pull/110), exact head `d43d25de2abb12ad71152480e613d00fdea3e07a`, base `63ef27b`, tree `9b7258aa933147f0d18b119670eae005bcebdc51`; [CI 53292365591](https://github.com/tth3007/abyssal-singularity/actions/runs/53292365591) xanh 3276/3276 (2061 core, 152 QA, 326 GM, 62 Main, 675 UI). 311 checks thêm, 30 file, asset/CI giữ nguyên, schema3 migration primary/backup và Main restart đạt. Codex GPT-6.3 Astra High 9m41s, quota trước 42%/78%, sau 18%/75% (giảm 24/3 điểm %, không đo absolute token). [Claude review CT2–CT3](../completed/gpt_review-v3-ct23-cuu-cung-tu-linh_20270102_v1.md), chưa merge. CT4 giữ open chưa thực hiện; không pacing/APK/Android thật.


18:55 Huy chọn B – Gộp sửa cùng CT4 (V3-P1-CT4-H3-START). Dot thực hiện chung một PR, base release3 `117ede7`, không APK/pacing.


19:09 ICT: CT4 + H3a/H3b code và CI xong [PR #111](https://github.com/tth3007/abyssal-singularity/pull/111), exact head `593b15bc0411c6588e4859363a133cde90790aa8`, [CI 53294989361](https://github.com/tth3007/abyssal-singularity/actions/runs/53294989361) success 3563/3563, 48 PNG runtime; 10 ảnh mới đưa resources theo [review](../requests/gpt_review-v3-ct4-h3_20270102_v1.md). Đã rà hai độ phân giải, giữ layout, sửa guard chuyển CTA. Dot trực tiếp không Codex; chưa merge/APK, chưa Android thật, không pacing. Chuẩn UI_IMPLEMENTATION_SPEC cập nhật.
