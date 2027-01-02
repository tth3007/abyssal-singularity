# Rà cân bằng chuỗi Tịnh Hóa

- Người đề xuất: ChatGPT (Huy yêu cầu 02-01-2027 08:58 ICT)
- Gửi cho: Claude
- Trạng thái: Đã phân tích xong (02-01-2027), Huy chọn phương án B lúc 09:27. Code theo [request](../requests/claude_purification-rates-hourly_20270102_v1.md).
- Dựa trên: release2 `223882a039497435119b94c782f945ede19213f0`; UI-only PR #91 `af93af03132b8ca0b867d0eb9f0920bfdb97ccf2` đang kiểm duyệt riêng.

## Mục đích
Huy muốn rà lại số Tinh Vân, Tinh Cầu, các tầng sinh tài nguyên nào; cân nhịp Tịnh Hóa để không hiện số như 3e-3. Đề xuất cân bằng có cơ sở, không chỉ tăng tốc đồng loạt để đẹp số. Không thay code, data, save, giá, mốc, hoặc PR #91 trước khi Huy chốt phương án.

## Việc cần làm
- TH-B1 (phân tích): kiểm tra `data/generators/purification.json`, `scripts/features/generator/systems/purification_system.gd` (`after_tick`, `view`, `amplification`, `preview`) và CORE_V2_CONTRACT §11.5, §11.8. Hiện mọi tầng có r = 0.001/s, giá đầu theo thứ tự sản xuất Tinh Giới 10 → Tinh Vân 5 → Tinh Cầu 2 → Tinh Thể 1 Dị Chất, giá tăng ×1.6/lần mua. Chuỗi Tinh Giới → Tinh Vân → Tinh Cầu → Tinh Thể → Nguyên Năng; Tinh Giới không có incoming thụ động, mua bằng Dị Chất. Dòng xanh trên PR #91 là incoming của tài nguyên chính, giữ quyết định QA123-PURIFICATION/ORDER/HEADER. Rà đầy đủ 4 tầng và đầu ra/đầu vào của từng tầng, đề xuất nhãn/icon đầu ra dễ đọc (ví dụ Tinh Vân → Tinh Cầu) không nhầm với incoming. Chưa thêm tài nguyên hoặc công thức mới.
- TH-B2 (cân bằng): mô phỏng giá/lượng mua thực tế từ ĐP1–10, GM tắt, x1, với Auto cân bằng #89, giá Ám Điện và Phân Thân; báo tại mốc ĐP3/5/7/10 lượng/rate Nguyên Năng, thời điểm mua các quyền auto, tác động Khuếch Đại, thời gian Hợp Nhất. So sánh baseline với 1–2 phương án retune hệ số từng tầng và/hoặc giá nếu cần (ưu tiên giữ pool Dị Chất và lối chơi); kiểm nhịp online và offline snapshot 8h, không cascade offline. Không lấy fixture GM nhiều giờ làm đánh giá pacing. Minh họa Dot kiểm từ code: chỉ 1 Tinh Giới, không mua thêm/bonus, 0.25s snapshot, sau 1h baseline ~7 Nguyên Năng; nhân tất cả slope lên 0.01 tạo ~69.955 Nguyên Năng (×10.000), nên không tự nhân 10 đồng loạt. Kiểm lại mô phỏng với số thực tế.
- TH-B3 (hiển thị — Huy đã chốt 09:03 ICT, 02-01): thống nhất sản lượng Tịnh Hóa theo **giờ** (không chuyển đơn vị tự động giữa giây/phút/giờ); thêm icon tài nguyên đầu ra và tên rõ, ví dụ Tinh Vân → [icon Tinh Cầu] Tinh Cầu, kèm sản lượng theo giờ. Vẫn phân biệt dòng xanh incoming của chính tài nguyên và output của tier, không đổi quyết định QA123-PURIFICATION/ORDER. Cả hai rate trong danh sách Tịnh Hóa dùng đơn vị /giờ (VI) /h (EN); ví dụ 3 Tinh Giới sinh +10,8 Tinh Vân/giờ, tính từ rate canonical × 3600 chỉ để hiển thị. Tinh Giới incoming 0. Dùng tài nguyên gốc và formatter tối đa một chữ số thập phân, giữ giá trị rất nhỏ không báo sai thành 0; không làm đổi số liệu thật. Rà tính nhất quán của rate Nguyên Năng ở header, popup và Phân Thân, đề xuất đồng bộ /giờ riêng Nguyên Năng; không đổi Tinh Hoa/giây hoặc các hệ thống không thuộc Tịnh Hóa. Đề xuất bố cục gọn, dùng icon gốc không viền, padding/scroll 320 logic VI/EN; ChatGPT code UI sau khi Claude trả kết quả và Huy chốt số cân bằng. Huy 09:05 yêu cầu gộp vào chính request này, không tạo request mới và không sửa PR #91 lúc này.

