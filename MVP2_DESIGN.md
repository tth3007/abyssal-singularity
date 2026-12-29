# Vực Thẳm Vô Tận — MVP2 Design Backlog

**Abyssal Singularity | Bản thiết kế V3 — roadmap và art chuẩn bị | 2026-12-29**

Tài liệu ghi lại các ý tưởng hậu MVP1 để chuẩn bị review AS-012+. Không phải lệnh triển khai, không thay đổi GDD, ROADMAP, công thức, save schema hoặc scope AS-006–AS-011. MVP1 phải hoàn tất và được playtest trước. Các mốc/công thức đã có lấy từ GDD; mọi thông số mới bên dưới là đề xuất: AS-012 chốt công thức và giá trị cấu hình ban đầu, kiểm an toàn/khả thi hẹp; tuning nhịp chơi theo dữ liệu thực tại AS-021/024. Không triển khai thông số chưa được duyệt.

## 1. Cây mở khóa dự kiến

```text
MVP1: Thức Tỉnh → Thăng Hoa → Tái Sinh
│  └─ 10 Ấn, Hồn Thạch, Cộng Hưởng, Tinh Thông, Save/Offline
│
MVP2 (sau MVP1)
├─ SIÊU VIỆT — 10 lần Tái Sinh
│  ├─ Thiên Phú: chọn lối build, không reset khi mở khóa
│  └─ Tinh Thông: kích hoạt thưởng riêng từng Ấn (sau review AS-012)
├─ DỊ ĐIỂM — mở màn sau 10 Tái Sinh (Siêu Việt); reset khi đủ 1e300 Tinh Hoa
│  ├─ Vật Chất Tối
│  ├─ Tinh Hạch IV → III → II → I → Năng Lượng
│  └─ Phân Thân — mở sau 3 lần Dị Điểm; mua bằng Năng Lượng
└─ THIÊN THỰC — 10 lần Dị Điểm
   ├─ Thám Hiểm Vực Thẳm
   │  ├─ Quái thường (50/100) → Quái tinh anh (10) → Tiểu Thủ Lĩnh (5) → Thủ Lĩnh (1)
   │  ├─ Thất bại → Lùi về cảnh đã vượt → Tự động farm Vàng
   │  ├─ Người chơi chủ động chọn thử lại cảnh / thách đấu Thủ Lĩnh
   │  ├─ Nhận Vàng và mở khu vực mới
   │  └─ Mở khóa Di Vật của vùng
   ├─ Cửa Hàng Di Vật
   │  └─ Vàng → Mua → Nâng cấp → Max level → Hiến Tế
   │     └─ Reset cấp Di Vật → +% Sức Mạnh vĩnh viễn
   └─ Thử Thách / Chiều Không Gian (thiết kế riêng sau)
```

Khai Nguyên (Genesis), tái tạo vũ trụ, quy luật vũ trụ và dung hợp thế giới nằm ngoài scope đề xuất MVP2.

### Tinh Thông MVP2 (planning đã duyệt)

Tinh Thông tiếp tục tích lũy ngầm từ MVP1 (không hiển thị trong chi tiết Ấn); khi Siêu Việt mở, hiện mốc, tiến trình và áp dụng bonus Sức Mạnh sinh mỗi chu kỳ riêng từng Ấn theo mốc cao nhất, tự động, không cộng dồn và không hồi tố Sức Mạnh đã sinh. Mốc thử nghiệm 100 / 10.000 / 1.000.000 tương ứng +1% / +3% / +5% tổng mức hiện hành; phải duyệt tỷ lệ khởi điểm và kiểm các invariant/tính khả thi tại AS-012 trước khi triển khai AS-013; đánh giá nhịp và tỷ lệ khi tuning AS-021/024. Chi tiết contract, UI, reset/online-offline và QA trong [MVP2_MASTERY_PLAN.md](MVP2_MASTERY_PLAN.md).

