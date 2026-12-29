# Abyssal Singularity — Game Design Document

Status: Draft v0.1 | Nền tảng: Android portrait 9:16 | Tham chiếu: `ideal.md`

## 1. Vision
Idle incremental single-player offline, Dark Cosmic Fantasy. Người chơi khai thác Rune, xây dựng cộng hưởng, reset để tăng trưởng và dần tái tạo vũ trụ. Trụ cột: tăng trưởng lớn, quyết định reset có ý nghĩa, automation mở khóa dần, build đa dạng. Không sao chép asset, UI hoặc nội dung của Revolution Idle.

## 2. Gameplay loop
Rune chạy → tăng Power → sinh Essence → mua level/mở Rune → Ascension → Rebirth → mua bonus vĩnh viễn → lặp nhanh hơn. Các tầng sau bổ sung lựa chọn thay vì chỉ tăng số. Không yêu cầu thao tác liên tục; không phạt người chơi vì offline.

## 3. Rune và economy (giá trị thử nghiệm)
| ID | Unlock Essence | Chu kỳ giây | Base upgrade cost |
|---|---:|---:|---:|
| blood | 0 | 1 | 10 |
| flame | 100 | 2 | 25 |
| light | 1e3 | 4 | 250 |
| nature | 1e5 | 6 | 2e4 |
| frost | 1e8 | 8 | 2e7 |
| storm | 1e12 | 10 | 2e11 |
| shadow | 1e18 | 15 | 2e17 |
| soul | 1e25 | 20 | 2e24 |
| time | 1e40 | 30 | 2e39 |
| void | 1e60 | 60 | 2e59 |

Blood mở sẵn level 1; Essence ban đầu 0; Rune khác mở bằng cách trả giá unlock, bắt đầu level 1, Power=1, phase=0. Rune chưa mở không tham gia sản xuất. Mỗi Rune có level L, ascension A, power P, phase (0..1), mastery cycles.

