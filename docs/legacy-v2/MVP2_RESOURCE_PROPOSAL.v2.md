> **LEGACY V2 — PENDING FOR V3.** Historical V2 reference only; not an active V3 requirement. V2 completion statuses below are historical and unchanged. No gameplay, UI scene or workflow is carried into V3 unless separately approved.

# MVP2 — Đề xuất công thức tài nguyên (cho AS-012)

**Trạng thái:** Proposal lịch sử trước AS-012, không phải hợp đồng. Giá trị trong file này là ứng viên ban đầu; contract AS-012 được owner duyệt chốt giá trị khởi điểm, AS-021/024 đo và tune.
**Phạm vi:** Bổ sung tham số dự kiến cho [MVP2_DESIGN.md](MVP2_DESIGN.md), bao gồm Vàng, Mật Ấn, Linh Năng, Cổ Phù, DPS/HP, Trang Bị, Cổ Vật, Tịnh Hóa, Phân Thân, Dị Chất sau Hợp Nhất. Không thay đổi MVP1. **Quy tắc đã duyệt trong MVP2_DESIGN.md / MVP2_THUC_TINH_DESIGN.md và PR #39 có ưu tiên; file này chỉ là đề xuất số liệu AS-012, không thay thế hợp đồng hoặc cấp quyền triển khai.** AS-012 tái sử dụng nguyên công thức và số liệu ứng viên nếu không mâu thuẫn thiết kế, vượt qua kiểm số học/guard/invariant và tính khả thi hẹp; chỉ sửa khi có lỗi, thiếu dữ liệu hoặc lý do cụ thể, không tính lại từ đầu hay chạy mô phỏng rộng. Báo bảng giữ nguyên/sửa/TBD để Huy duyệt. Tám ví chung; mảnh Cổ Vật hiếm theo từng ID, không phải ví thứ chín.