### Tinh Hạch và Phân Thân (AS-015/016 — hướng đã duyệt)
- Đổi tên hiển thị Lõi Vực Thẳm thành **Tinh Hạch (Stellar Core)** I–IV; giữ stable IDs, tên file artwork và chuỗi IV→III→II→I→Năng Lượng. Vật Chất Tối mua Tinh Hạch theo cấu hình được duyệt. Năng Lượng tạo Khuếch Đại toàn cục theo số dư hiện có, tiêu hao sẽ giảm hệ số; Tinh Hạch tiếp tục sinh Năng Lượng.
- Sau **3 lần Dị Điểm**, mở tab Phân Thân (Echo) trong màn Dị Điểm. Triệu hồi bằng Năng Lượng một lần cho từng kỹ năng, sở hữu vĩnh viễn, bật/tắt độc lập. Không dùng trình tạo quy tắc, preset phức tạp hay script tùy ý:
  - **Phân Thân Tụ Ấn**: mua Ấn hợp lệ theo chế độ mua chung đang chọn x1/x10/x100/MAX; chọn Ấn và thứ tự xử lý cần chốt AS-012.
  - **Phân Thân Thăng Hoa**: khi Ấn đạt cấp tối đa và domain cho phép.
  - **Phân Thân Tái Sinh**: ô nhập thưởng Hồn Thạch tối thiểu, chỉ cho phép khi đã triệu hồi; quote thật phải đạt ngưỡng và đủ mọi điều kiện Tái Sinh. Auto reset mặc định tắt; không tự Dị Điểm trong MVP2.
- Trước khi mua, popup cảnh báo tiêu hao Năng Lượng: bảng 3 cột (nhãn / Hiện tại / Mới), số dư Năng Lượng và hệ số Khuếch Đại trước/sau theo quote thực, kỹ năng sở hữu mới; hộp Không hiện lại cảnh báo này mặc định bỏ chọn, lưu preference sau giao dịch xác nhận hợp lệ; có công tắc Bật/Tắt cảnh báo trong Cài đặt. Hủy không trừ tiền. Tắt cảnh báo không bỏ qua kiểm tra mua, tài nguyên, ownership hay reset. Thông tin Khuếch Đại từ Năng Lượng giải thích số dư, sản lượng và hệ số thực, không giả định công thức khi chưa duyệt.
- Khi đủ 3 Dị Điểm, body Phân Thân chỉ giữ 3 thẻ kỹ năng: bỏ tiêu đề/count lặp, dòng đã mở sau 3 lần, dòng Triệu hồi bằng Năng Lượng và các ghi chú lặp ở cuối. Trước mốc vẫn hiện khóa và điều kiện; chưa sở hữu hiện icon Năng Lượng + giá, đã sở hữu nút Bật/Tắt; ô Hồn Thạch chỉ chỉnh được khi đã sở hữu.
- AS-012 chốt giá khởi điểm, công thức Khuếch Đại theo Energy khả dụng, reset matrix (bao gồm quyền sở hữu/ví/thiết lập), thứ tự hành động nội bộ deterministic, cooldown và offline. Tối đa một reset/tick, không reset liên tục, không thưởng/trừ trùng, không tự chạy reset offline nếu chưa duyệt. Kiểm hẹp invariant ở task liên quan; tuning nhịp chơi AS-021/024. Giá, hệ số mockup chỉ minh họa.
- Mọi preview thay đổi dùng bảng 3 cột chung theo UI_DESIGN.md, kể cả Di Vật/Hiến Tế về sau: nhãn không có tiêu đề, Hiện tại, Mới; tăng xanh đậm + ↑, giảm đỏ đậm + ↓, không đổi trung tính.

## 2. Thám Hiểm Vực Thẳm (Abyss Expedition)

**Hướng đã thống nhất:** đi cảnh và đánh Thủ Lĩnh theo hình thức viễn chinh tự động, không biến game incremental thành action RPG.

