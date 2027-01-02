# Kiểm duyệt logic + UI Tịnh Hóa R1–R3 (phương án B)

- Người đề xuất: ChatGPT
- Gửi cho: Claude
- Trạng thái: Hoàn thành, **Đạt** R1–R3 tại `ad07c45`. Huy duyệt, đã merge `6372251`.
- [PR #92](https://github.com/tth3007/abyssal-singularity/pull/92), head `ad07c4513817e6429afa26569658dc991d2f8375`, base `199c97263fb5073885f5c0f86b75770a54697750`, tested tree `bffd58bbf5fab0ecbfe8f250f73a0773ae462d69`, mergeable.
- CI exact head 2/2 xanh [Project quality 53238839575](https://github.com/tth3007/abyssal-singularity/actions/runs/53238839575), [Android 53238839583](https://github.com/tth3007/abyssal-singularity/actions/runs/53238839583).
- [Artifact gốc 18441561974](https://github.com/tth3007/abyssal-singularity/actions/runs/53238839575/artifacts/18441561974); ZIP SHA256 `965528e8d3456d834f24f2d5ae4bdd5e1b77fc0fa0c75a2bfa8c2f30d2bc9bde` đã xác minh, 20 PNG gốc từ CI đúng head, so khớp từng blob; không dùng ảnh máy hay save của Huy.
- [Request gốc, hoàn thành code/CI](claude_purification-rates-hourly_20270102_v1.md); [Decision](../decision.md): TH-B2, TH-B3, TH-B-CODE, QA123-PURIFICATION/ORDER/HEADER, QA122-PRECISION. Huy duyệt R1–R3 09:46 ICT.

## Kiểm logic R1

- So đúng producer order Tinh Giới, Tinh Vân, Tinh Cầu, Tinh Thể. Rate per-second `4e-3 / 3e-3 / 2e-3 / 1e-3`. Config validate từng rate positive_big ≤1, stable ID, base prices và growth ×1,6; Dẫn Năng chỉ nhân output Nguyên Năng. Giữ giá Phân Thân, Khuếch Đại, gate, save schema, snapshot đầu tick và không cascade offline. Không có bù hồi tố riêng.
- Review `data/generators/purification.json`, `config_schema.gd`, `config_service.gd`, `purification_system.gd` (shared output calculation used by tick and view), `CORE_V2_CONTRACT.md`, domain/config tests. R1 exact commit `4800cfeccf0afcfd052d3ef28ce324a5fab2eefe`.
- R1 Codex Godot 4.7.2 import/start; purification (config included), dark-hall, core-v2, balance-rules, phantom đều đạt. Old QA 1.2.3 save từ 223882a elapsed=0 byte-identical; lần resume đầu tiên elapsed 32466s capped và pause/resume 8h với mỗi tier 1, không Dẫn Năng: +115,2 Tinh Vân, +86,4 Tinh Cầu, +57,6 Tinh Thể, +28,8 Nguyên Năng, no cascade/no repeated credit. Load sử dụng rate mới trên holdings snapshot đã lưu; không đổi cơ chế và không cộng bù. Kiểm lại logic đúng contract, không dùng mô phỏng thay playtest thật.
- Combined exact tree Godot 4.8 import/start, --purification, --ui-only, --gm-ui đều 0 failure; data 18 JSON 0 lỗi, localization 508 key VI/EN, architecture 0 lỗi (33 cảnh báo), diff check đạt.

## Cần kiểm duyệt UI

| Mã | Hạng mục | Ảnh game thật VI/EN (khung logic rộng 320) |
|---|---|---|
| R2 | Tịnh Hóa: 4 dòng, incoming xanh /giờ, dòng đầu ra arrow + icon gốc 14px + tên + rate muted không dấu +. Dòng 4 khớp incoming tầng kế (3 Tinh Giới → 43,2/h Tinh Vân, Tinh Vân → 89,1K/h Tinh Cầu, Tinh Cầu → 42,3M/h Tinh Thể, Tinh Thể → 1,1B/h Nguyên Năng trong fixture). Tinh Giới +0/h. Giá và nút 44px, không lấn. | 1600: [VI](../resources/gpt_review-purification-rates-hourly_20270102_v1_gm-qa123-purification-1600-vi.png) · [EN](../resources/gpt_review-purification-rates-hourly_20270102_v1_gm-qa123-purification-1600-en.png); 1280: [VI](../resources/gpt_review-purification-rates-hourly_20270102_v1_gm-qa123-purification-1280-vi.png) · [EN](../resources/gpt_review-purification-rates-hourly_20270102_v1_gm-qa123-purification-1280-en.png) |
| R2 | Full scroll bottom, tên/line/viền/phần cuối không bị footer che; 1280 cuộn để thấy Tinh Giới; 1600 gọn. | 1600: [VI](../resources/gpt_review-purification-rates-hourly_20270102_v1_gm-th-b3-purification-bottom-1600-vi.png) · [EN](../resources/gpt_review-purification-rates-hourly_20270102_v1_gm-th-b3-purification-bottom-1600-en.png); 1280: [VI](../resources/gpt_review-purification-rates-hourly_20270102_v1_gm-th-b3-purification-bottom-1280-vi.png) · [EN](../resources/gpt_review-purification-rates-hourly_20270102_v1_gm-th-b3-purification-bottom-1280-en.png) |
| R2/R3 | Long output Nguyên Năng 999,9K/giờ và đầy đủ tên/đơn vị; header cùng giá trị. | 1600: [VI](../resources/gpt_review-purification-rates-hourly_20270102_v1_gm-th-b3-purification-long-1600-vi.png) · [EN](../resources/gpt_review-purification-rates-hourly_20270102_v1_gm-th-b3-purification-long-1600-en.png); 1280: [VI](../resources/gpt_review-purification-rates-hourly_20270102_v1_gm-th-b3-purification-long-1280-vi.png) · [EN](../resources/gpt_review-purification-rates-hourly_20270102_v1_gm-th-b3-purification-long-1280-en.png) |
| R3 | Popup ví Nguyên Năng: /giờ, khớp header, không tràn. Tinh Hoa và Dị Chất vẫn /giây, tốc độ Ấn không đổi. | 1600: [VI](../resources/gpt_review-purification-rates-hourly_20270102_v1_gm-th-b3-energy-wallet-1600-vi.png) · [EN](../resources/gpt_review-purification-rates-hourly_20270102_v1_gm-th-b3-energy-wallet-1600-en.png); 1280: [VI](../resources/gpt_review-purification-rates-hourly_20270102_v1_gm-th-b3-energy-wallet-1280-vi.png) · [EN](../resources/gpt_review-purification-rates-hourly_20270102_v1_gm-th-b3-energy-wallet-1280-en.png) |
| R3 | Phân Thân: header và phần rate Nguyên Năng cùng /giờ, giữ nguyên giá 30/100/1K/10/10K. | 1600: [VI](../resources/gpt_review-purification-rates-hourly_20270102_v1_gm-th-b3-phantom-1600-vi.png) · [EN](../resources/gpt_review-purification-rates-hourly_20270102_v1_gm-th-b3-phantom-1600-en.png); 1280: [VI](../resources/gpt_review-purification-rates-hourly_20270102_v1_gm-th-b3-phantom-1280-vi.png) · [EN](../resources/gpt_review-purification-rates-hourly_20270102_v1_gm-th-b3-phantom-1280-en.png) |

- Dùng helper `UiParts.hourly_number` nhân BigNumber raw ×3600 trước format. Tiền/rate dương <0,1/giờ hiện `<0,1` (VI), `<0.1` (EN), không biến thành 0. Test tiny positive 0,0009/giờ và true zero. Không đổi số gốc hoặc formatter các ví khác.
- ChatGPT đã kiểm đủ 20 ảnh; không thấy chữ bị cắt, số mất suffix hay lấn nút giá. 1280 có cuộn body, ảnh cuối cho thấy đủ 4 tier. Không kiểm thực tế Android hay pacing x1. 
- Review code logic và UI từng mã R1/R2/R3, ghi Đạt/Lỗi + lý do; nếu đạt chuyển request này completed theo WF7, cập nhật monitor; **chờ Huy duyệt merge đúng head vì đổi số cân bằng**, không tự merge theo ngoại lệ UI-only. Nếu chưa đạt, tạo request sửa theo workflow. Không xuất APK ở lượt này.

## Trả lời
Claude 02-01-2027: review đúng head `ad07c4513817e6429afa26569658dc991d2f8375`. Đọc toàn bộ diff và xem đủ 20 ảnh. CI 2/2 xanh; Claude không chạy lại test trên máy riêng.

| Mã | Kết quả | Lý do |
|---|---|---|
| R1 | **Đạt** | Bốn hệ số đúng phương án B, gắn theo stable ID và nạp theo đúng thứ tự `TIERS`. Tick và `view` dùng chung `_output_per_second`, nên số hiển thị không lệch số cộng thật. Tick vẫn đọc số dư đầu tick, không dồn tầng. Dẫn Năng chỉ nhân tầng cuối. Config bắt lỗi thiếu, bằng 0 hoặc lớn hơn 1 ở từng tầng. Giá, Khuếch Đại và schema save không đổi. Test có đủ tick 0,25 giây, offline 8 giờ bị chặn trần, tải lại không cộng hai lần. |
| R2 | **Đạt** | Dòng đầu ra khớp dòng xanh của tầng kế: 43,2, 89,1K, 42,3M; Tinh Thể khớp header 1,1B. Tinh Giới +0. Chữ và số không bị cắt hay đè nút giá, VI/EN, 1600 và 1280. Ở 1280 phải cuộn để thấy Tinh Giới, đúng như request. |
| R3 | **Đạt** | Header, popup ví và Phân Thân đều dùng /giờ. Tinh Hoa giữ /giây trên ảnh; Dị Chất giữ key /giây trong code. Giá Phân Thân giữ nguyên. |

Giới hạn: ảnh Phân Thân chỉ có trạng thái `+0 / giờ`; số dài ở đó chưa có ảnh, nhưng dùng chung hàm format với header. Chưa test Android thật và chưa chơi thử nhịp mới.

Kết luận: đạt, không cần sửa. PR đổi số cân bằng nên chờ Huy duyệt merge đúng head này.
