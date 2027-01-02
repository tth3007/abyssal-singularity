> **LEGACY V2 — PENDING FOR V3.** Historical V2 reference only; not an active V3 requirement. V2 completion statuses below are historical and unchanged. No gameplay, UI scene or workflow is carried into V3 unless separately approved.

# Abyssal Singularity — Game Design Document

> **Core V2 (target, chưa áp dụng runtime vc13):** Xem [CORE_V2_CONTRACT.md](CORE_V2_CONTRACT.md). Khi AS-CORE2-A/B triển khai, contract mới có ưu tiên đối với các công thức, mốc economy, offline và save đã thay đổi; nội dung cũ dưới đây là baseline Core V1/vc13. Core V2 dùng save mới tách biệt real/QA, không migrate hoặc ghi vào save V1. Giữ các feature/gate không bị thay thế; gain/cycle chuyển thành PowerBonus, tổng sản lượng thay tích Power.


Status: Draft v0.1 | Nền tảng: Android portrait 9:16 | Tham chiếu: `ideal.md`

## 1. Vision
Idle incremental single-player offline, Dark Cosmic Fantasy. Người chơi khai thác Rune, xây dựng cộng hưởng, reset để tăng trưởng và dần tái tạo vũ trụ. Trụ cột: tăng trưởng lớn, quyết định reset có ý nghĩa, automation mở khóa dần, build đa dạng. Không sao chép asset, UI hoặc nội dung của Revolution Idle.

## 2. Gameplay loop
Rune chạy → tăng Power → sinh Essence → mua level/mở Rune → Ascension → Rebirth → mua bonus vĩnh viễn → lặp nhanh hơn. Các tầng sau bổ sung lựa chọn thay vì chỉ tăng số. Không yêu cầu thao tác liên tục; không phạt người chơi vì offline.

## 3. Rune và economy (giá trị thử nghiệm)
Các ID trong cột đầu là định danh ổn định của JSON, save, visual resource và gameplay; không phải tên hiển thị. Tên EN/VI lấy từ `LOCALIZATION.md` và `localization/en.po`, `localization/vi.po`. V11 chỉ đổi tên/art của `shadow` → Moon / Nguyệt Ấn, `soul` → Sun / Nhật Ấn, `time` → Age / Tuế Ấn; **không đổi ID, key dịch, save, giá hay hiệu ứng**.

| Stable ID | English | Tiếng Việt | Unlock Essence | Chu kỳ giây | Base upgrade cost |
|---|---|---|---:|---:|---:|
| `blood` | Blood Rune | Huyết Ấn | 0 | 10 | 10 |
| `flame` | Flame Rune | Viêm Ấn | 100 | 15 | 25 |
| `light` | Light Rune | Quang Ấn | 1e3 | 20 | 250 |
| `nature` | Nature Rune | Mộc Ấn | 1e5 | 30 | 2e4 |
| `frost` | Frost Rune | Băng Ấn | 1e8 | 40 | 2e7 |
| `storm` | Storm Rune | Lôi Ấn | 1e12 | 50 | 2e11 |
| `shadow` | Moon Rune | Nguyệt Ấn | 1e18 | 65 | 2e17 |
| `soul` | Sun Rune | Nhật Ấn | 1e25 | 80 | 2e24 |
| `time` | Age Rune | Tuế Ấn | 1e40 | 100 | 2e39 |
| `void` | Void Rune | Hư Không Ấn | 1e60 | 120 | 2e59 |

Blood mở sẵn level 1; Essence ban đầu 0; Rune khác mở bằng cách trả giá unlock, bắt đầu level 1, Power=1, phase=0. Rune chưa mở không tham gia sản xuất. Mỗi Rune có level L, ascension A, power P, phase (0..1), mastery cycles.