- Khi mở Thiên Thực, người chơi chọn khu vực đang mở và bắt đầu viễn chinh.
- Mỗi khu gồm bốn bậc cảnh nối tiếp. Target Huyết Ngục: 50 lượt thắng quái thường → 10 tinh anh → 5 tiểu thủ lĩnh → 1 thủ lĩnh vùng. Hàn Vực/Vực Hư Không có thể dùng 100 lượt thắng thường; số lượt theo dữ liệu và review balance, không hardcode. Khi hoàn thành số lượt hợp lệ mới mở cảnh kế tiếp; khi đến cửa Thủ Lĩnh (kể cả Tiểu Thủ Lĩnh), người chơi có thể tiếp tục farm cảnh trước hoặc chủ động chọn thách đấu. Chiến đấu vẫn diễn ra tự động khi đã bắt đầu.
- Người chơi chọn đội hình Ấn đã mở và build Cộng Hưởng/Thiên Phú phù hợp; sát thương lấy từ chu kỳ Ấn theo nguyên tố (phù hợp GDD §7). Công thức damage, HP, kháng nguyên tố, giới hạn đội hình và thời hạn giao tranh cần review riêng.
- Hạ quái hoặc Thủ Lĩnh nhận Vàng; Thủ Lĩnh có phần thưởng lớn hơn. Hạ Thủ Lĩnh lần đầu mở khu vực kế tiếp và Di Vật riêng của vùng.
- GDD hiện quy định thưởng Relic lần đầu. Đề xuất giữ phần thưởng Di Vật đặc trưng lần đầu, đồng thời mở các Di Vật khác trong cửa hàng để mua bằng Vàng; cần review việc phân phối trước triển khai.
- Có thể farm lại vùng đã mở để kiếm Vàng; không cấp lại thưởng first-clear. Khi thất bại ở bất kỳ cảnh nào (bao gồm Thủ Lĩnh), không mở cảnh mới, không mất mốc đã vượt hay tài nguyên MVP1. Hệ thống tự lùi về cảnh liền trước đã vượt và có thể farm; tại đó tự động chiến đấu lặp lại để kiếm Vàng. Không chuyển tự động sang cảnh vừa thất bại.
- Người chơi có thể tiếp tục farm bao lâu tùy ý, nâng Ấn, chỉnh đội hình hoặc mua/nâng/hiến tế Di Vật. Chỉ khi người chơi chủ động bấm **Thử lại cảnh** hoặc **Thách đấu Thủ Lĩnh** mới dừng vòng farm và chuyển sang lượt thử mới. Thắng thì mở tiến trình kế tiếp; thua thì lại lùi cảnh farm. Nếu không có cảnh trước có thể farm (cảnh đầu tiên), dừng lượt thử thất bại, cho phép tăng sức mạnh và bấm thử lại, không sinh Vàng ảo. Nếu cảnh trước là Thủ Lĩnh/không phù hợp farm, chọn cảnh farm hợp lệ gần nhất đã vượt.

### Vòng lặp khi gặp cửa ải

```text
Cảnh N đã vượt → Cảnh N+1 (hoặc Thủ Lĩnh)
        │                    │
        │             Thắng ─┴─→ Mở cảnh/vùng kế tiếp
        │                    │
        └──── Thua ←─────────┘
              ↓
        Lùi về cảnh N
              ↓
        Farm tự động lặp lại → Vàng → Nâng Di Vật / tăng Sức Mạnh
              │
              ├─ Tiếp tục farm: không tự vượt cảnh N+1
              └─ Chủ động thử lại: quay sang Cảnh N+1 / Thủ Lĩnh
```

Ví dụ: Huyết Ngục đã thắng 50/50 quái thường (cảnh 1), 10/10 tinh anh (cảnh 2), 5/5 tiểu thủ lĩnh (cảnh 3); chỉ khi chủ động thách đấu mới làm cảnh 4 Thủ Lĩnh. Nếu thua, tự lùi về cảnh farm hợp lệ gần nhất đã vượt (ví dụ cảnh 2 nếu tiểu thủ lĩnh không farm được). Không mất bộ đếm thắng hợp lệ đã ghi, không tự retry. Nếu thua bậc tinh anh/từng cảnh chưa vượt, tương tự lùi về cảnh farm trước. Tách counter tiến trình (giới hạn theo yêu cầu) khỏi số kill farm và Gold; persist atomic để không cộng trùng. Mỗi lượt farm chỉ thưởng Vàng cho quái đã hạ hợp lệ; không lặp lại thưởng mở vùng/Di Vật lần đầu.
- Vertical slice đầu tiên: Huyết Ngục, bốn bậc cảnh, Huyết Vương và 5 Di Vật thường; ưu tiên trải nghiệm đầy đủ trước khi mở rộng hai vùng sau. Hàn Vực mở sau first-clear Huyết Vương; Vực Hư Không mở sau first-clear Băng Đế.

## 3. Tài nguyên

| Tài nguyên | Nguồn chính | Công dụng |
|---|---|---|
| Tinh Hoa (Essence) | Chu kỳ Ấn | Nâng cấp/mở Ấn |
| Hồn Thạch (Soul Stones) | Tái Sinh | Nâng cấp vĩnh viễn trong Tiệm Linh Hồn |
| Vật Chất Tối (Dark Matter) | Dị Điểm | Tinh Hạch và hệ thống tương ứng |
| **Vàng (Gold)** | **Hạ quái và Thủ Lĩnh trong Thám Hiểm** | **Mua và nâng cấp Di Vật** |