### Công thức v0.1 · cân bằng AS-011
Giá trị thử nghiệm sau cân bằng lấy từ `data/config/economy.json`: `base_power_gain = "0.0012"` và `cost_growth = 1.095`. Baseline trước cân bằng dùng `"0.1"` và `1.15`. Xem [kết quả đo AS-011](MVP1_QA.md#cân-bằng-as-011).

- MaxLevel = 100 + 25*A.
- Speed = (1/basePeriod) * (1+0.02*(L-1)) * speedBonus.
- GainPerCycle = 0.0012 * L * 15^A * gainBonus.
- cycles = floor(phase + speed*dt); phase mới = phase + speed*dt - cycles.
- Power mới = Power cũ + cycles*GainPerCycle; mastery += cycles.
- Income = (product(Power của Rune đã mở)*GlobalMultiplier)^Exponent * sum(Speed).
- GlobalMultiplier = 1 + 0.5*multiplierUpgradeLevel, nhân thêm bonus từ các tầng sau; Exponent = 1 + 0.01*exponentUpgradeLevel + resonanceBonus.
- Upgrade cost tại level L = baseCost * 1.095^(L-1) * 10^A * costModifier.
- Bulk cost k level = cost(L)*(1.095^k-1)/0.095; giới hạn k bởi max level. Buy Max tìm k lớn nhất đủ tiền bằng binary search. Không cho số dư âm.
- Mô phỏng tick 0.25s: tính income từ trạng thái đầu tick, cộng Essence, sau đó cập nhật Power/phase. Mọi bonus áp dụng nhất quán ở tick tiếp theo. Không loop từng vòng quay.

### Ascension
Chỉ khi đạt MaxLevel; reset level=1, Power=1, phase=0; A tăng 1; giữ mastery và Essence. Miễn phí ở v0.1. UI preview tốc độ/gain trước và sau.

### Rebirth
Mở khi Essence hiện tại >=1e12. Reward=floor((Essence/1e12)^0.15 * soulGainBonus). Reset toàn bộ Rune về trạng thái khởi đầu và Essence=0; giữ mastery, Soul Stones, nâng cấp vĩnh viễn, cấu hình resonance. Cộng reward vào ví. Không tự reset khi reward=0.
Soul shop: Multiplier (cost=2^level), Exponent (cost=10*3^level, cap 20), Speed (cost=3*2^level, bonus=1+0.1*level), Ascension Gain (cost=5*2^level, bonus=1+0.2*level). Giá làm tròn lên nếu cần. Mỗi nâng cấp bắt đầu level 0.

## 4. Resonance và Mastery
Mở Resonance sau Rebirth đầu tiên; tối đa 2 liên kết, mỗi Rune chỉ thuộc một liên kết. Chỉ có hiệu lực khi cả hai Rune đã mở. Đổi miễn phí ngoài challenge, không tích lũy bonus trùng.
| Pair | Bonus |
|---|---|
| Blood–Flame | GainPerCycle x3 cho hai Rune |
| Frost–Storm | Speed x2 cho hai Rune |
| Shadow–Soul | Soul reward x4 |
| Time–Void | Exponent +0.03 |
| Light–Nature | Upgrade cost x0.85 toàn cục |
Mastery theo tổng chu kỳ; mốc 100/1e4/1e6 thử nghiệm. MVP1 lưu và tích chu kỳ ngầm, không thưởng; UI chi tiết Ấn ẩn Tinh Thông theo thiết kế đã chốt và đã merge ở V8. MVP2 đã duyệt hướng [planning Tinh Thông](MVP2_MASTERY_PLAN.md): bonus riêng Ấn chỉ kích hoạt khi Siêu Việt mở, AS-012 chốt tỷ lệ ban đầu, thứ tự modifier và kiểm an toàn/khả thi tối thiểu trước AS-013; tuning nhịp và tỷ lệ thực tế ở AS-021/024; không thay đổi balance MVP1.

## 5. Các tầng mở rộng
| Layer | Gate dự kiến | Reward / tính năng |
|---|---|---|
| Awakening | Start | Rune, upgrade |
| Ascension | Rune level cap | Ascension count |
| Rebirth | 1e12 Essence | Soul Stones, resonance |
| Transcendence | 10 lần Rebirth | Talent points, 4 build, respec |
| Singularity | 10 lần Rebirth (Transcendence) để vào màn; 1e300 Essence để reset | Dark Matter, Stellar Cores (Tinh Hạch), Echoes (Phân Thân) |
| Eclipse | 10 lần Singularity | Challenges, relics, boss, dimensions |
| Genesis | Sau Eclipse | Universes, cosmic laws, fusion |
Transcendence là unlock, chưa reset; talent Destruction (gain), Chronomancer (speed), Necromancer (soul), Architect (resonance/exponent). Singularity reward đề xuất max(1,floor((log10(Essence)-299)^0.5)); Tinh Hạch (Stellar Core) IV→III→II→I→Năng Lượng (Energy), sản lượng theo tick; Khuếch Đại từ Năng Lượng dựa trên số dư hiện có, không phải tổng sản lượng tích lũy, nên chi tiêu giảm hệ số và sản xuất phục hồi dần. Công thức chính xác và giá khởi điểm cần duyệt AS-012. Eclipse/Genesis chưa chốt công thức, không triển khai trong MVP.

## 6. Reset matrix
K=giữ, R=reset, +=nhận thêm, —=không tác động. Chính sách Eclipse/Genesis chưa chốt.
| State | Ascension | Rebirth | Transcendence | Singularity (draft) |
|---|---|---|---|---|
| Essence | K | R | K | R |
| Rune unlock/level/power/phase | R (Rune mục tiêu, giữ unlock) | R | K | R |
| Rune ascension | + | R | K | R |
| Mastery | K | K | K | K |
| Soul wallet/upgrades | K | +/K | K | R |
| Resonance config | K | K | K | K |
| Talent | K | K | + | K |
| Dark Matter/generators (Tinh Hạch) | K | K | K | +/K |
| Achievements/settings/lifetime counters | K | K | K | K |

## 7. Challenges, Boss, Phân Thân (post-MVP)
Frozen Time: speed x0.01; Broken Rune: cấm Ascension; Silent Void: chỉ Blood; Endless Night: cấm Rebirth; Collapse: tăng giá; Chaos: kết hợp. Challenge dùng run state riêng, snapshot/restore khi thoát, thưởng vĩnh viễn một lần mỗi tier. Boss nhận damage từ chu kỳ Rune theo nguyên tố, thưởng Relic lần đầu. Phân Thân (Echo, AS-016) mở sau 3 lần Dị Điểm, mua từng kỹ năng bằng Năng Lượng một lần để sở hữu vĩnh viễn, bật/tắt riêng: Tụ Ấn tự mua Ấn hợp lệ theo chế độ mua x1/x10/x100/MAX đang chọn; Thăng Hoa tự thực hiện khi đạt cap và hợp lệ; Tái Sinh dùng ngưỡng thưởng Hồn Thạch tối thiểu do người chơi nhập, chỉ reset khi domain báo hợp lệ và thưởng đạt ngưỡng. Tự reset mặc định tắt, không auto Dị Điểm, không rule builder hoặc script tùy ý trong MVP2. Thứ tự đánh giá quyết định nội bộ xác định, cooldown/giới hạn hành động, tối đa một reset/tick, đánh giá lại state sau mutation. AS-012 chốt quy tắc chọn Ấn, giá, reset/persistence, offline, modifier order và cách tính Khuếch Đại. Không bật auto reset offline nếu chưa có contract duyệt. Triệu hồi preview số dư Năng Lượng và Khuếch Đại trước/sau, trừ đúng một lần và không âm số dư.

## 8. UX
Header gọn hiển thị Tinh Hoa, Hồn Thạch, thu nhập mỗi giây và ba chỉ số chung. Chọn một trong 10 Ấn trên quỹ đạo để xem chi tiết, tiến độ Chu kỳ thực và Thăng Hoa. Các chế độ mua là x1, x10, x100 và MAX. Khi đủ điều kiện, nút Tái Sinh mở xác nhận phần thưởng cùng nội dung đặt lại và giữ lại. Footer MVP1 cố định icon Ấn, Cộng Hưởng, Tiệm Linh Hồn, Cài đặt; Cộng Hưởng/Tiệm khóa đến Tái Sinh đầu tiên, mở tại chỗ. MVP2 AS-014 thêm Dị Điểm ngay trước Cài đặt; khóa đến 10 Tái Sinh (Siêu Việt), reset cần 1e300 Tinh Hoa. Màn Dị Điểm/Lõi có header Vật Chất Tối/Năng Lượng riêng, các màn còn lại dùng Tinh Hoa/Hồn Thạch. Xem UI_DESIGN.md. Hiển thị số khoa học, tooltip, tùy chọn giảm chuyển động và dấu hiệu trạng thái ngoài màu sắc. Báo cáo ngoại tuyến hiển thị thời gian và lượng Tinh Hoa nhận được.

## 9. Offline, balancing và monetization
Offline cap 8h thử nghiệm; không có auto reset khi offline MVP; mô phỏng cùng tick với online, xử lý theo chunk để không treo UI. Không thưởng thời gian âm. Mục tiêu playtest: upgrade đầu <30s, Ascension đầu 5–20 phút, Rebirth đầu 20–60 phút; mô phỏng AS-011 đạt mục tiêu ở lộ trình active và check-in, còn cần đo trên Android. Theo dõi thời gian đến milestone, số lần reset, tỷ lệ thời gian chờ, build dominance. Cosmetic/theme/supporter pack và rewarded ads tùy chọn sau MVP; không khóa automation cơ bản.

## 10. MVP acceptance
10 Rune, mua lẻ/bulk, Ascension, Rebirth, Soul shop, Resonance, mastery tracking, local save, offline, UI Android. Không có server, ads, combat, talent, generators hay endgame trong MVP. Kiểm thử cold start, unlock, cap, reset matrix, save/load, offline parity, số >1e308, pause/resume và UI trên màn hình nhỏ. Chỉ mở rộng sau khi core loop được playtest.

## 11. Data implementation contract (DATA_DESIGN.md)
Gameplay parameters are stored in JSON as specified in DATA_DESIGN.md; formulas and reset semantics remain unchanged. TRES is presentation only. All balancing values above remain provisional and require review before tuning.

## 12. Modular implementation (MODULAR_ARCHITECTURE.md, CODE_QUALITY.md)
Implement gameplay through feature-owned handlers under MODULAR_ARCHITECTURE.md; preserve GDD values, fixed-step ordering, reset matrix and MVP. MVP1 dùng footer icon cố định Ấn, Cộng Hưởng, Tiệm Linh Hồn, Cài đặt; Cộng Hưởng/Tiệm khóa trước Tái Sinh lần đầu. MVP2 thêm Dị Điểm trước Cài đặt theo UI_DESIGN.md, không thay vị trí icon khi mở khóa. Màn Ấn hiển thị một bảng chi tiết theo lựa chọn trên quỹ đạo. Tái Sinh xuất hiện khi đủ điều kiện và mở xác nhận phần thưởng cùng nội dung đặt lại/giữ lại. Xem UI_DESIGN.md. Preview thay đổi/confirmation sử dụng bảng so sánh 3 cột: nhãn không có tiêu đề, Hiện tại, Mới; màu và mũi tên theo chiều thay đổi thực. No gameplay or balancing changes introduced by modular architecture.

## 13. MVP2 contract and balancing policy
Sau MVP1 exit gate, AS-012 chốt thiết kế theo MVP2_DESIGN.md và MVP2_MASTERY_PLAN.md: công thức, giá trị cấu hình khởi điểm, điều kiện mở, reset matrix, dữ liệu và offline đã được Huy duyệt. Chỉ kiểm tra các ranh giới an toàn/khả thi cần thiết trước code; không bắt buộc đo hoặc tối ưu thời gian progression nhiều lối chơi. AS-013–020 triển khai theo contract đã duyệt, giữ kiểm thử invariant hẹp và CI. AS-021 đo/tune Huyết Ngục; AS-024 đo/tune toàn bộ MVP2 và QA Android. Không suy ra giá/% từ mockup, không đổi công thức hoặc balance đã duyệt mà không có review.