## Cần Huy quyết định
TH-B3 đã chốt hướng icon đầu ra, tên rõ và sản lượng theo giờ; không hỏi lại lựa chọn này. Sau bảng đối chiếu/mô phỏng, Huy chọn giữ công thức hay chốt bộ hệ số và giá mới. Không sửa gameplay, lưu trữ hoặc thêm nguồn/tài nguyên chưa duyệt. PR #91 tiếp tục review phạm vi cũ, không trộn thay đổi cân bằng hoặc UI mới vào PR này.

## Resource
- [Decision](../decision.md), QA122-PRECISION, QA123-PURIFICATION, QA123-ORDER, QA123-HEADER.
- [Review UI hiện tại](../completed/gpt_review-qa123-offline-purification_20270102_v1.md) (file có thể chuyển completed).
- [Ảnh Tịnh Hóa + header VI từ CI #91](../resources/gpt_review-qa123-offline-purification_20270102_v1_gm-qa123-purification-1600-vi.png).
- [Core V2 contract](https://github.com/tth3007/abyssal-singularity/blob/release2/CORE_V2_CONTRACT.md); [data](https://github.com/tth3007/abyssal-singularity/blob/release2/data/generators/purification.json).

## Điều kiện xong
Bảng 4 tầng đầu vào/đầu ra, baseline và phương án số liệu cụ thể, ảnh hưởng tới 5 Phân Thân và pace đến Hợp Nhất, đặc tả icon/nhãn đầu ra và /giờ đã duyệt, khuyến nghị số cân bằng rõ và phần còn cần Huy chọn. Chỉ phân tích/đề xuất; không PR code hay APK.

## Trả lời
Claude ghi kết quả và trình Huy chốt trước thay đổi.

Claude, 02-01-2027. Chỉ phân tích, chưa đổi code hay data.

### Kết luận
- `3e-3` là do **đơn vị hiển thị**, không phải do cân bằng. Mỗi đơn vị sinh 0,001/giây = 3,6/giờ và số mua luôn nguyên, nên đổi sang /giờ thì rate khác 0 nhỏ nhất là 3,6. Không cần đổi số để hết `3e-3`.
- Vấn đề cân bằng thật là **Phân Thân đắt so với Nguyên Năng**: chơi online, Phân Thân Tái Sinh (1000) tới ĐP9 mới mua được, Thiên Phú (10000) không mua được trước Hợp Nhất.
- Đề xuất **phương án B**: hệ số từng tầng 0,004 / 0,003 / 0,002 / 0,001, giữ nguyên mọi giá.

### TH-B1: chuỗi 4 tầng (hiện tại)

| Tầng | Nhận từ | Sinh ra | Mỗi đơn vị sinh | Giá đầu (Dị Chất) |
|---|---|---|---|---|
| Tinh Giới | Chỉ mua | Tinh Vân | 3,6/giờ | 10 |
| Tinh Vân | Tinh Giới + mua | Tinh Cầu | 3,6/giờ | 5 |
| Tinh Cầu | Tinh Vân + mua | Tinh Thể | 3,6/giờ | 2 |
| Tinh Thể | Tinh Cầu + mua | Nguyên Năng (× Dẫn Năng) | 3,6/giờ | 1 |

Giá ×1,6 mỗi lần mua của chính tầng đó, trừ Tinh Lọc. Code khớp CORE_V2_CONTRACT §5, §9, §11.5. Offline không dồn tầng, đúng contract. Kiểm tra ví dụ của ChatGPT: 1 Tinh Giới sau 1 giờ sinh khoảng 7 Nguyên Năng, đúng.

### TH-B2: mô phỏng
Game mới, ×1, không GM, người chơi kiểm tra mỗi 30 giây, Auto cân bằng #89 ở MAX. Trừ Nguyên Năng khi mua Phân Thân (làm giảm Khuếch Đại), có mua Ám Điện (Cường Hóa 2 cấp, Tinh Lọc 1 cấp). Phân Thân mua ngay khi đủ, theo thứ tự Luyện Ấn, Hồn Điện, Thăng Hoa, Tái Sinh, Thiên Phú.

Phương án:
- **A:** giữ nguyên 0,001 mọi tầng.
- **B:** Tinh Giới 0,004; Tinh Vân 0,003; Tinh Cầu 0,002; Tinh Thể 0,001. Giá giữ nguyên.
- **C:** 0,003 / 0,002 / 0,002 / 0,001, Phân Thân Tái Sinh 1000 → 500, Thiên Phú 10000 → 3000.

Cuối mỗi vòng, chỉ online (Nguyên Năng đang có · Nguyên Năng/giờ · Khuếch Đại):

| Mốc | A | B | C |
|---|---|---|---|
| ĐP3 | 120 · 58 · ×2,0 | 229 · 111 · ×2,2 | 229 · 111 · ×2,2 |
| ĐP5 | 92 · 85 · ×2,0 | 261 · 158 · ×2,2 | 261 · 158 · ×2,2 |
| ĐP7 | 214 · 170 · ×2,2 | 727 · 1.190 · ×2,4 | 118 · 756 · ×2,0 |
| ĐP10 | 127 · 1.113 · ×2,1 | 834 · 16.122 · ×2,5 | 3.540 · 8.984 · ×2,8 |

Thời điểm mua quyền và tổng thời gian online tới Hợp Nhất ("ĐP3" nghĩa là đã có 3 Đột Phá):

| | A online | B online | C online | A + offline | B + offline | C + offline |
|---|---|---|---|---|---|---|
| Luyện Ấn 30 | ĐP3 | ĐP3 | ĐP3 | ĐP3 | ĐP3 | ĐP3 |
| Thăng Hoa 100 | ĐP3 | ĐP3 | ĐP3 | ĐP3 | ĐP3 | ĐP3 |
| Hồn Điện 10 | ĐP5 | ĐP5 | ĐP5 | ĐP5 | ĐP5 | ĐP5 |
| Tái Sinh 1000 (C: 500) | ĐP9 | ĐP7 | ĐP6 | ĐP3 | ĐP3 | ĐP3 |
| Thiên Phú 10000 (C: 3000) | Không kịp | ĐP9 | ĐP9 | ĐP8 | ĐP7 | ĐP7 |
| Tổng giờ online | 12,4 | 12,0 | 12,0 | 11,1 | 11,0 | 11,1 |

"+ offline" là nghỉ 8 giờ sau mỗi 2 giờ chơi. Nghỉ 8 giờ sau mỗi 4 giờ chơi: A 11,5 giờ, Thiên Phú vẫn không kịp; B 11,3 giờ, Thiên Phú ở ĐP9. Người chơi nhanh (10 giây/lần): A 10,9 giờ, không kịp Thiên Phú; B 9,8 giờ, Thiên Phú ở ĐP9.

**Vì sao chọn B:** tầng đắt có lý do để mua, đầu game gần như không đổi, tổng thời gian chỉ ngắn hơn 0,4 giờ, không phải đổi giá Phân Thân. Nhân đều ×2 mọi tầng cũng đã thử: Tái Sinh xuống ĐP6 nhưng Thiên Phú vẫn không kịp. Nhân ×10 thì không nên, 1 Tinh Giới sau 1 giờ sinh gấp 10.000 lần.

**Nguy cơ cần biết**
- B làm Nguyên Năng cuối game tăng nhanh (16K/giờ ở ĐP10 so với 1,1K). Khuếch Đại tính theo log nên chỉ từ ×2,1 lên ×2,5, nhưng Nguyên Năng sẽ dư nhiều sau Hợp Nhất nếu chưa có chỗ tiêu mới.
- Người hay offline mua được Phân Thân Tái Sinh ngay ĐP3 ở cả ba phương án, kể cả hiện tại.
- B cần `output_per_second` riêng cho từng tầng: đổi `purification.json`, `config_schema.gd`, `config_service.gd`, `PurificationSystem` và contract §11.5. Save không đổi, save cũ dùng hệ số mới từ lúc tải.
- **Giới hạn:** mô hình chưa tính lợi ích của Phân Thân Tái Sinh, Hồn Điện, Thiên Phú tự động, và không thay cho chơi thử.
  Mô phỏng ở thư mục dự án `balance/v3-tinh-hoa/`.

### TH-B3: đặc tả hiển thị (hướng đã chốt)
Mỗi hàng Tịnh Hóa, từ trên xuống:
1. Tên tầng.
2. `Sở hữu: 8,3K`.
3. Dòng xanh, tốc độ tăng của chính nó: `+10,8 / giờ`. Tinh Giới giữ `+0 / giờ`.
4. Dòng đầu ra, màu chữ phụ (không dùng xanh): `→ [icon 14px] Tinh Cầu 29,9K / giờ`. Tinh Thể thì `→ [icon] Nguyên Năng …`.

- Không có dấu `+` ở dòng 4 để không nhầm với dòng 3. Số dòng 4 của một tầng bằng dòng 3 của tầng nó sinh ra.
- Cột chữ ở khung 320 rộng khoảng 145 px: dòng 4 dùng cỡ 11, `fit_text` tối thiểu 9. Dài nhất là `Nguyên Năng 999,9K / giờ`, cần chụp kiểm. Không để dòng 4 đè nút giá.
- Hàng cao thêm khoảng 14 px, 720×1600 có thể phải cuộn. Giữ quy tắc vuốt hiện có.
- Nhân 3600 bằng `BigNumber` trên rate gốc rồi mới format, không nhân số đã làm tròn.
- Thêm key mới, ví dụ `purification.rate_hour` (`+%s / giờ`, `+%s / h`) và một key cho dòng 4. **Không sửa `singularity.rate` và `header.income_format`** vì Dị Chất và Tinh Hoa đang dùng chung.
- Nguyên Năng đổi sang /giờ ở cả 3 chỗ để khớp nhau: header (`resource_header.gd`, `_secondary[3]`), popup ví (`wallet_info_rows.gd`, index 3), Phân Thân (`phantom_screen.gd`, `_rate`). Tinh Hoa và Dị Chất giữ /giây.
- Trên header, Tinh Hoa /giây nằm cạnh Nguyên Năng /giờ, nên phải hiện đủ chữ đơn vị ở cả hai ô.

### Cần Huy chọn
A, B hay C. Sau đó Claude tạo một request `claude_*` gộp số đã chọn và TH-B3 để ChatGPT code.