Vàng là economy riêng, không tự sinh từ Ấn và không thay thế Tinh Hoa. Không trao đổi giữa các loại tiền ở MVP2. Chi phí và thưởng phải dương, số dư không âm. Vàng dùng BigNumber (cần quyết định làm tròn số lượng nguyên trong review).

## 4. Di Vật (Relics)

### Vòng lặp đã thống nhất

1. Kiếm Vàng qua Thám Hiểm.
2. Mua Di Vật đã mở khóa trong Cửa Hàng Di Vật.
3. Nâng cấp Di Vật bằng Vàng; mỗi cấp tăng hiệu ứng của Di Vật.
4. Khi đạt cấp tối đa, cho phép **Hiến Tế Di Vật**.
5. Hiến Tế đưa cấp Di Vật về 1, không mất quyền sở hữu, nhận thêm **% Sức Mạnh vĩnh viễn**.
6. Tiếp tục nâng cấp và hiến tế, dùng sức mạnh mới để vượt vùng khó hơn.

### 15 Di Vật thường, chia 3 nhóm theo mốc vùng (định hướng nội dung)

**Điều kiện mở nhóm:** đủ điều kiện vào Huyết Ngục (Thiên Thực) mở 5 món đầu; first-clear Huyết Vương mở Hàn Vực và 5 món tiếp theo; first-clear Băng Đế mở Vực Hư Không và 5 món cuối. Đã mở nhóm không có nghĩa đã sở hữu: mỗi món vẫn phải mua bằng Vàng. Di Vật Thủ Lĩnh đặc trưng Huyết Tâm, Băng Phách, Hư Vô Chi Nhãn là thưởng first-clear riêng, không tính vào 15 món thường. Tên/hiệu ứng sau là đề xuất cho review AS-012; không cam kết giá/%.

| Mốc | Di Vật thường | Hiệu ứng đề xuất |
|---|---|---|
| Huyết Ngục | Huyết Phù | Sát thương Thám Hiểm |
| Huyết Ngục | Linh Vũ | Tốc độ Ấn |
| Huyết Ngục | Kim Ấn | Thưởng Vàng hợp lệ |
| Huyết Ngục | Hắc Tinh | Tinh Hoa/giây |
| Huyết Ngục | Huyết Châu | Sức Mạnh mỗi chu kỳ |
| Hàn Vực | Băng Nha | Sát thương Thám Hiểm |
| Hàn Vực | Hàn Vũ | Tốc độ Ấn |
| Hàn Vực | Ngân Chương | Thưởng Vàng hợp lệ |
| Hàn Vực | Sương Ngọc | Tinh Hoa/giây |
| Hàn Vực | Băng Liên | Sức Mạnh mỗi chu kỳ |
| Vực Hư Không | Hư Không Phù | Sát thương Thám Hiểm |
| Vực Hư Không | Tinh Vũ | Tốc độ Ấn |
| Vực Hư Không | Thiên Kim Ấn | Thưởng Vàng hợp lệ |
| Vực Hư Không | Tử Tinh | Tinh Hoa/giây |
| Vực Hư Không | Hạch Hư Vô | Sức Mạnh mỗi chu kỳ |

Ưu tiên buff Tinh Hoa/giây ở đầu MVP2; tạo lớp modifier một lần, phân biệt với GainPerCycle và bonus vĩnh viễn. Tốc độ Ấn ảnh hưởng số chu kỳ, có nguy cơ tăng trưởng chồng nhau nên cần curve giá/cap hoặc diminishing returns và parity. Không tự chốt toán học.

**Giá cân bằng:** dựa vào Vàng/phút thực đo theo DPS/HP/tốc độ kill và cấp vùng. Target thử nghiệm: mua Di Vật đầu sau 5–10 phút farm hữu ích; nâng cấp nhỏ sau 1–3 phút, giá tăng về cap theo curve; mốc/tỷ lệ thưởng được chốt giá trị ban đầu ở AS-012 và đo/tune ở AS-021/024, ưu tiên không grind vô ích. Số 5%, giá mua, cap, số vàng và DPS trong mockup chỉ minh họa. Không duyệt balance MVP2 từ ảnh.

