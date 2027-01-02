# Core V3 — Contract

**Trạng thái:** Phần 1 Linh Ấn đã được Huy duyệt ngày 02-01-2027 (mã V3-LA; bổ sung 1.10 đến 1.12 theo mã V3-P1-HD1, 1.13 đến 1.15 theo mã V3-P1-HD2; mỗi phần bổ sung có hiệu lực khi PR của nó được Huy duyệt merge, trong [decision.md](https://github.com/tth3007/abyssal-singularity/blob/dual/dual/decision.md)). Phần 2 Tái Sinh, Phần 3 Dị Điểm, Phần 4 Thiên Thực vẫn PENDING, chưa được code.

## Quy tắc chung
- Nhánh `release3` độc lập; thiết kế lại toàn bộ tính năng, loại bỏ gameplay/runtime UI V2. Giữ concept, khung viền, sizing, padding, icon/art, font và theme visual V2.
- V1/V2 và APK/save hiện hữu không bị sửa. Không mặc định tái sử dụng cơ chế hay công thức V2; tên trên asset chỉ là tham chiếu.
- Đề xuất thêm tính năng hoặc đổi số cần trình Huy duyệt, rồi cập nhật contract này trước code.
- APK QA V3 đầu tiên Huy duyệt 02-01-2027: 1.3.0/vc19, package riêng `org.abyssalsingularity.v3.qa`, feature `qa`, save QA V3 riêng, dùng certificate QA hiện có đã pin. Chưa phát hành public; V1/V2 không đổi.

## Phần 1. Linh Ấn

### 1.1 Vòng chơi
Mỗi Ấn tạo một loại Thạch theo chu kỳ. Người chơi đổi Thạch lấy Tinh Hoa để nâng cấp Ấn, hoặc giữ Thạch để mở Ấn mới và Thăng Hoa. Mục tiêu nhịp: chơi liên tục mở đủ 9 Ấn lần đầu sau khoảng 2 giờ.

### 1.2 Bảng số

| # | ID | Ấn | Thạch | Chu kỳ T (giây) | Tỉ lệ R | Giá mở U (Tinh Hoa) | Giá mở S (Thạch, mỗi loại cũ) | Giá gốc C |
|---|---|---|---|---|---|---|---|---|
| 1 | `kim` | Kim Ấn | Hoàng Thạch | 10 | 1 | có sẵn | 0 | 5 |
| 2 | `moc` | Mộc Ấn | Lục Thạch | 20 | 5 | 40 | 10 | 8 |
| 3 | `thuy` | Thủy Ấn | Lam Thạch | 30 | 25 | 300 | 30 | 15 |
| 4 | `hoa` | Hỏa Ấn | Viêm Thạch | 40 | 100 | 1.800 | 60 | 90 |
| 5 | `tho` | Thổ Ấn | Hồng Thạch | 50 | 500 | 10.800 | 100 | 540 |
| 6 | `nhat` | Nhật Ấn | Dương Thạch | 60 | 2.500 | 64.800 | 200 | 3.240 |
| 7 | `nguyet` | Nguyệt Ấn | Âm Thạch | 70 | 10.000 | 388.800 | 300 | 19.440 |
| 8 | `tinh` | Tinh Ấn | Xích Thạch | 80 | 50.000 | 2.332.800 | 450 | 116.640 |
| 9 | `thoi_khong` | Thời Không Ấn | Hỗn Độn Thạch | 90 | 250.000 | 13.996.800 | 700 | 699.840 |

Game mới: Kim Ấn cấp 1, chưa Thăng Hoa, 10 Tinh Hoa, mọi Thạch bằng 0.

### 1.3 Công thức
`L` là cấp, `A` là số lần Thăng Hoa (0 đến 10).

- **Cấp tối đa:** `Lmax = 50 + 25 × A`, cao nhất 300.
- **Thạch mỗi lượt:** `Q(L) = L × 2^floor(L / 25)`, số nguyên, là sản lượng gốc. Số Thạch nhận thật cộng thêm thưởng Cửu Cung, xem 1.13. Trả khi chu kỳ đầy, theo cấp tại lúc đó.
- **Giá từ cấp L lên L+1:** `P(L) = ceil(C × 1,1^(L−1))`, chỉ trả bằng Tinh Hoa. Mua nhiều cấp thì cộng giá đã làm tròn của từng cấp.
- **Mở Ấn n:** phải mở theo thứ tự. Trả `U(n)` Tinh Hoa và `S(n)` viên của **mỗi** loại Thạch thuộc các Ấn trước nó. Ấn mới có cấp 1, `A = 0`, chu kỳ bắt đầu từ 0.
- **Phá phong:** giá Tinh Hoa `U(n)` trả theo 3 phong, xem 1.10. Tổng giá không đổi.
- **Thăng Hoa:** khi `L = Lmax` và `A < 10`. Trả `10 × Q(Lmax)` viên Thạch của chính Ấn đó và `ceil(10 × C × 1,1^(Lmax−1))` Tinh Hoa. Sau đó `A` tăng 1, giữ nguyên cấp và tiến độ chu kỳ.
- **Tỉ lệ đổi:** 1 Thạch = `R × (1 + 0,5 × A)` Tinh Hoa. Tinh Hoa giữ phần lẻ 0,5, không làm tròn.

`1,1` phải tính đúng như phân số 11/10. Dùng số thực thường thì `90 × 1,1` ra hơn 99 một chút và `ceil` thành 100, sai giá. Giá nhỏ hơn 2^53 phải khớp tuyệt đối với [số đối chiếu](https://github.com/tth3007/abyssal-singularity/blob/dual/dual/resources/claude_v3-linh-an_20270102_v1_so-doi-chieu.json); lớn hơn thì sai số tương đối tối đa 1e-12. Giá hiển thị và giá trừ luôn là cùng một giá trị.

### 1.4 Đổi Thạch
- Đổi bằng tay, theo nấc 25%, 50% hoặc 100%; đổi từng loại hoặc tất cả. Mặc định 50%, game nhớ nấc đã chọn. Không đổi ngược Tinh Hoa về Thạch.
- Công tắc **Giữ Thạch cần dùng** bật sẵn, người chơi tắt được.
- Phần giữ của một loại = `S` của Ấn kế tiếp (0 khi đã đủ 9 Ấn), cộng `10 × Q(Lmax)` nếu Ấn của loại đó đang ở cấp tối đa và `A < 10`. Tắt công tắc thì bằng 0.
- Số Thạch đổi: `D = max(0, số dư − phần giữ)`. Nếu `D = 0` thì đổi 0, ngược lại đổi `max(1, floor(D × nấc))`.
- Tự đổi không có trong Phần 1; là phần thưởng ở Tái Sinh và cũng phải theo công tắc giữ.

### 1.5 Mua cấp
x1, x10, x100 mua đúng số đó, hoặc số cấp còn lại tới `Lmax` nếu ít hơn; thiếu Tinh Hoa thì nút tắt. MAX mua nhiều cấp nhất đủ tiền, không vượt `Lmax`. Không tự Thăng Hoa khi mua cấp.

### 1.6 Thời gian và offline
- Chu kỳ tính theo thời gian thật. Không cộng Thạch từng phần khi chu kỳ chưa đầy.
- Offline tính một lần cho mỗi Ấn: `t = clamp(thời gian vắng, 0, 28.800 giây)`; `lượt = floor((tiến độ + t) / T)`; cộng `lượt × Q(L)`; tiến độ mới là phần dư. Khi có Cửu Cung và Tụ Linh thì dùng công thức ở 1.13 và 1.14.
- Không tự mua, đổi, mở hay Thăng Hoa. Kết quả phải bằng chạy online cùng thời gian khi không thao tác.
- Đồng hồ máy bị chỉnh lùi thì thời gian vắng là 0 và lấy giờ hiện tại làm mốc mới.

### 1.7 Giao dịch và save
- Mỗi lần đổi, mua, mở, Thăng Hoa là một giao dịch: kiểm đủ điều kiện, trừ và cộng cùng lúc, lỗi thì không đổi gì.
- Save: schema riêng bắt đầu từ 1, thư mục `user://core_v3/real` và `user://core_v3/qa`. Không đọc, ghi, chuyển đổi hay xóa save V1/V2.
- Nội dung: Tinh Hoa; với mỗi Ấn là đã mở, cấp, số lần Thăng Hoa, tiến độ chu kỳ, số dư Thạch; nấc đổi, công tắc giữ, nấc mua, ngôn ngữ; thời điểm lưu.
- Ghi file tạm, kiểm lại, giữ bản sao trước khi thay. Dữ liệu sai thì dùng bản sao, không tự tạo game mới đè lên.
- Tinh Hoa và Thạch dùng kiểu số lớn ngay từ đầu.

### 1.8 UI
- **Header (Huy duyệt 14:05):** hàng trên chỉ icon + số Tinh Hoa, hai nút icon nhỏ Đổi Thạch và Cài đặt ngay sau; đường ngang có hạt kim cương; lưới 3x3 chỉ icon và số dư, không tên. Loại chưa mở thì mờ; cả lưới là vùng chạm mở bảng Đổi Thạch. Icon có tên truy cập/tooltip.
- **Body:** không có Ấn Đồ. Danh sách 9 Ấn, hàng cao 56: icon, tên, cấp trên cấp tối đa, số lần Thăng Hoa, Thạch mỗi lượt và chu kỳ, thanh chu kỳ, nút nâng cấp. Ở cấp tối đa nút thành Thăng Hoa kèm hai loại giá. Ấn kế tiếp hiện giá mở; các Ấn sau chỉ hiện điều kiện.
- **Footer:** giữ 5 icon như V2; 4 mục sau vẫn phong ấn.
- **Icon:** 9 icon Ấn lục giác, 9 icon Thạch và icon Đổi Thạch vàng → tím đã chốt. Stable ID, asset `assets/v3/linh_an/`. Kim kiếm, Thổ núi hồng. Thiên Phú ẩn cho đến khi có tính năng.
- **Bảng Đổi Thạch:** giữ 25%/50%/100%, công tắc Giữ Thạch cần dùng mặc định bật; bảng bốn cột Thạch (icon+số dư), Tỉ lệ, Giữ/cần, Đổi (nút + Tinh Hoa); màu đỏ nếu phần giữ chưa đủ, nút tắt khi không đổi được. Nút đổi tất cả và Đóng ghim dưới, danh sách cuộn khi cần.
- **Thưởng offline (V3-LA-OFFLINE-60, Huy duyệt 16:32):** vắng dưới 60.000 ms vẫn cộng và lưu Thạch như thường, không mở popup mới; từ 60.000 ms trở lên hiện popup khi có thưởng. Popup cũ đang chờ không mất khi vắng ngắn. Công thức và save giữ nguyên.
- **Ngôn ngữ:** VI triển khai trước; EN PENDING, không yêu cầu code hoặc ảnh EN trong Phần 1 đợt này. Kiến trúc localization vẫn mở để bổ sung sau.
- Khung rộng 320, chữ nhỏ nhất 10, vùng chạm tối thiểu 44. [Concept VI vòng 2 đã duyệt](art/v3/concepts/linh-an/README.md), kiểm QA 720×1600 và 720×1280 VI.

### 1.9 Kết quả mô phỏng
Chỉ là mô phỏng online, chưa có Tái Sinh và chưa chơi trên máy thật. Bật công tắc giữ, luôn đổi 25% / 50% / 100%: mở đủ 9 Ấn sau 121 / 119 / 116 phút. Tắt công tắc và đổi liên tục: sau 24 giờ vẫn dừng ở 6 Ấn. Tổng số lần Thăng Hoa là 16 sau 4 giờ và 32 sau 24 giờ, trên tổng 90. Số sẽ xem lại khi có Tái Sinh.

### 1.10 Phá Phong Ấn
Huy chọn làm ngày 02-01-2027 (V3-P1-HD1). Áp dụng cho Ấn kế tiếp; các Ấn sau nữa chưa phá được.

- Giá `U(n)` chia 3 phong: 20%, 30%, 50%. Bảng giá hiện tại chia ra số nguyên, không làm tròn; config có giá chia ra số lẻ thì báo lỗi khi nạp.
- Phong 1 và 2 chỉ trả Tinh Hoa. Phong 3 trả phần Tinh Hoa còn lại **và** `S(n)` viên mỗi loại Thạch cũ, rồi Ấn mở ngay ở cấp 1. Thiếu một trong hai thì nút tắt.
- Phá theo thứ tự, mỗi lần chạm một phong, không hoàn lại, không thưởng Thạch.
- Phần giữ Thạch ở 1.4 không đổi: vẫn giữ đủ `S` của Ấn kế tiếp từ phong 1.

| Ấn | Phong 1 | Phong 2 | Phong 3 |
|---|---|---|---|
| Mộc | 8 | 12 | 20 |
| Thủy | 60 | 90 | 150 |
| Hỏa | 360 | 540 | 900 |
| Thổ | 2.160 | 3.240 | 5.400 |
| Nhật | 12.960 | 19.440 | 32.400 |
| Nguyệt | 77.760 | 116.640 | 194.400 |
| Tinh | 466.560 | 699.840 | 1.166.400 |
| Thời Không | 2.799.360 | 4.199.040 | 6.998.400 |

### 1.11 Linh Lệnh
Huy chọn làm ngày 02-01-2027 (V3-P1-HD1). Mỗi Ấn có 6 mốc, làm theo thứ tự, tổng 54 mốc. Thưởng là Thạch của chính Ấn đó, số cố định.

| Mốc | Điều kiện | Thưởng (viên) | Tương đương |
|---|---|---|---|
| 1 | Cấp 10 | 10 | 1 lượt ở cấp 10 |
| 2 | Cấp 25 | 100 | 2 lượt ở cấp 25 |
| 3 | Cấp 50 | 600 | 3 lượt ở cấp 50 |
| 4 | Thăng Hoa lần 1 | 1.000 | 5 lượt ở cấp 50 |
| 5 | Cấp 75 | 3.000 | 5 lượt ở cấp 75 |
| 6 | Cấp 100 | 8.000 | 5 lượt ở cấp 100 |

- Nhận bằng tay, mỗi lần chạm một mốc, mỗi mốc một lần. Nhận muộn không được nhiều hơn. Đạt nhiều mốc cùng lúc thì nhận lần lượt.
- Chỉ hiện một mục tiêu. Mốc đã đạt mà chưa nhận luôn được ưu tiên, Ấn đứng trước trước. Nếu không có, chọn mốc kế tiếp của Ấn đã mở có tiến độ cao nhất, bằng nhau thì Ấn đứng trước. Mục tiêu đang hiện giữ nguyên tới khi nhận xong, trừ khi có mốc khác đã đạt; không cần lưu mục tiêu đang hiện.
- Tiến độ mốc cấp = `L / cấp của mốc`. Tiến độ mốc Thăng Hoa = phần nhỏ hơn giữa Thạch đang có và Tinh Hoa đang có so với giá Thăng Hoa, tối đa 1; khi chưa tới cấp 50 thì mốc này chưa xuất hiện vì mốc 3 phải nhận trước.
- Hết 54 mốc thì trả lại dòng tiêu đề Linh Ấn.

### 1.12 Save và UI của 1.10, 1.11
- **Save schema 2:** thêm số phong đã phá của Ấn kế tiếp (0 đến 2, về 0 khi Ấn mở; bằng 0 khi đủ 9 Ấn) và số mốc đã nhận của mỗi Ấn (0 đến 6, không vượt số mốc đã đạt; Ấn khóa bằng 0). Dữ liệu sai theo 1.7.
- **Chuyển từ schema 1:** đọc đúng luật schema 1, số phong và số mốc đã nhận bằng 0, giữ nguyên mọi giá trị khác, rồi ghi theo quy trình an toàn ở 1.7. Mốc đã đạt từ trước vẫn nhận được. Bản sao schema 1 cũng phải đọc được.
- Phá phong và nhận thưởng là giao dịch theo 1.7: thưởng và dấu đã nhận nằm trong cùng một lần ghi, lưu lỗi thì không nhận. Chạm nhanh hai lần không trả hoặc nhận hai lần.
- Offline không phá phong, không nhận thưởng.
- Công cụ GM QA phải đặt lại hai trường mới khi chỉnh cấp, Thăng Hoa hoặc reset, để không tạo save sai.
- **UI (Huy chốt concept vòng 4, 17:35–17:38, V3-P1-HD1-UI-FINAL và V3-P1-HD4-GRID):** tên hiển thị Ấn Lệnh. Giữ tiêu đề Linh Ấn (n/9), icon Ấn Lệnh căn trái cùng hàng x1–MAX căn phải, chấm vàng khi đạt chờ nhận; không hiện mục tiêu/thưởng ngoài. Popup có một mục tiêu, tiến độ, thưởng và nút Nhận; chọn xem 6 mốc mỗi Ấn là chỉ đọc, đủ 54 vẫn xem được. Vùng chạm tối thiểu 44. Hàng Ấn mở lưới cố định tên / icon level + cấp/cap / Thăng Hoa; dòng 2 sản lượng. Hàng Ấn kế tiếp 3 ổ khóa, đã trả thành tick xanh, phong 1/2 Phá phong chỉ Tinh Hoa, phong 3 Mở Ấn hiện Tinh Hoa + Thạch. Mở thì lóe 3 tick rồi ẩn, hiệu ứng ngắn không chặn. Vòng phong ấn A tím + khóa góc cho mọi Ấn/chapter footer chưa mở, không xích chéo. Hàng cao 56; chạm nhanh chặn lần thứ hai ở nút phá phong và Nhận. Không đổi luật, công thức hoặc schema. Xem UI_IMPLEMENTATION_SPEC.md.
- **Nhịp mô phỏng (bật giữ, luôn đổi 25% / 50% / 100%, nhận thưởng ngay):** mở đủ 9 Ấn sau 111 / 108 / 106 phút. Thay cho số ở 1.9 khi hai tính năng này có trong code.

### 1.13 Cửu Cung
Huy chọn làm ngày 02-01-2027 (V3-P1-HD2). Số trong 1.13 và 1.14 chưa mô phỏng nhịp, sẽ cân bằng sau APK 1.3.0 (V3-NHIP-SAU-APK).

Chín Ấn xếp theo lưới 3x3 của header, tạo 8 đường:

| Đường | Ấn |
|---|---|
| Ngang 1, 2, 3 | Kim, Mộc, Thủy · Hỏa, Thổ, Nhật · Nguyệt, Tinh, Thời Không |
| Dọc 1, 2, 3 | Kim, Hỏa, Nguyệt · Mộc, Thổ, Tinh · Thủy, Nhật, Thời Không |
| Chéo 1, 2 | Kim, Thổ, Thời Không · Thủy, Thổ, Nguyệt |

- **Bậc của một đường:** số mốc trong 25, 50, 100, 200 mà Ấn thấp cấp nhất trên đường đã đạt, từ 0 đến 4. Ấn chưa mở tính là cấp 0.
- `B` là tổng bậc của 8 đường, từ 0 đến 32.
- **Thạch nhận mỗi lượt:** `Qt(L) = floor(Q(L) × (100 + 5 × B) / 100)`, tính bằng số nguyên, áp dụng cho mọi Ấn đã mở. Cộng dồn, không nhân dồn; tối đa thêm 160%.
- Tự có hiệu lực ngay khi cấp đổi, không tốn tài nguyên, không cần nhận. Áp dụng cả online và offline.
- **Vẫn dùng sản lượng gốc `Q`:** giá Thạch khi Thăng Hoa và phần Giữ Thạch ở 1.4. Thưởng Linh Lệnh là số cố định. Tỉ lệ đổi không đổi.

Ví dụ: Kim 52, Mộc 50, Thủy 50, chưa mở Ấn khác thì `B = 2`; Kim nhận `floor(208 × 110 / 100) = 228`, Mộc nhận 220.

### 1.14 Tụ Linh
Huy chọn làm ngày 02-01-2027 (V3-P1-HD2).

- Luôn có đúng một Ấn được Tụ Linh, chạy nhanh hơn 50%. Mặc định là Kim Ấn. Chỉ chọn được Ấn đã mở.
- Đổi miễn phí, không có thời gian chờ. Thời gian trước lúc đổi tính theo Ấn cũ; mọi Ấn giữ nguyên tiến độ chu kỳ.
- Mở Ấn mới hay Thăng Hoa không tự đổi Ấn đang Tụ Linh.
- **Tiến độ lưu theo nửa mili giây** để không mất phần lẻ khi nhân 1,5. Một chu kỳ dài `2.000 × T` đơn vị. Mỗi mili giây thật cộng 3 đơn vị cho Ấn Tụ Linh, 2 đơn vị cho Ấn khác.
- **Lượt:** `floor((tiến độ + k × t) / (2.000 × T))`, với `t` là mili giây và `k` là 3 hoặc 2; tiến độ mới là phần dư. Dùng chung cho online và offline. Giới hạn offline vẫn là 8 giờ thật.

Ví dụ: Kim đang Tụ Linh, tiến độ 0, sau 20 giây chạy đúng 3 lượt. Thời Không đang Tụ Linh, tiến độ 0, vắng 8 giờ chạy 480 lượt (không Tụ Linh là 320).

### 1.15 Save và UI của 1.13, 1.14
- **Save schema 3**, sau schema 2 ở 1.12: thêm ID Ấn đang Tụ Linh và đổi tiến độ chu kỳ sang nửa mili giây. Bậc Cửu Cung không lưu, luôn tính từ cấp.
- **Chuyển từ schema cũ:** đọc đúng luật schema cũ, tiến độ nhân 2, Tụ Linh là Kim, giữ nguyên mọi giá trị khác. Schema 1 chuyển qua 2 rồi 3. Bản sao schema cũ cũng phải đọc được. Thời gian vắng trước lúc chuyển tính theo luật mới.
- ID Tụ Linh không có trong 9 Ấn hoặc là Ấn chưa mở thì là dữ liệu sai theo 1.7. Đổi Tụ Linh là giao dịch theo 1.7; lưu lỗi thì giữ Ấn cũ.
- Mốc cấp, 5% mỗi bậc và hệ số Tụ Linh nằm trong config có kiểm schema, để cân bằng sau APK không phải sửa logic.
- GM QA: chỉnh cấp thì bậc tự tính lại; reset đưa Tụ Linh về Kim.
- **UI Tụ Linh:** chạm icon Ấn trong hàng để chọn, vùng chạm 44, viền sáng ở Ấn đang chọn. Chu kỳ trên hàng hiện thời gian thật sau khi tăng tốc. Kéo danh sách không được đổi Tụ Linh.
- **UI Cửu Cung:** thêm tab trong bảng Đổi Thạch, gồm lưới 3x3, bậc từng đường, tổng thưởng và đường gần sáng nhất còn thiếu bao nhiêu cấp. Khi có đường lên bậc thì lưới header lóe một lần, không chặn thao tác. Header không thêm nút.
- Thạch mỗi lượt trên hàng Ấn hiện `Qt`, không hiện `Q`. Cần ChatGPT vẽ concept và Huy duyệt trước khi code UI.

## CI đã chốt
- CI R1 đã merge; Huy duyệt V3-CI-R2 mở một lần cho code/scene/test và JSON trong các thư mục đã định, giữ asset manifest/cây asset và kiểm runtime. Mọi thay đổi CI vẫn cần duyệt chính xác.

## Chưa chốt
- Phần 2, 3, 4; version, package và khóa ký Android; tên tiếng Anh của Ấn và Thạch (EN PENDING).