Xem [bảng giữ/sửa của AS-012](MVP2_AS012_CONTRACT.md#1-phân-định-quyết-định) và contract baseline đã được Huy duyệt 2026-12-30. Khi PR AS-012 merge, contract này là chuẩn triển khai; file proposal giữ làm tham chiếu lịch sử, các giá trị cân bằng vẫn cần đo ở AS-021/024.

## 0. Nguyên tắc chung
- Mọi giá trị nằm trong JSON, không hardcode. Dùng BigNumber cho Tinh Hoa/Power; `log10` cài đặt trên BigNumber, không qua `double`.
- Hệ số cộng trong cùng nhóm, nhân giữa các nhóm, để tránh bùng nổ nhân chồng.
- RNG theo bộ đếm: ứng viên `roll = splitmix64(seed + counter)`. AS-012 chốt kiểu số 64-bit, ánh xạ roll không bias, stream/định danh roll và serialization determinism; không dùng overflow không xác định. Lưu seed/counter, ledger kết quả, purse/fragment charge/grant và pity trong cùng giao dịch; load lại không re-roll hoặc nhận thưởng hai lần.
- Đề xuất MVP2: combat chỉ chạy online trong game; Vàng, Mật Ấn và Cổ Phù không phát offline; không auto retry boss/reset khi load. AS-012 xác nhận trước code; offline simulation Ấn/Tịnh Hóa theo hợp đồng riêng, không tự Tái Sinh/Đột Phá offline.

## 1. DPS và HP
```
rune_term_i = speed_i × (1 + max(0, log10(Power_i)))
DPS = (Σ rune_term_i của 3 Ấn trong đội) × EssFactor × GearMult × RelicDPS
EssFactor = min(3.5, 1 + log10(1 + log10(1 + Tinh_Hoa_mỗi_giây)))
```
`EssFactor` nguyên bản chỉ tăng chậm, không có chặn thật: tại 1e300 ≈3.479 và vẫn tăng nếu số lớn hơn. Để hợp đồng bounded DPS được rõ, đề xuất cap ×3.5 (AS-012 duyệt). Chỉ dùng Tinh Hoa/giây, không số dư; Power/speed của tối đa 3 Ấn đã mở; với Power≤0 hoặc 0 Ấn hợp lệ, xử lý guard theo AS-012 (không log10(0), không phát kill ảo). Modifier áp dụng đúng một lần; DPS/HP, timeout/kháng và snapshot cần chốt.

| Tier | Số lượng | HP mỗi con | Vàng mỗi con (G0 = 10) | Mật Ấn rơi mỗi con |
|---|---:|---:|---:|---:|
| Quái | 50 và 100 | 1H (1.5H ở màn 3) | 10 | 0.5% |
| Tinh Anh | 10 | 5H | 50 | 4% |
| Hộ Vệ | 5 | 15H | 150 | 20% |
| Thủ Lĩnh | 1 | 150H | 1000 | 100% (2 Mật Ấn) |

- Mỗi lượt đầy đủ khoảng 475H HP, 3.750 Vàng, kỳ vọng 4,15 Mật Ấn (0,75 + 0,40 + 1 + 2) ở Huyết Vực; không phải lượng drop bảo đảm ngoài thưởng boss hợp lệ.
- Hệ số vùng cho H, Vàng và giá Cổ Vật theo vùng: Huyết ×1, Hàn ×25, Hư Không ×625. Mật Ấn và Cổ Phù cần bảng odds cấp tier/vùng riêng, xác suất hợp lệ 0..1; không nhân thẳng 25/625 vào xác suất. Cổ Phù chỉ roll độc lập từ Tinh Anh/Hộ Vệ/Thủ Lĩnh, không Quái, chưa chốt tỉ lệ/amount. Tặng 10 Mật Ấn một lần khi mở Thiên Thực.
- **H của Huyết Vực = 600** là ước lượng. Giả định log10(Power) lúc Hợp Nhất khoảng 100–250, DPS đầu khoảng 1.500, một lượt 3–4 phút. **Chưa đo**; phải kiểm ở AS-021.

## 2. Trang Bị
**Quyết định đã chốt (owner):** mỗi món có 1 chính + 1 phụ cố định theo slot và phẩm (roll để sau MVP2); giữ Xuyên Kháng, mỗi ải có kháng riêng, thử thách khó hơn thêm sau; mục tiêu `GearMult` đủ bộ A ≈ ×2.5 và đủ bộ SSS ≈ ×6.6.

### 2.1 Thuộc tính và gán slot
Giá trị "tương đương chính" = `hệ_số × x_phẩm`; thuộc tính phụ nhận 50% giá trị đó.

| Slot | Chính (100%) | Phụ (50%) |
|---|---|---|
| Vũ Khí Chính | Sát Thương % | Sát Thương Chí Mạng |
| Vũ Khí Phụ | Sát Thương % (×0.6) | Xuyên Kháng |
| Nón | Tỷ Lệ Chí Mạng | Sát Thương Thủ Lĩnh |
| Giáp | Sát Thương Thủ Lĩnh | Xuyên Kháng |
| Áo Choàng | Vàng % | Tỷ Lệ Rơi Mật Ấn % |
| Giày | Tốc Độ Công Kích | Linh Năng % |

Thang phẩm `x_k = 2.05 × 1.36^k` (k = 0 cho F đến 8 cho SSS):

| Phẩm | F | E | D | C | B | A | S | SS | SSS |
|---|---|---|---|---|---|---|---|---|---|
| x | 2.05 | 2.79 | 3.79 | 5.16 | 7.01 | 9.54 | 12.97 | 17.64 | 23.99 |

Hệ số và giá trị tương đương chính (đã nhân x) tại F / A / SSS:

| Thuộc tính | Hệ số / x | F | A | SSS | Ghi chú |
|---|---:|---:|---:|---:|---|
| Sát Thương % | 6.25% | 12.8% | 59.6% | 150% | Vũ Khí Phụ ×0.6 |
| Tỷ Lệ Chí Mạng | 1.2% | 2.5% | 11.4% | 28.8% | trần tổng 75% |
| Sát Thương Chí Mạng | 5% | 10.3% | 47.7% | 120% | slot phụ ×0.5; gốc +50% |
| Tốc Độ Công Kích | 2% | 4.1% | 19.1% | 48% | |
| Sát Thương Thủ Lĩnh | 2.5% | 5.1% | 23.8% | 60% | chỉ vs Tinh Anh/Hộ Vệ/Thủ Lĩnh |
| Xuyên Kháng | 1.2% | 2.5% | 11.4% | 28.8% | điểm phần trăm trừ vào kháng |
| Vàng % | 2.5% | 5.1% | 23.8% | 60% | |
| Rơi Mật Ấn % | 2% | 4.1% | 19.1% | 48% | nhân xác suất, slot phụ ×0.5 |
| Linh Năng % | 3% | 6.2% | 28.6% | 72% | slot phụ ×0.5 |

### 2.2 Công thức gộp
```
GearMult = (1 + ΣATK%)
         × (1 + CritRate_eff × CritDmg)
         × (1 + ΣSpeed%)
         × (1 + ΣBoss%)              [chỉ khi đánh Tinh Anh/Hộ Vệ/Thủ Lĩnh]
         × max(min_resistance_factor, 1 − max(0, kháng_ải − ΣXuyên))
CritRate_eff = min(0.75, ΣCritRate)
CritDmg      = 0.5 + ΣCritDmg
```
- Chí mạng dùng giá trị kỳ vọng, không roll từng đòn, để kết quả combat nhất quán và không cần RNG cho từng đòn.
- Hiệu chỉnh `×2.5` và `×6.6` tính cho **quái thường, kháng = 0, không tính Sát Thương Thủ Lĩnh và Xuyên Kháng**. Cách tính nhẩm: đủ bộ A cho khoảng ×2.52, đủ bộ SSS khoảng ×6.62 (chưa chạy test).
- Khi đánh Tinh Anh/Hộ Vệ/Thủ Lĩnh, đủ bộ nhận thêm khoảng ×1.36 (A) và ×1.9 (SSS) từ Sát Thương Thủ Lĩnh.
- Vàng %, Rơi Mật Ấn % và Linh Năng % nằm ngoài `GearMult`; chúng nhân vào phần thưởng đúng một lần, cùng nhóm với Cổ Vật tương ứng.

### 2.3 Kháng của ải
**Vấn đề đã phát hiện khi tính thử:** Xuyên Kháng chỉ đạt 2.5% (F) đến 28.8% (SSS), trong khi kháng 0.5 cắt một nửa DPS. Với kháng cao, đồ phẩm thấp có `GearMult` dưới 1.0 (ví dụ đủ bộ F ở kháng 0.3 chỉ còn 0.92). Vì vậy kháng phải được thiết kế theo phẩm đồ người chơi dự kiến có ở vùng đó, và có sàn bảo vệ.

- Mỗi ải (cảnh) có một giá trị `resistance` trong JSON, 0 đến 0.9; validator từ chối giá trị ngoài khoảng này.
- Xuyên Kháng trừ trực tiếp vào kháng (điểm phần trăm), không có lợi thêm khi vượt kháng.
- **Sàn hệ số kháng:** `min_resistance_factor = 0.30` trong config. DPS không bao giờ bị kháng cắt quá 70%. Sàn chỉ có tác dụng với kháng rất cao (ví dụ thử thách sau này), không ảnh hưởng dải kháng dưới đây.
- Thử thách khó hơn sau MVP2 thêm `challenge_resistance_bonus` trong config; không cần đổi công thức.
- **Dải kháng đề xuất theo vùng** (kháng tăng dần từ ải đầu đến ải cuối trong vùng; thủ lĩnh dùng giá trị cao nhất của vùng):

| Vùng | Dải kháng | Trần phẩm vùng | Xuyên Kháng ở trần phẩm |
|---|---|---|---|
| Huyết Vực | 0 – 0.15 | A | 11.4% |
| Hàn Vực | 0.10 – 0.30 | SS | 21.2% |
| Hư Không Giới | 0.25 – 0.50 | SSS | 28.8% |

- **Hệ số kháng thực tế khi đủ bộ** (tính nhẩm bằng script, chưa kiểm bằng test):

| Tình huống | Hệ số kháng |
|---|---|
| Huyết Vực, kháng 0.15, đồ F | 0.87 |
| Huyết Vực, kháng 0.15, đồ A | 0.96 |
| Hàn Vực, kháng 0.30, đồ C | 0.76 |
| Hàn Vực, kháng 0.30, đồ SS | 0.91 |
| Hư Không Giới, kháng 0.50, đồ A | 0.61 |
| Hư Không Giới, kháng 0.50, đồ SSS | 0.79 |

- Ý đồ: ở mỗi vùng, người chơi mặc đồ phẩm thích hợp mất khoảng 0–10% DPS vì kháng; người chơi vào vùng với đồ thấp hơn một chút mất khoảng 15–40% và có động lực nâng phẩm hoặc phá kháng. Con số chỉ là hướng thiết kế; AS-012 chốt và AS-021 đo.
- Kháng có thể chỉ là một số vô hướng mỗi ải (bản này) hoặc theo nguyên tố của Ấn sau này; mở rộng theo nguyên tố nằm ngoài MVP2 và cần bảng ánh xạ Ấn → nguyên tố.

### 2.4 Rơi, phẩm và rương
- Phẩm tối đa = `min(phẩm_theo_cấp_rương, trần_vùng)`. Trần vùng: Huyết A, Hàn SS, Hư Không SSS. Ứng viên rương cấp 1–9: L1 mở E, L8/L9 mở SSS (L9 cải thiện odds, không mở phẩm mới); F=0...SSS=8; AS-012 quyết định cách mở phẩm và cap. Không đảm bảo SSS.
- Xác suất phẩm: `trọng_số(g) = decay(L)^g` trong các phẩm đã mở, với `decay(L) = 0.55 + 0.04×(L−1)`; chuẩn hóa tổng weights = 1, slot chọn đều. Preview odds thực theo cấp/vùng. Đây là ứng viên, chưa cân bằng.
- Mở rương tốn 1 Mật Ấn (đề xuất), nhận 1 gear instance. Popup so sánh hiện tại/mới; trang bị hoặc phân rã; đồ cũ về kho, không phân rã đồ đang equip, giữ atomic RNG/charge/grant.

## 3. Linh Năng và nâng Rương
- Phân rã nhận Linh Năng gấp đôi theo phẩm: F=1, E=2, D=4, C=8, B=16, A=32, S=64, SS=128, SSS=256.
- Nâng cấp rương L → L+1 cần `20 × 2^(L−1)` Linh Năng (20 đến 2.560).
- Khi đủ Linh Năng, dùng đúng ngưỡng và trả Vàng `1.500 × 3^(L−1)` trong một giao dịch; giữ phần dư Linh Năng, không trả phí hai lần. Cấp 1–9: 8 lượt nâng, giá trị Linh Năng 20..2.560; nếu cap khác, AS-012 sửa bảng.

## 4. Cổ Vật
- Giá mua gốc 5 món thường: 500, 1.200, 3.000, 7.500, 20.000 Vàng, nhân hệ số vùng.
- Giá nâng Cổ Vật thường/siêu cấp từ cấp L: `giá_gốc × 1.35^(L−1)` (L10→11 là ×14,89; L9→10 là ×11,03). Siêu cấp first-clear không bán, giá gốc nâng riêng theo JSON TBD. Làm tròn giá số nguyên theo AS-012.
- Hiệu ứng mỗi cấp: DPS +4%, tốc độ Ấn +2%, Vàng +5%, Tinh Hoa/s +3%, GainPerCycle +2%.
- Hiến Tế cả ba nhóm: chỉ tại cap; cap khởi đầu 10, +5 mỗi lần tới cap 30 (ứng viên), reset cấp về 1, giữ ownership, mảnh dư và tiến trình vĩnh viễn. Hệ số đề xuất `1 + 0.10×min(n,4) + 0.01×max(n−4,0)`; chỉ tăng một lần/giao dịch. Không phụ phí Vàng cho món hiếm. AS-012 chốt effect/cap/rounding; AS-021/024 đo stacking.
- **Cổ Vật hiếm (đã chốt PR #39):** 10 món, pool mở theo vùng; triệu hồi bằng Cổ Phù (khởi điểm 1/lượt), không dùng Vàng. Pool gồm cả món đã và chưa sở hữu; món mới cấp 1, món trùng nhận 10 mảnh đúng ID (không thêm instance). Nâng chỉ bằng mảnh của chính món, giá khởi điểm bằng cấp mới; 1→10 tổng 54 mảnh. Bảo hiểm món mới ở lượt thứ 10 liên tiếp không ra món mới nếu còn món chưa sở hữu trong pool, reset khi ra món mới; nếu sở hữu hết pool thì roll trùng bình thường. Mảnh dư giữ qua Hiến Tế; không tạo ví thứ chín. Tỉ lệ drop/pool weights/expansion-pity và giá mảnh chốt AS-012. 15 thường (5 mỗi vùng) + 10 hiếm + 3 siêu cấp first-clear = 28.
- Ví dụ ở cap 30, bốn lần hiến tế: một Cổ Vật DPS thường có hiệu ứng 30 × 4% × 1,4 = +168% (không phải giới hạn tối đa nếu hiến tế tiếp); cân bằng tổng các nhóm cộng/nhân ở AS-021/024.

## 5. Dị Chất, Tịnh Hóa, Phân Thân
- Dị Chất sau Hợp Nhất: nếu E (số dư Tinh Hoa) ≥ 1e300, ứng viên `0.1 × sqrt(log10(E) − 299)` mỗi giây (k = 0.1); dưới ngưỡng hoặc trước Hợp Nhất không phát passive. 1e300: 0.1/s (360/giờ). 1e400: ≈1,005/s. Không tiêu hao/cap Tinh Hoa, không cộng thưởng Đột Phá mỗi tick; giữ remainder và rounding vào ví theo AS-012.
- Tịnh Hóa: ứng viên giá mua bằng Dị Chất `c_i × 1.6^n`, c = 1, 3, 8, 20 (Tinh Giới IV, Tinh Vân III, Tinh Cầu II, Tinh Thể I); n là số mua của tier, cách đếm số sinh thụ động cần chốt. Mỗi đơn vị sinh 0,05 tầng dưới/giây, Tinh Thể sinh Nguyên Năng; snapshot tick nhất quán online/offline. Ứng viên Khuếch Đại = 1+0,5log10(1+Nguyên Năng hiện có), giảm khi tiêu Nguyên Năng. Kiểu số, rounding, balance chưa final.
- Giá Phân Thân (Nguyên Năng, ứng viên): Hồn Điện 10, Luyện Ấn 30, Thăng Hoa 100, Tái Sinh 1.000, Thiên Phú 10.000. Mốc mở không đổi: 3 Luyện Ấn/Thăng Hoa/Tái Sinh, 5 Hồn Điện, 7 Thiên Phú. Mua một lần, toggle độc lập, cảnh báo tiêu Nguyên Năng; giá có thể chỉnh theo nhịp sản xuất.
- Ứng viên cooldown mỗi kỹ năng tối đa một hành động/giây; thứ tự Hồn Điện, Thiên Phú, Luyện Ấn, Thăng Hoa, Tái Sinh, tối đa một reset/tick (AS-012 định nghĩa reset ưu tiên và hành động Thăng Hoa khiến Tái Sinh phải hoãn). Tái Sinh chạy cuối, chỉ online khi đủ quote/ngưỡng người dùng, mặc định tắt. Không auto Đột Phá. Thiên Phú chỉ khi Siêu Việt vòng hiện tại mở.

## 6. Điểm cần chủ dự án quyết định
1. k = 0.1 của Dị Chất làm thu nhập sau Hợp Nhất vượt xa tổng Dị Chất trước Hợp Nhất (khoảng 10–20 điểm). Cần xác nhận có chủ ý.
2. H = 600 là ước đoán, phụ thuộc Power thực tế lúc Hợp Nhất; có thể phải đo trước khi chốt.
3. Chốt đề xuất combat online-only, bao gồm Cổ Phù, và hợp đồng offline/parity/cap cho các hệ khác.
4. Hiến Tế cho Cổ Vật tới +168% DPS có quá mạnh không.
5. Bảng kháng theo ải (mục 2.3) chỉ là đề xuất sơ bộ.
6. Các giá trị thuộc tính trang bị (mục 2.1) được hiệu chỉnh nhẩm cho mục tiêu ×2.5 và ×6.6; cần test số học và đo ở AS-021.
7. Thứ tự modifier giữa Thiên Phú, Tinh Thông, Cộng Hưởng, Tinh Luyện, Linh Trận và Cổ Vật vẫn do AS-012 chốt; không nhân lặp DPS hay Tinh Hoa.
8. Cap EssFactor ×3,5, cấp Rương 1–9, tier/map drop Mật Ấn/Cổ Phù, trọng số pool và giá/probabilities cân bằng là ứng viên/TBD. Kiểm an toàn hẹp và feasibility trước code; đo nhịp thực AS-021/024, không chạy broad simulation tại AS-012.