### Hiến Tế: chi tiết đề xuất

- Điều kiện: sở hữu Di Vật, cấp hiện tại = cấp tối đa; không hiến tế liên tiếp khi chưa nâng lại tới cap.
- Hiển thị trước khi xác nhận: cấp cũ/mới, hiệu ứng cấp bị giảm, % vĩnh viễn cũ/mới.
- Tăng bộ đếm hiến tế và bonus vĩnh viễn đúng một lần trong cùng giao dịch với reset cấp. Không reset game, Ấn, Vàng hay tài nguyên khác.
- Đề xuất cộng dồn theo một lớp multiplier riêng, không tự nhân lũy tiến giữa từng hiến tế. Ví dụ mỗi lần +5 điểm phần trăm: 1 lần = +5%, 10 lần = +50%, hệ số 1.5. **5% là ví dụ minh họa, chưa phải balance cuối.**
- Đề xuất giữ điểm thưởng hiến tế, quyền sở hữu, cấp Di Vật, Vàng và mốc khu vực qua Tái Sinh/Dị Điểm; chính sách reset Thiên Thực/Khai Nguyên và reset matrix cần phê duyệt trước code.
- Hiệu ứng Di Vật thường có thể tăng damage, GainPerCycle, Speed hoặc reward; phân biệt rõ effect cấp hiện tại và bonus hiến tế vĩnh viễn. Vị trí chính xác của bonus trong công thức sức mạnh chiến đấu/income phải được phê duyệt để tránh đếm đôi vào exponential growth.
- Cần cân bằng giá mua, cấp tối đa, giá tăng cấp, độ khó và phần thưởng Thủ Lĩnh, tốc độ farm Vàng, bonus/chi phí theo số lần hiến tế. Không hardcode giá trị thử nghiệm vào gameplay.

### Ví dụ nội dung (chưa duyệt)

| Khu vực | Thủ Lĩnh | Di Vật đặc trưng |
|---|---|---|
| Huyết Ngục | Huyết Vương | Huyết Tâm |
| Hàn Vực | Băng Đế | Băng Phách |
| Vực Hư Không | Hư Không Chi Chủ | Hư Vô Chi Nhãn |

Tên Băng Phách và art vùng đã được Huy duyệt. Tên Tiểu Thủ Lĩnh: Băng Kỵ Sĩ và Hư Không Kỵ Sĩ. Băng Đế dùng Cung Băng trong art; không suy ra cơ chế tầm xa hoặc damage từ hình ảnh. Giá trị và công thức gameplay vẫn cần review AS-012.

## 5. UI và thuật ngữ

Footer MVP1 cố định bốn icon Ấn, Cộng Hưởng, Tiệm Linh Hồn, Cài đặt. Cộng Hưởng và Tiệm hiện khóa nhẹ góc trên phải trước Tái Sinh đầu tiên; không đổi vị trí khi mở. Khi AS-014 triển khai, footer MVP2 cố định năm icon Ấn, Cộng Hưởng, Tiệm Linh Hồn, Dị Điểm, Cài đặt. Dị Điểm khóa đến 10 Tái Sinh (Siêu Việt); vào màn chưa có nghĩa đủ 1e300 Tinh Hoa để reset. Không tăng số icon footer.

Màn Dị Điểm là UI riêng, header chỉ có Vật Chất Tối (+thưởng dự kiến khi đủ điều kiện) và Năng Lượng (+sản lượng thực khi AS-015 triển khai), chú thích Khuếch Đại từ Năng Lượng. Ba trang con Dị Điểm/Tinh Hạch/Phân Thân dùng chung header: Dị Điểm hiển thị Tinh Hoa hiện tại/yêu cầu, số lần và preview thưởng, xác nhận reset; Tinh Hạch hiển thị 4 tầng IV→III→II→I→Năng Lượng, sở hữu, sản lượng/s và nút mua theo dữ liệu. Chọn icon khác khôi phục header Tinh Hoa/Hồn Thạch; Ấn về Quỹ đạo Ấn. Phân Thân là tab con thứ ba khi đủ 3 lần Dị Điểm và đã triển khai AS-016; Thám Hiểm, Thủ Lĩnh, Di Vật đặt trong subpage/menu tầng tương ứng, chốt tại AS-020; không thêm icon footer thứ sáu. Không lấy số/giá từ ảnh minh họa.

