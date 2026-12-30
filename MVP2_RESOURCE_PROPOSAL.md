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
| Phẩm | F | E | D | C | B | A | S | SS | SSS |
|---|---|---|---|---|---|---|---|---|---|
| Bonus slot `5% × 1.55^k` | 5% | 7.8% | 12% | 18.6% | 28.8% | 44.7% | 69% | 107% | 166% |

- Trọng số slot: Vũ Khí Chính 1.0, Vũ Khí Phụ 0.6, Nón 0.5, Giáp 0.5, Áo Choàng 0.4, Giày 0.4 (tổng 3.4).
- `GearMult = 1 + Σ(bonus_phẩm × trọng_số)`. Đủ bộ A: ×2.5. Đủ bộ SSS: ×6.6.
- Chỉ số cố định theo phẩm, không roll biên độ.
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
5. Thứ tự modifier giữa Thiên Phú, Tinh Thông, Cộng Hưởng, Tinh Luyện, Linh Trận và Cổ Vật vẫn do AS-012 chốt; file này không giải quyết.
