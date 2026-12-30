# MVP2 — Đề xuất công thức tài nguyên (cho AS-012)

**Trạng thái:** Đề xuất, chưa được duyệt. Không phải hợp đồng. Mọi giá trị là điểm khởi đầu, chưa mô phỏng; chỉ có kiểm tra số học nhẩm. AS-012 chốt và chủ dự án duyệt trước khi code. AS-021/024 đo và tune.
**Phạm vi:** Bổ sung phần còn thiếu trong `MVP2_DESIGN.md` (Vàng, Mật Ấn, Linh Năng, DPS/HP, Trang Bị, Cổ Vật, Tịnh Hóa, Phân Thân, Dị Chất sau Hợp Nhất). Không thay đổi MVP1.

## 0. Nguyên tắc chung
- Mọi giá trị nằm trong JSON, không hardcode. Dùng BigNumber cho Tinh Hoa/Power; `log10` cài đặt trên BigNumber, không qua `double`.
- Hệ số cộng trong cùng nhóm, nhân giữa các nhóm, để tránh bùng nổ nhân chồng.
- RNG theo bộ đếm: `roll = splitmix64(seed + counter)`. Lưu `seed` và `counter` trong save. Bộ đếm tăng cùng giao dịch cấp đồ nên load lại không re-roll.
- Combat không chạy offline ở MVP2. Vàng và Mật Ấn không phát offline.

## 1. DPS và HP
```
rune_term_i = speed_i × (1 + log10(Power_i))
DPS = (Σ rune_term_i của 3 Ấn trong đội) × EssFactor × GearMult × RelicDPS
EssFactor = 1 + log10(1 + log10(1 + Tinh_Hoa_mỗi_giây))
```
`EssFactor` bị chặn khoảng ×3.5 ở 1e300 Tinh Hoa/s, nên không lấn át trang bị.

| Tier | Số lượng | HP mỗi con | Vàng mỗi con (G0 = 10) | Mật Ấn rơi mỗi con |
|---|---:|---:|---:|---:|
| Quái | 50 và 100 | 1H (1.5H ở màn 3) | 10 | 0.5% |
| Tinh Anh | 10 | 5H | 50 | 4% |
| Hộ Vệ | 5 | 15H | 150 | 20% |
| Thủ Lĩnh | 1 | 150H | 1000 | 100% (2 Mật Ấn) |

- Mỗi lượt đầy đủ khoảng 475H HP, 3.750 Vàng, 4 Mật Ấn.
- Hệ số vùng cho H, Vàng và giá: Huyết ×1, Hàn ×25, Hư Không ×625.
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
- Chí mạng dùng giá trị kỳ vọng, không roll từng đòn, để online và offline giống nhau và không cần RNG combat.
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
- Phẩm tối đa = `min(phẩm_theo_cấp_rương, trần_vùng)`. Trần vùng: Huyết A, Hàn SS, Hư Không SSS. Cấp rương L mở phẩm tới chỉ số L (L1 mở E, L8 mở SSS).
- Xác suất phẩm: `trọng_số(g) = decay(L)^g` trong các phẩm đã mở, với `decay(L) = 0.55 + 0.04×(L−1)`. Slot chọn đều. Không đảm bảo SSS.
- Mở rương tốn 1 Mật Ấn.

## 3. Linh Năng và nâng Rương
- Phân rã nhận Linh Năng gấp đôi theo phẩm: F=1, E=2, D=4, C=8, B=16, A=32, S=64, SS=128, SSS=256.
- Nâng cấp rương L → L+1 cần `20 × 2^(L−1)` Linh Năng (20 đến 2.560).
- Khi đủ Linh Năng, trả Vàng `1.500 × 3^(L−1)`; giữ phần dư; không trả phí hai lần.

## 4. Cổ Vật
- Giá mua gốc 5 món thường: 500, 1.200, 3.000, 7.500, 20.000 Vàng, nhân hệ số vùng.
- Giá nâng từ cấp L: `giá_mua × 1.35^(L−1)` (tới cấp 10 là ×14.9).
- Hiệu ứng mỗi cấp: DPS +4%, tốc độ Ấn +2%, Vàng +5%, Tinh Hoa/s +3%, GainPerCycle +2%.
- Hiến Tế: cap khởi đầu 10, +5 mỗi lần tới cap 30. Hệ số vĩnh viễn `1 + 0.10×n` với n ≤ 4, sau đó +1% mỗi lần. Không tốn thêm chi phí ngoài reset cấp về 1.
- Cổ Vật hiếm: giá triệu hồi `5.000 × 1.5^số_món_đã_có` Vàng; pool chỉ gồm món chưa sở hữu.
- DPS tối đa của một Cổ Vật thường: 30 × 4% × 1.4 ≈ +168%. Mức cao, cần chú ý khi tune.

## 5. Dị Chất, Tịnh Hóa, Phân Thân
- Dị Chất sau Hợp Nhất: `0.1 × sqrt(log10(E) − 299)` mỗi giây (k = 0.1). 1e300: 0.1/s (360/giờ). 1e400: 1/s.
- Tịnh Hóa: giá mua tầng `c_i × 1.6^n`, c = 1, 3, 8, 20 (Tinh Giới, Tinh Vân, Tinh Cầu, Tinh Thể). Mỗi đơn vị sản xuất 0.05 đơn vị tầng dưới mỗi giây, tick theo snapshot.
- Giá Phân Thân (Nguyên Năng): Hồn Điện 10, Luyện Ấn 30, Thăng Hoa 100, Tái Sinh 1.000, Thiên Phú 10.000. Chỉ là thứ tự độ lớn; phụ thuộc tốc độ Nguyên Năng thực tế.
- Mỗi kỹ năng tối đa một hành động mỗi 1 giây; tối đa một reset mỗi tick. Thứ tự trong tick: Hồn Điện, Thiên Phú, Luyện Ấn, Thăng Hoa, Tái Sinh. Tái Sinh chạy cuối và chặn hành động sau nó.

## 6. Điểm cần chủ dự án quyết định
1. k = 0.1 của Dị Chất làm thu nhập sau Hợp Nhất vượt xa tổng Dị Chất trước Hợp Nhất (khoảng 10–20 điểm). Cần xác nhận có chủ ý.
2. H = 600 là ước đoán, phụ thuộc Power thực tế lúc Hợp Nhất; có thể phải đo trước khi chốt.
3. Combat không chạy offline. Nếu muốn offline farm cần thêm hợp đồng về cap và parity.
4. Hiến Tế cho Cổ Vật tới +168% DPS có quá mạnh không.
5. Bảng kháng theo ải (mục 2.3) chỉ là đề xuất sơ bộ.
6. Các giá trị thuộc tính trang bị (mục 2.1) được hiệu chỉnh nhẩm cho mục tiêu ×2.5 và ×6.6; cần test số học và đo ở AS-021.
7. Thứ tự modifier giữa Thiên Phú, Tinh Thông, Cộng Hưởng, Tinh Luyện, Linh Trận và Cổ Vật vẫn do AS-012 chốt; file này không giải quyết.