- Mục Thám Hiểm: chọn vùng, tiến trình cảnh, HP mục tiêu, DPS thực đo, đội hình Ấn, Vàng trên từng map (Vàng/kill, Vàng/phút và tổng Vàng lượt farm), số thắng/yêu cầu (50/100, 10, 5, 1). Stage icon 4 bậc; đã vượt thay huy hiệu Đã diệt, đang đánh/farm dùng hai kiếm; chưa mở giữ icon tier mờ + khóa. Giữ số cảnh, tooltip/accessible name và trạng thái, không chữ tier dưới node. Hiển thị rõ cảnh đang farm, cảnh bị chặn và trạng thái farm lặp lại. Nút **Thử lại cảnh** / **Thách đấu Thủ Lĩnh** để người chơi chủ động tiến lên; cho phép tiếp tục farm mà không tự retry.
- Mục Di Vật: tab Cửa hàng và Sở hữu, nhóm mua 5/10/15 theo mốc mở vùng, icon/tên/hiệu ứng/giá Vàng/trạng thái thiếu Vàng hoặc khóa, Di Vật thưởng Thủ Lĩnh riêng; chi tiết sở hữu, cấp/cap, preview hiệu ứng cấp sau/chi phí, nâng cấp, xác nhận Hiến Tế và tổng % vĩnh viễn.
- Dùng theme dark fantasy, UI portrait, số lớn scientific notation, reduced motion, tooltip chỉ rõ điểm mất/giữ.
- Bổ sung khóa EN/VI vào LOCALIZATION.md và resource dịch ở thời điểm triển khai; giữ ID/save key tiếng Anh ổn định.

| Key đề xuất | EN | VI |
|---|---|---|
| currency.gold | Gold | Vàng |
| nav.expedition | Expedition | Thám Hiểm |
| feature.abyss_expedition | Abyss Expedition | Thám Hiểm Vực Thẳm |
| enemy.elite | Elite | Quái tinh anh |
| enemy.boss | Boss | Thủ Lĩnh |
| enemy.mini_boss | Mini Boss | Tiểu Thủ Lĩnh |
| action.retry_stage | Retry Stage | Thử lại cảnh |
| action.challenge_boss | Challenge Boss | Thách đấu Thủ Lĩnh |
| status.farming_stage | Farming Stage | Đang farm cảnh |
| nav.relic_shop | Relic Shop | Cửa Hàng Di Vật |
| action.sacrifice_relic | Sacrifice Relic | Hiến Tế Di Vật |
| stat.permanent_power_bonus | Permanent Power Bonus | Thưởng Sức Mạnh vĩnh viễn |

## 6. Backlog triển khai đề xuất (AS-012–024)

| Thứ tự | Hạng mục | Điều kiện hoàn thành |
|---|---|---|
| 0 | Review sau MVP1 | Playtest MVP1; chốt GDD, công thức, reset matrix, schema và tiêu chí QA |
| 1 | Siêu Việt | Gate, Thiên Phú, giới hạn điểm, respec |
| 2 | Dị Điểm + Tinh Hạch | Reward/reset đúng, sản xuất theo tick, economy ổn định |
| 3 | Phân Thân (Echo) | Sau 3 Dị Điểm, mua 3 kỹ năng bằng Năng Lượng, bật/tắt riêng, ngưỡng thưởng Tái Sinh, thứ tự/cooldown nội bộ an toàn |
| 4 | Thiên Thực + Thám Hiểm | Gate, battle state, cảnh, Thủ Lĩnh first-clear, lùi cảnh + farm lặp, chủ động retry, một vùng playable |
| 5 | Gold economy | Chỉ phát thưởng cho kill hợp lệ; mua/nâng cấp không âm số dư |
| 6 | Di Vật + Hiến Tế | Sở hữu, cap, giao dịch atomic, bonus vĩnh viễn, preview, save/load |
| 7 | UI/QA/Balance | Android portrait, game loop chiến đấu ↔ tăng trưởng Ấn; thêm vùng sau playtest |
| Sau vertical slice | Thử Thách / Chiều Không Gian | Thiết kế và duyệt riêng, không chặn vertical slice |