### Công thức v0.1 · cân bằng MVP1 V15 phương án B
Cấu hình V15 trong `data/config/economy.json` dùng `base_multiplier = 4`, `base_power_gain = "0.0036"` và `cost_growth = 1.095`. Chu kỳ cơ bản dài hơn để dễ theo dõi từng Ấn. Hệ số và gain bù thời gian chờ khi mở đầu, giữ nguyên giá và công thức. Xem [đo V14 và V15](MVP1_QA.md#mvp1-v15--cân-bằng-b).

- MaxLevel = 100 + 25*A.
- Speed = (1/basePeriod) * (1+0.02*(L-1)) * speedBonus.
- GainPerCycle = 0.0036 * L * 15^A * gainBonus.
- cycles = floor(phase + speed*dt); phase mới = phase + speed*dt - cycles.
- Power mới = Power cũ + cycles*GainPerCycle; mastery += cycles.
- Income = (product(Power của Rune đã mở)*GlobalMultiplier)^Exponent * sum(Speed).
- GlobalMultiplier = 4 * (1 + 0.5*multiplierUpgradeLevel), nhân thêm bonus từ các tầng sau; Exponent = 1 + 0.01*exponentUpgradeLevel + resonanceBonus.
- Upgrade cost tại level L = baseCost * 1.095^(L-1) * 10^A * costModifier.
- Bulk cost k level = cost(L)*(1.095^k-1)/0.095; giới hạn k bởi max level. Buy Max tìm k lớn nhất đủ tiền bằng binary search. Không cho số dư âm.
- Mô phỏng tick 0.25s: tính income từ trạng thái đầu tick, cộng Essence, sau đó cập nhật Power/phase. Mọi bonus áp dụng nhất quán ở tick tiếp theo. Không loop từng vòng quay.

### Ascension
Chỉ khi đạt MaxLevel; reset level=1, Power=1, phase=0; A tăng 1; giữ mastery và Essence. Miễn phí ở v0.1. UI preview tốc độ/gain trước và sau.

### Rebirth
Mở khi Essence hiện tại >=1e12. Reward=floor((Essence/1e12)^0.15 * soulGainBonus). Reset toàn bộ Rune về trạng thái khởi đầu và Essence=0; giữ mastery, Soul Stones, nâng cấp vĩnh viễn, cấu hình resonance. Cộng reward vào ví. Không tự reset khi reward=0.
Soul Hall: Multiplier (cost=2^level), Exponent (cost=10*3^level, cap 20), Speed (cost=3*2^level, bonus=1+0.1*level), Ascension Gain (cost=5*2^level, bonus=1+0.2*level). Giá làm tròn lên nếu cần. Mỗi nâng cấp bắt đầu level 0.

## 4. Resonance và Mastery
Mở Resonance sau Rebirth đầu tiên; tối đa 2 liên kết, mỗi Rune chỉ thuộc một liên kết. Chỉ có hiệu lực khi cả hai Rune đã mở. Đổi miễn phí ngoài challenge, không tích lũy bonus trùng.
| Stable pair ID | Cặp hiển thị EN / VI | Bonus |
|---|---|---|
| `blood_flame` | Blood–Flame (Huyết Ấn · Viêm Ấn) | GainPerCycle x3 cho hai Rune |
| `frost_storm` | Frost–Storm (Băng Ấn · Lôi Ấn) | Speed x2 cho hai Rune |
| `shadow_soul` | Moon–Sun (Nguyệt Ấn · Nhật Ấn) | Soul reward x4 |
| `time_void` | Age–Void (Tuế Ấn · Hư Không Ấn) | Exponent +0.03 |
| `light_nature` | Light–Nature (Quang Ấn · Mộc Ấn) | Upgrade cost x0.85 toàn cục |

MVP1 keeps all five current pairs, two active links and their current behavior unchanged. In MVP2, the same footer slot becomes Thức Tỉnh with Cộng Hưởng, Linh Trận and Tinh Luyện tabs; see [MVP2_THUC_TINH_DESIGN.md](MVP2_THUC_TINH_DESIGN.md). Do not implement the feature before MVP1 acceptance and AS-012.
Mastery theo tổng chu kỳ; mốc 100/1e4/1e6 thử nghiệm. MVP1 lưu và tích chu kỳ ngầm, không thưởng; UI chi tiết Ấn ẩn Tinh Thông theo thiết kế đã chốt và đã merge ở V8. MVP2 đã duyệt hướng [planning Tinh Thông](MVP2_MASTERY_PLAN.md): bonus riêng Ấn chỉ kích hoạt khi Siêu Việt mở, AS-012 chốt tỷ lệ ban đầu, thứ tự modifier và kiểm an toàn/khả thi tối thiểu trước AS-013; tuning nhịp và tỷ lệ thực tế ở AS-021/024; không thay đổi balance MVP1.

## 5. Các tầng mở rộng (MVP2 V4, contract AS-012)
| Tầng | Điều kiện | Tính năng |
|---|---|---|
| Siêu Việt | 10 Tái Sinh trong vòng | Thiên Phú 16 node, Tinh Thông |
| Dị Điểm | 10 Tái Sinh trong vòng; Tinh Hoa ≥1e300 để Đột Phá | Dị Chất, Dị Điểm Đồ, Tịnh Hóa, Phân Thân |
| Hợp Nhất | mốc Đột Phá 10 dự kiến | Kết thúc reset tầng Dị Điểm; Dị Chất/s theo Tinh Hoa không tiêu hao |
| Thiên Thực | Hợp Nhất/10 Đột Phá | Dị Vực 3 vùng ×5 mốc, Trang Bị, Cổ Vật, Hiến Tế |
| Khai Nguyên | sau MVP2 | thiết kế riêng |
Dị Điểm 1–9 là full lower-loop reset. Mốc 10 dự kiến giữ build ở lần cuối, mở Hợp Nhất (AS-012 review ngoại lệ). Tịnh Hóa: Tinh Giới IV → Tinh Vân III → Tinh Cầu II → Tinh Thể I → Nguyên Năng; Dị Chất mua tầng hạch, Khuếch Đại theo Nguyên Năng khả dụng. Thiên Phú có 4 nhánh × 4 node (Phá Diệt, Thời Không, Hồn Sư, Sáng Thế), mở trực tiếp node đầu của từng nhánh; Tinh Thông chỉ thưởng sau Siêu Việt. Thưởng Đột Phá draft max(1,floor(sqrt(log10(E)-299))); Dị Chất/s sau Hợp Nhất hàm tăng đơn điệu từ Tinh Hoa hiện có khi E≥1e300, không dùng/giảm/cap Tinh Hoa, chỉ một hệ số đã duyệt. Không tự Đột Phá.

## 6. Reset matrix
MVP1 giữ nguyên hành vi Ascension/Rebirth; bảng full và đề xuất mới trong MVP2_DESIGN.md là chuẩn contract AS-012.
| State | Ascension | Rebirth | Siêu Việt | Đột Phá 1–9 | Hợp Nhất 10 (draft) |
|---|---|---|---|---|---|
| Tinh Hoa | K | R | K | R | K |
| Ấn mở/cấp/power/phase | R mục tiêu giữ unlock | R | K | R | K |
| Thăng Hoa | + | R | K | R | K |
| Tinh Thông | K | K | mở thưởng | R | K |
| Hồn Thạch/Hồn Điện | K | +/K | K | R | K |
| Thức Tỉnh (Cộng Hưởng, Linh Trận, Tinh Luyện) | K | K; ranks/permissions persist, bonuses may be dormant | K | keep only safe preferences; revoke the three purchased pair permissions and all ranks; re-lock cycle gates | K |
| Siêu Việt/Thiên Phú | K | K/+ | + | R | K |
| Tái Sinh vòng | K | + | K | R | K |
| Dị Chất, Dị Điểm, Đồ | K | K | K | + | + |
| Tịnh Hóa/Nguyên Năng/Phân Thân | K | K | K | K | K |
| Lifetime counters/settings | K | K | K | K | K |
| Thiên Thực/đồ/currency/mảnh/progression | K | K | K | K | mở |
K giữ, R reset, + nhận/mở. Recompute DPS và no duplicate rewards. Sau Hợp Nhất không còn Đột Phá, lower-layer actions vẫn khả dụng.

## 7. Thiên Thực và Phân Thân (MVP2)
Mỗi Phân Thân mua vĩnh viễn bằng Nguyên Năng, toggle độc lập, default auto reset off; mốc 3 Luyện Ấn, Thăng Hoa, Tái Sinh theo reward threshold; mốc 5 Hồn Điện theo priority; mốc 7 Thiên Phú theo nhánh được chọn; không auto Đột Phá, chống vòng reset/overspend. Thông tin trước/sau chi tiêu ba cột.
Dị Vực Huyết Vực/Hàn Vực/Hư Không Giới 50–10–100–5–1, fail lùi farm, retry chủ động, valid kills mới thưởng Vàng/Mật Ấn/Cổ Phù (Cổ Phù chỉ Tinh Anh/Hộ Vệ/Thủ Lĩnh), first-clear once. DPS đội 3 Ấn × bounded/log Essence/sec factor × trang bị × cổ vật, không lấy số dư Tinh Hoa làm DPS, damage formula AS-012. 6 slot gear, F–SSS, Mật Ấn mở Rương, Linh Năng phân rã, Vàng nâng rương khi đủ xp. 15 Cổ Vật thường mua/nâng Vàng, 10 hiếm triệu hồi bằng Cổ Phù (trùng → mảnh riêng theo món, nâng bằng mảnh, không Vàng, bảo hiểm món mới theo pool), 3 siêu cấp first-clear; Hiến Tế khi cap, reset cấp1, tăng cap/bonus vĩnh viễn, giữ mảnh dư. 8 tài nguyên (Tinh Hoa, Hồn Thạch, Dị Chất, Nguyên Năng, Vàng, Mật Ấn, Linh Năng, Cổ Phù); mảnh là tiến trình từng món. Tối Thượng, Thử Thách Siêu Việt (optional MVP3), chiều không gian, Khai Nguyên ở sau MVP2. Xem MVP2_DESIGN.md.

## 8. UX
Header gọn hiển thị Tinh Hoa, Hồn Thạch, thu nhập mỗi giây và ba chỉ số chung. Chọn một trong 10 Ấn trên quỹ đạo để xem chi tiết, tiến độ Chu kỳ thực và Thăng Hoa. Các chế độ mua là x1, x10, x100 và MAX. Khi đủ điều kiện, nút Tái Sinh mở xác nhận phần thưởng cùng nội dung đặt lại và giữ lại. Footer MVP1 cố định icon Ấn, Cộng Hưởng, Hồn Điện, Cài đặt; Cộng Hưởng/Hồn Điện khóa đến Tái Sinh đầu tiên, mở tại chỗ. Khi Thức Tỉnh MVP2 được triển khai, Thức Tỉnh chiếm đúng slot Cộng Hưởng hiện tại, có ba tab con và không thêm icon footer. MVP2 AS-014 thêm Dị Điểm ngay trước Cài đặt; khóa đến 10 Tái Sinh (Siêu Việt), Đột Phá 1–9 cần 10 Tái Sinh vòng hiện tại và 1e300 Tinh Hoa, Hợp Nhất chấm dứt reset Dị Điểm. Màn Dị Điểm/Tịnh Hóa có header Dị Chất/Nguyên Năng riêng, các màn còn lại dùng Tinh Hoa/Hồn Thạch. Xem UI_DESIGN.md. Hiển thị số khoa học, tooltip, tùy chọn giảm chuyển động và dấu hiệu trạng thái ngoài màu sắc. Báo cáo ngoại tuyến hiển thị thời gian và lượng Tinh Hoa nhận được.

## 9. Offline, balancing và monetization
Offline cap 8h thử nghiệm; không có auto reset khi offline MVP; mô phỏng cùng tick với online, xử lý theo chunk để không treo UI. Không thưởng thời gian âm. Mục tiêu playtest: upgrade đầu <30s, Ascension đầu 5–20 phút, Rebirth đầu 20–60 phút; mô phỏng AS-011 đạt mục tiêu ở lộ trình active và check-in, còn cần đo trên Android. Theo dõi thời gian đến milestone, số lần reset, tỷ lệ thời gian chờ, build dominance. Cosmetic/theme/supporter pack và rewarded ads tùy chọn sau MVP; không khóa automation cơ bản.

## 10. MVP acceptance
10 Rune, mua lẻ/bulk, Ascension, Rebirth, Soul Hall, Resonance, mastery tracking, local save, offline, UI Android. Không có server, ads, combat, talent, generators hay endgame trong MVP. Kiểm thử cold start, unlock, cap, reset matrix, save/load, offline parity, số >1e308, pause/resume và UI trên màn hình nhỏ. Chỉ mở rộng sau khi core loop được playtest.

## 11. Data implementation contract (DATA_DESIGN.md)
Gameplay parameters are stored in JSON as specified in DATA_DESIGN.md; formulas and reset semantics remain unchanged. TRES is presentation only. All balancing values above remain provisional and require review before tuning.

## 12. Modular implementation (MODULAR_ARCHITECTURE.md, CODE_QUALITY.md)
Implement gameplay through feature-owned handlers under MODULAR_ARCHITECTURE.md; preserve GDD values, fixed-step ordering, reset matrix and MVP. MVP1 dùng footer icon cố định Ấn, Cộng Hưởng, Hồn Điện, Cài đặt; Cộng Hưởng/Hồn Điện khóa trước Tái Sinh lần đầu. MVP2 thêm Dị Điểm trước Cài đặt theo UI_DESIGN.md, không thay vị trí icon khi mở khóa. Màn Ấn hiển thị một bảng chi tiết theo lựa chọn trên quỹ đạo. Tái Sinh xuất hiện khi đủ điều kiện và mở xác nhận phần thưởng cùng nội dung đặt lại/giữ lại. Xem UI_DESIGN.md. Preview thay đổi/confirmation sử dụng bảng so sánh 3 cột: nhãn không có tiêu đề, Hiện tại, Mới; màu và mũi tên theo chiều thay đổi thực. No gameplay or balancing changes introduced by modular architecture.

## 13. MVP2 contract and balancing policy
Sau MVP1 exit gate, AS-012 chốt thiết kế theo MVP2_DESIGN.md, MVP2_MASTERY_PLAN.md và MVP2_THUC_TINH_DESIGN.md; tham khảo [MVP2_RESOURCE_PROPOSAL.md](MVP2_RESOURCE_PROPOSAL.md) cho tham số ứng viên chưa được duyệt: công thức, giá trị cấu hình khởi điểm, điều kiện mở, reset matrix, dữ liệu và offline đã được Huy duyệt. Chỉ kiểm tra các ranh giới an toàn/khả thi cần thiết trước code; không bắt buộc đo hoặc tối ưu thời gian progression nhiều lối chơi. AS-013–020 triển khai theo contract đã duyệt, giữ kiểm thử invariant hẹp và CI. AS-021 đo/tune Huyết Vực; AS-024 đo/tune toàn bộ MVP2 và QA Android. Không suy ra giá/% từ mockup, không đổi công thức hoặc balance đã duyệt mà không có review.


## MVP2 Thức Tỉnh contract update
MVP1 keeps its current five Cộng Hưởng pairs and behavior unchanged. The approved MVP2 feature replaces that footer slot with Thức Tỉnh (three internal tabs); see `MVP2_THUC_TINH_DESIGN.md` for exact formulas, purchases and save/reset rules. Its Linh Trận is a fixed 2×5 row-major exact-match template screen, with free Tụ Linh at TS3, Luân Chuyển at TS5/3 Hồn Thạch, and Ngưng Hồn at TS8/6 Hồn Thạch. Optional Thử Thách Siêu Việt is deferred to MVP3 and is not required in MVP2.

MVP2 cycle Rebirth gates are 1e65/1e80/1e100/1e125/1e150/1e175/1e200/1e230/1e260/1e285 for TS1–TS10 respectively, plus the exact Ascension/link/form conditions in the feature contract. Siêu Việt opens at TS10 without reset; Đột Phá requires TS10 and Tinh Hoa ≥1e300. These are design values for post-MVP1 implementation, not current MVP1 behavior. AS-012 must approve the bounded threshold-relative reward draft, further post-TS10 Rebirth behavior and atomic/offline invariants before dependent code. No broad balance simulation before QA.