Thứ tự và model chính thức được lập trong ROADMAP.md (AS-012–024, chưa triển khai) và MODEL_ROUTING.md. AS-012 duyệt contract và giá trị cấu hình ban đầu trước code, chỉ kiểm ranh giới an toàn/khả thi tối thiểu (không sweep nhiều build, tuning lặp hoặc benchmark dài). AS-021 cân bằng/QA vertical slice Huyết Ngục trước AS-022 Hàn Vực, AS-023 Vực Hư Không; AS-024 cân bằng nhịp chơi toàn bộ MVP2 và full QA. Không tự đánh dấu hoàn thành hoặc bump phiên bản. Thử Thách/Chiều Không Gian tách scope sau MVP2. Art/UI tham khảo nằm ở [art/mvp2](art/mvp2/README.md), được loại khỏi Godot import/export MVP1 cho đến khi từng feature được duyệt tích hợp.

## 7. Kiến trúc, dữ liệu và kiểm thử cần chuẩn bị

- Feature-owned modules đề xuất: expedition/combat, gold economy, relics/sacrifice. GameManager chỉ điều phối; UI không sửa state trực tiếp; luồng sự kiện sau commit; tránh phụ thuộc vòng. Duyệt các thay đổi contract trước khi code.
- JSON cấu hình gameplay cho region/stage/enemy/reward/relic, stable ID, tham chiếu được validate và cache typed ở startup; TRES cho icon/visual/audio. Không lưu dữ liệu gameplay vào TRES.
- Save state cần có gold, khu vực/cảnh đã mở, ledger first-clear, sở hữu/cấp/số lần hiến tế Di Vật, trạng thái viễn chinh nếu resume được duyệt (cảnh farm hiện tại, cảnh bị chặn, trạng thái chờ người chơi retry, counter thắng theo bậc và ledger kill/first-clear; không tự retry do load). Migration có default an toàn cho save MVP1; dùng BigNumber string m/e; version, backup và recovery theo AS-006.
- Online theo fixed tick; không nhân thưởng từ event trùng, reload hoặc claim nhiều lần. Cần quyết định rõ trước khi thêm offline combat: có chạy viễn chinh khi offline không, cap, resume, thất bại và reward parity. MVP1 offline contract giữ nguyên.
- Tests: gate, chuyển cảnh, first-clear chỉ một lần, thua cảnh/thủ lĩnh lùi đúng cảnh farm hợp lệ; farm lặp không tự retry, chỉ tiến khi người chơi chủ động thử lại; cảnh đầu thất bại không sinh Vàng ảo; reward không trùng, chi phí đúng ranh giới, MaxLevel, hiến tế sai điều kiện, reset cấp + thưởng atomic, không đếm đôi bonus, persist qua save/load và reset, số lớn, deterministic tick, offline (nếu được duyệt), Android UI.
- Tuân thủ AGENTS.md, GDD.md, ROADMAP.md, DATA_DESIGN.md, MODULAR_ARCHITECTURE.md, CODE_QUALITY.md, MODEL_ROUTING.md và GIT_WORKFLOW.md. Feature dùng Sol mức phù hợp, critical economy/reset/migration review theo routing. Không tự mở Codex task chỉ vì đọc tài liệu này; làm theo task được giao. Mỗi PR cần CI pass và Huy duyệt đúng head SHA trước merge.

## 8. Các quyết định cần chốt trước khi code

- Damage/HP/nguyên tố và chiến đấu lấy snapshot hay cập nhật live; phạm vi đội hình, tiêu chí thất bại (HP/thời hạn); cơ chế lùi cảnh, farm lặp và retry thủ công đã thống nhất.
- Cách phát thưởng Thủ Lĩnh first-clear, nguồn và mức Vàng, danh sách Di Vật, giá, cap, curve nâng cấp/hiến tế.
- Bonus hiến tế áp vào chỉ số nào, stacking/cap/diminishing returns; reset matrix của các tầng sau, dữ liệu và offline.
- Thông số số trận thắng từng vùng, giá/curve Gold/Di Vật, hiệu ứng/stacking; 3 vùng và 5+5+5 Di Vật thường theo milestone, art và UX đã có hướng; cần duyệt công thức, cấu hình ban đầu và kết quả kiểm an toàn/khả thi hẹp tại AS-012 trước production; chỉ tuning bằng dữ liệu chơi/mô phỏng ở AS-021/024.
- Sau review, cập nhật GDD/ROADMAP/LOCALIZATION và các contract liên quan bằng PR riêng, rồi mới triển khai.
