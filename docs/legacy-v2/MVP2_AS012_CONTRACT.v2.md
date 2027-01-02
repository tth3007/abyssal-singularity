> **LEGACY V2 — PENDING FOR V3.** Historical V2 reference only; not an active V3 requirement. V2 completion statuses below are historical and unchanged. No gameplay, UI scene or workflow is carried into V3 unless separately approved.

# AS-012 — Contract MVP2 V4

> **Core V2 (target, chưa áp dụng runtime vc13):** Xem [CORE_V2_CONTRACT.md](CORE_V2_CONTRACT.md). Khi AS-CORE2-A/B triển khai, contract mới có ưu tiên đối với các công thức, mốc economy, offline và save đã thay đổi; nội dung cũ dưới đây là baseline Core V1/vc13. Core V2 dùng save mới tách biệt real/QA, không migrate hoặc ghi vào save V1. Các phần không bị thay thế (quyền, reset, giao dịch, ID, loot/gear) tiếp tục áp dụng. Threshold Tái Sinh/Đột Phá, modifier pipeline Power, reward, offline và save theo Core V2; không dùng ngưỡng 1e300 hay gain/cycle làm công thức mới.


**Trạng thái:** Huy duyệt toàn bộ baseline công thức AS-012 ngày 2026-12-30. Đây là tài liệu contract Markdown; thông số là giá trị khởi điểm đã duyệt, chưa cân bằng cuối. Chỉ triển khai AS-012A sau PR AS-012 được duyệt và merge. AS-021 đo Huyết Vực, AS-024 cân bằng và QA tích hợp.

[Cây thiết kế V4](MVP2_DESIGN.md) · [Thức Tỉnh và bảng điều kiện Tái Sinh](MVP2_THUC_TINH_DESIGN.md#6-approved-mvp2-rebirth-gates-and-reward-draft) · [Proposal tài nguyên](MVP2_RESOURCE_PROPOSAL.md) · [Tinh Thông](MVP2_MASTERY_PLAN.md) · [Roadmap](ROADMAP.md)

## 1. Phân định quyết định

**Đã duyệt:** Giữ vòng lặp MVP1 V16. Tái Sinh MVP2 có mười bộ điều kiện đã chốt, Siêu Việt tại TS10, ngưỡng Đột Phá 1e300, các cổng Thức Tỉnh, cặp mặc định/quyền mua, ba mẫu Linh Trận, rank Tinh Luyện. Giữ tám ví, 3 vùng × 5 cảnh, 6 slot/9 phẩm/1 chỉ số chính + 1 phụ cố định, Xuyên Kháng, 28 Cổ Vật, Cổ Phù chỉ từ Tinh Anh/Hộ Vệ/Thủ Lĩnh, mảnh trùng theo ID, bảo hiểm món mới, mốc mở Phân Thân 3/5/7, Thử Thách Siêu Việt ở MVP3. Phí 1 Cổ Phù, 10 mảnh trùng và bảo hiểm 10 là giá trị khởi điểm được ghi cùng thiết kế. Giữ baseline UI V16 và ảnh tham chiếu đã duyệt theo từng phần.

| Phần proposal | Phán định | Lý do hoặc điều chỉnh |
|---|---|---|
| DPS, cap ×3.5, HP, Vàng, tỷ lệ Huyết Vực | Giữ | Cap hữu hạn, tổng HP/Vàng đúng; bổ sung timeout và bảng hai vùng để tách HP, tiền và xác suất. |
| Trang Bị và kháng | Giữ/sửa | Công thức cho ×2.523 và ×6.623 theo mục tiêu. Chốt kháng từng cảnh, thứ tự và scope theo quái. Hệ số kháng được tính riêng khi so gear. |
| Rương, Linh Năng, giá/XP | Giữ/bổ sung | Dùng lại dãy giá, decay, cap theo vùng; xác định nguồn trần vùng và thứ tự roll. |
| Cổ Vật, Hiến Tế và mảnh | Giữ/bổ sung | Giữ chi phí, cap, hệ số; cấp ID/weight/effect ứng viên và quy tắc mở rộng pool. |
| Tịnh Hóa, Phân Thân và Hợp Nhất | Giữ/bổ sung | Dùng lại giá, rate và ưu tiên; quy định snapshot, phần dư, chống bỏ đói Tái Sinh. |
| Tái Sinh/Đột Phá và Thức Tỉnh | Giữ/sửa | Giữ cổng đã duyệt; quote giới hạn theo ngưỡng; quyết định ngoại lệ lần 10, migration, điều kiện post10 theo bảng này. |
| Nhịp Tái Sinh | Giữ | Một lộ trình tham chiếu có nâng cấp/Thăng Hoa đạt cả 10 mốc (xem §9); giữ ngưỡng đã duyệt, đo/tuning thực tại AS-021/024. |
| HP/phòng thủ đội người chơi | Hoãn | Đội hiện có DPS, quái có HP và kháng. Nếu muốn thêm sinh tồn cho đội, cần duyệt riêng. |

## 2. Tiền và số học

| Ví | Nguồn | Chi |
|---|---|---|
| Tinh Hoa | Chu kỳ Ấn | Mở/nâng Ấn. Hợp Nhất chỉ đọc số dư; DPS chỉ đọc Tinh Hoa/giây. |
| Hồn Thạch | Tái Sinh | Hồn Điện, quyền cặp, Linh Trận trả phí, Tinh Luyện. |
| Dị Chất | Đột Phá; Hợp Nhất sinh thụ động | Mua tầng Tịnh Hóa. |
| Nguyên Năng | Tinh Thể | Mua Phân Thân; số dư hiện hành dùng tính Khuếch Đại. |
| Vàng | Kill hợp lệ | Nâng Rương, mua/nâng Cổ Vật thường, nâng Cổ Vật siêu cấp. |
| Mật Ấn | Quà 10 một lần, drop | Mở rương. |
| Linh Năng | Phân rã đồ | Trừ ngưỡng khi nâng rương cùng Vàng, giữ dư. |
| Cổ Phù | Drop hợp lệ từ Tinh Anh/Hộ Vệ/Thủ Lĩnh | Triệu hồi hiếm. |

Mảnh là số dư nguyên riêng theo artifact ID. Không đổi chéo ví, mua tiền thật hoặc tự chi khi xem quote. Tinh Hoa, Power, số chu kỳ, Nguyên Năng, lượng tầng Tịnh Hóa và các đại lượng lớn dùng BigNumber; lưu m/e dạng chuỗi theo [kiến trúc](ARCHITECTURE.md#2-bignumber). Ví nguyên mới và mảnh dùng đơn vị nguyên có kiểm tra giới hạn chính xác, lưu chuỗi thập phân, chặn phép cộng/nhân vượt miền trước commit. Dị Chất thụ động tích phần dư [0,1) qua tick và save, chuyển phần nguyên vào ví. Nếu phần thưởng giao dịch vượt miền chính xác, báo Numeric Limit trước khi commit và để người chơi chi số dư đang có. Passive tại giới hạn dừng credit ở mức biểu diễn được và giữ remainder hợp lệ. Tinh Hoa theo giá BigNumber hiện có. Giá nguyên làm tròn lên một lần ở cuối; thưởng nguyên làm tròn xuống một lần ở cuối, so sánh khả năng chi bằng giá đã làm tròn. Mục đích hiển thị chỉ format, mọi lệnh dùng giá trị canonical.

Guard ở validator và khi giao dịch: số hữu hạn, nonnegative, chia mẫu dương, kiểm tra output của BigNumber và giới hạn chính xác của counter/int trước mutation. So ngưỡng bằng `compare` với giá BigNumber. `log10()` đã có, trả `-INF` tại zero; gọi log số dương rồi kiểm finite. Dùng sqrt vô hướng của `log10(E)-299` đã kiểm finite và ≥1; công thức hiện tại không cần sqrt BigNumber. Ngưỡng bậc reward dùng compare với bội 1e25/1e50 để tránh sai cạnh do float. AS-012A kiểm zero, sát ngưỡng, 1e308+; AS-014 kiểm ngưỡng 1e300 và sqrt hữu hạn. Giới hạn biểu diễn hiện có vẫn áp dụng. Chi lớn mà phép trừ trả cùng số dư biểu diễn phải báo Numeric Limit. Không thêm helper ở AS-012.

## 3. Tái Sinh, Thức Tỉnh, Thiên Phú và Tinh Thông

TS là số Tái Sinh **vòng hiện tại**. Dùng đúng mười dòng tại [thiết kế Thức Tỉnh](MVP2_THUC_TINH_DESIGN.md#6-approved-mvp2-rebirth-gates-and-reward-draft). Chỉ số dòng là `min(TS+1,10)`, nên TS11 trở đi tiếp tục dùng điều kiện TS10. Mọi Ấn mở trong vòng; Thăng Hoa tính theo lần Tái Sinh gần nhất. Kiểm các điều kiện trên trạng thái trước reset. Tái Sinh cơ bản bằng 1/2/3 tại ngưỡng T, T×1e25, T×1e50; dưới T lệnh đóng. Nhân modifier Hồn Thạch rồi floor, trần 3 chỉ cho phần cơ bản. TS và lifetime tăng đúng một lần; Siêu Việt tự mở tại TS10, không reset riêng. Core mở cùng một modal Tái Sinh với điều kiện, các mốc mở khóa và tóm tắt reset. Hiển thị thưởng thực tế và bật nút xác nhận theo quote hiện hành.

- Hai quyền mặc định `blood_flame`, `light_nature`; `frost_storm` TS2/2, `shadow_soul` TS4/5, `time_void` TS7/10. Các effect và ID giữ [bảng gốc](MVP2_THUC_TINH_DESIGN.md#2-cộng-hưởng-pairs-and-activation). Kiểm TS1, quyền và hai Ấn mở trong vòng trước khi effect có hiệu lực; tối đa hai active, duy nhất. Ý định chọn giữ qua Tái Sinh, effect ngủ khi thiếu Ấn. Quyền legacy từ `resonance_links` được cấp khi migration, miễn phí, giữ ưu tiên active hợp lệ; không cấp cả năm cho mọi save. Đề nghị lưu riêng nguồn legacy và giữ quyền đó qua Đột Phá 1–9, áp cổng tab TS1 và cổng TS của cặp khi kích hoạt lại sau Đột Phá. Quyền mua trong vòng bị thu hồi.
- Linh Trận dùng form ID ổn định, mảng 10 slot hàng-trước-cột-sau, mỗi Rune ID đúng một lần; validator kiểm đúng mẫu và quan hệ đối cột ghi trong [thiết kế](MVP2_THUC_TINH_DESIGN.md#3-linh-trận). Tụ Linh miễn phí TS3; Luân Chuyển TS5/3; Ngưng Hồn TS8/6. Một form đã sở hữu, tất cả Ấn mở, khớp đúng mười vị trí cho effect. Lưu bố trí/preference hợp lệ; Đột Phá thu hồi form mua, chọn lại Tụ Linh sau khi mở, giữ bản bố trí hợp lệ để tái chọn thủ công. Không auto mua, tuyệt đối không có hiệu ứng trước cổng.
- Tinh Luyện TS6, rank riêng từng Ấn 0–5; yêu cầu Thăng Hoa ≥ rank sắp mua, giá 1/2/4/8/16. Tái Sinh giữ rank, effect cộng dồn +5%/rank khi Ấn đã Thăng Hoa trong vòng này. Đột Phá 1–9 xóa rank. Giới hạn và chi Hồn Thạch được kiểm lại lúc xác nhận.
- Thiên Phú dùng [16 node thuộc bốn nhánh](MVP2_DESIGN.md#2-siêu-việt-và-thiên-phú). Mỗi node tốn 1 điểm. Mở trực tiếp node đầu mỗi nhánh và yêu cầu node liền trước cho ba node còn lại. Ngân sách dẫn xuất `min(9,3+floor((TS-10)/5))` khi TS≥10, bằng 0 trước đó. Tính số dư bằng ngân sách trừ số node nhánh hợp lệ. Chuẩn hóa save v3 bằng cách bỏ duy nhất phân bổ Khởi Nguyên cũ trước khi kiểm các node nhánh. Phân bổ sai khác, trùng, quá ngân sách hoặc trước TS10 vẫn bị từ chối. Respec miễn phí khi ngoài reset/fight, hoàn phân bổ một lần; automation không respec. Sau Đột Phá 1–9 allocation rỗng.
- Tinh Thông từng Ấn cộng số chu kỳ hợp lệ từ đầu; giữ qua Thăng Hoa/Tái Sinh, xóa counter vòng tại Đột Phá 1–9. Bonus cao nhất 0/1/3/5% tại 0/100/1e4/1e6, thuộc lớp gain riêng; chỉ hoạt động sau Siêu Việt. Snapshot đầu tick quyết định bonus cho toàn batch tick đó; tick kế tiếp thấy mốc mới. Không chia theo vòng quay hay hồi tố. Tích lũy MVP1 đi vào counter vòng ban đầu; lifetime lưu riêng.

## 4. Reset, Tịnh Hóa và Phân Thân

| State | Thăng Hoa | Tái Sinh | Siêu Việt | Đột Phá 1–9 | Hợp Nhất 10 |
|---|---|---|---|---|---|
| Tinh Hoa, Rune level/Power/phase, Thăng Hoa | Giữ Tinh Hoa; reset Ấn đích, +1 Thăng Hoa, giữ unlock | Khởi tạo lại Tinh Hoa/Ấn, Thăng Hoa về 0 | Giữ | Khởi tạo lại như Tái Sinh | Giữ |
| Tinh Thông vòng | Giữ | Giữ | Kích hoạt bonus | Về 0 | Giữ |
| Hồn Thạch/Hồn Điện | Giữ | Cộng thưởng, giữ nâng cấp | Giữ | Về 0 | Giữ |
| Thức Tỉnh | Giữ | Giữ các quyền/rank/bố trí, xét lại gates | Giữ | Theo §3, các tab về khóa | Giữ |
| TS vòng/Thiên Phú | Giữ | +1, giữ build, tính lại trần điểm | Mở | TS0, khóa Siêu Việt, xóa build | Giữ |
| Lifetime/settings/Dị Điểm count và Đồ | Giữ | +1 lifetime TS | Giữ | +1 Đột Phá và mốc lần đầu, giữ history/settings | +1 cuối, mở Hợp Nhất và Thiên Thực |
| Dị Chất/Tịnh Hóa/Nguyên Năng/Phân Thân | Giữ | Giữ | Giữ | Giữ và cộng thưởng Dị Chất, automation chờ gates | Giữ và cộng thưởng lần cuối, bật sinh Dị Chất |
| Thiên Thực/gear/cổ vật/ledger/ví tương ứng | Giữ, tính lại DPS | Giữ, ngắt lượt nếu trạng thái thấp đổi | Giữ | Giữ | Mở và quà 10 Mật Ấn đúng một lần |

Chỉ lệnh tay khi TS≥10, E≥1e300, count<10. Thưởng `max(1,floor(sqrt(log10(E)-299)))`. Lần đầu đạt Siêu Việt mở quyền truy cập màn Dị Điểm vĩnh viễn. Giữ quyền truy cập sau Đột Phá. Đồ dẫn xuất theo count; đề xuất mốc 1 +25% Tinh Hoa/s, mốc 2 ×0.90 chi phí level Ấn, mốc 4 +25% Hồn Thạch; mốc 3/5/7 mở Phân Thân. Mốc 10 chặn mọi Đột Phá tiếp theo, giữ build, apply quà và unlock trong cùng giao dịch. Rebirth/Ascension vẫn available theo điều kiện. Passive trước ngưỡng hoặc trước Hợp Nhất bằng 0; sau đó `0.1×sqrt(log10(E)-299)` Dị Chất/giây, E là đầu tick, không trừ/cap E.

Tịnh Hóa mua IV/III/II/I với giá `ceil(c×1.6^n)`, c lần lượt 1/3/8/20, n là **số lần mua** của tier đó. Tách n khỏi lượng sở hữu sinh thụ động. Mỗi đơn vị đầu tick sinh 0.05 tầng dưới/giây, I sinh Nguyên Năng; không chuyển tiếp phần vừa sinh trong cùng tick. Giữ phần lẻ BigNumber. Khuếch Đại `1+0.5×log10(1+Nguyên Năng)` từ snapshot; spend có thể giảm từ tick kế tiếp.

Phân Thân vĩnh viễn và toggle riêng. Giá Nguyên Năng Luyện Ấn 30, Thăng Hoa 100, Tái Sinh 1.000 tại mốc 3; Hồn Điện 10 tại 5; Thiên Phú 10.000 tại 7. Tái Sinh và Thăng Hoa mặc định tắt, auto Tái Sinh cần ngưỡng Hồn Thạch dương do người dùng xác nhận và toàn bộ gates TS. Mỗi kỹ năng tối đa 1 hành động/giây online, cooldown chỉ tính khi commit thành công. Cuối tick xét Hồn Điện → Thiên Phú → Luyện Ấn → Thăng Hoa → Tái Sinh; đọc trạng thái mới sau mỗi giao dịch. Hồn Điện/Thiên Phú chọn mục hợp lệ đầu tiên theo ưu tiên đã lưu, Thiên Phú chờ TS10; Luyện Ấn chọn theo thứ tự Ấn canonical và chế độ x1/x10/x100/MAX. Tối đa một reset/tick. Nếu Thăng Hoa chặn một Tái Sinh đã đủ điều kiện, lần xét online kế tiếp ưu tiên Tái Sinh nếu quote còn hợp lệ; nếu mất điều kiện thì xóa lượt chờ. Kiểm lại gate, quote và revision trước commit. Không auto Đột Phá; offline không chạy Phân Thân. Cảnh báo chi Nguyên Năng ba cột và checkbox bỏ cảnh báo chỉ lưu khi giao dịch thành công.

## 5. Pipeline modifier và tick

Đóng băng snapshot đầu tick gồm các effect đủ điều kiện. Cộng tỷ lệ trong nhóm cùng bucket và nhân giữa nhóm có danh tính riêng; cộng số mũ vào số mũ gốc một lần. Cộng Hưởng định nghĩa multiplier độc lập theo thiết kế. Mọi output/snapshot dùng chung kết quả dẫn xuất, không lấy bonus từ UI hay tính lại hai lần.

| Bucket | Thứ tự |
|---|---|
| Gain mỗi chu kỳ | `0.0036×level×15^ascension` → Hồn Điện gain theo công thức hiện hữu → Cộng Hưởng Huyết–Viêm → nhóm node Phá Diệt → Tinh Luyện → Tinh Thông → bucket Cổ Vật gain. |
| Speed Ấn | `(1+0.02×(level−1))/basePeriod` → Hồn Điện → Băng–Lôi → Linh Trận speed → nhóm Thời Không (capstone chỉ basePeriod≥15s) → bucket Cổ Vật speed. Gear speed chỉ ở DPS. |
| Multiplier/exponent | Multiplier gốc 4 → Hồn Điện hiện có → Nguyên Năng. Exponent gốc 1 → exponent Hồn Điện → Tuế–Hư Không → các node Sáng Thế (capstone đếm cặp đang hiệu lực, +0.005/cặp, tối đa +0.01). |
| Tinh Hoa/s | `(tích Power các Ấn mở × Multiplier)^Exponent × tổng Speed` → Tụ Linh +15% → Đồ mốc 1 → bucket Cổ Vật Tinh Hoa/s. Dùng kết quả này đúng một lần làm input EssFactor. |
| Giá level Ấn | Core theo level/Thăng Hoa → Quang–Mộc ×0.85 → Đồ mốc 2; áp dụng cùng cách cho bulk, riêng unlock theo giá unlock canonical. |
| Hồn Thạch | Base 1–3 → Nguyệt–Nhật ×4 → Ngưng Hồn +20% → nhóm Hồn Sư → Đồ mốc 4 → floor. Capstone ≥6 Ấn kiểm trước reset; hiện điều kiện ten-open luôn thỏa, giữ như thiết kế. |
| Combat/phần thưởng | Gear combat và bucket relic DPS theo §6. Kill Vàng nhân `1+Σ(gearGold+relicGold)`, floor; drop Mật Ấn nhân gear đúng một lần và clamp [0,1]. Linh Năng phân rã floor theo gear bonus snapshot trước lệnh. |

Trình tự fixed tick 0.25s: snapshot → credit Tinh Hoa → tiến phase/cycle/Power/mastery → credit snapshot Dị Chất/Tịnh Hóa → combat online → Phân Thân online → tính lại derived stats và publish sau commit. Rebirth/fight/giá dùng quote mới nhất và kiểm revision. Online/offline parity cho các hệ có chạy offline với cùng tick, remainder và snapshot. Không nhân multiplier Cổ Vật vào HP, exponent hoặc sản lượng lần hai.

## 6. Thiên Thực, gear và rương

Dùng tối đa 3 Rune ID đã mở, không trùng. Term mỗi Ấn = `speed×(1+max(0,log10(Power)))`, term bằng 0 nếu Power ≤0. DPS = tổng term × `min(3.5,1+log10(1+log10(1+Tinh Hoa/s)))` × GearMult × (1+Σ Cổ Vật DPS). Dùng Tinh Hoa/s bằng 0 cho factor 1. DPS không hợp lệ hoặc đội rỗng thì không bắt đầu; nếu đội mất hợp lệ trong lượt, dừng tại boundary và giữ reward các kill đã commit.

Gear dùng nguyên [slot, hệ số, công thức chí mạng kỳ vọng và bội phẩm](MVP2_RESOURCE_PROPOSAL.md#2-trang-bị). Chí mạng không roll theo hit. Xuyên Kháng trừ điểm phần trăm, kháng còn lại tối thiểu 0, hệ số kháng sàn 0.30. Damage thủ lĩnh áp dụng cho Tinh Anh/Hộ Vệ/Thủ Lĩnh. Equip swap atomic, mỗi đồ có instance ID và một vị trí kho/slot; đồ đang equip không phân rã. Chỉ số trên gear do slot+phẩm xác định. Người chơi có thể đổi đội/đồ; áp dụng snapshot mới từ tick sau. Mất Rune khi reset thì dừng encounter, không xử lý damage cũ hoặc auto retry.

| Vùng | Bội HP/Vàng/giá Cổ Vật | Kháng 5 cảnh | Mật Ấn theo tier Quái/Tinh Anh/Hộ Vệ/Thủ Lĩnh | Cổ Phù theo tier tương ứng |
|---|---:|---|---|---|
| Huyết Vực | 1 | 0/.03/.06/.10/.15 | .005/.04/.20/1 | 0/.04/.20/1 |
| Hàn Vực | 25 | .10/.15/.20/.25/.30 | .0075/.06/.25/1 | 0/.06/.25/1 |
| Hư Không Giới | 625 | .25/.30/.35/.42/.50 | .01/.08/.30/1 | 0/.08/.30/1 |

50 Quái / 10 Tinh Anh / 100 Quái / 5 Hộ Vệ / 1 Thủ Lĩnh. `H=600` ứng viên Huyết; HP mỗi con theo 5 cảnh `H,5H,1.5H,15H,150H` × bội vùng. Vàng gốc 10/50/10/150/1.000 mỗi kill. Mật Ấn drop 1, boss 2. Cổ Phù drop 1, boss 1/2/3 theo vùng; roll độc lập và không có roll Cổ Phù ở Quái. Preview odds thực sau modifier. Huyết Vương/Băng Đế/Hư Không Chi Chủ cấp Cổ Vật siêu cấp đúng một lần theo boss ID; hai boss đầu mở vùng kế tiếp. Không grant first-clear khi farm.

Combat online khi game foreground. Mỗi con có HP riêng và timeout đề xuất 120 giây active, damage theo snapshot đầu tick × 0.25; kill khi HP về 0, kill thắng tie với timeout, discard overkill, target tiếp theo bắt đầu tick sau. Thất bại giữ reward kill đã commit, không tăng tiến trình chưa clear, lùi về cảnh non-boss đã clear gần nhất; nếu không có thì dừng. Farm lặp đúng cảnh đã clear người chơi chọn, không tự tiến, không tự retry boss. Boss đã clear farm bằng lệnh challenge chủ động; mỗi lệnh một encounter. Persist HP/counter/run và timeout còn lại, pause ở background/load, chỉ tiếp tục qua lệnh người chơi. Một lần retry tạo run ID mới; kill của run cũ không replay. Không thưởng combat offline.

Rương cấp 1–9. Mở phẩm tối đa `min(level,8,cap vùng)` với F=0..SSS=8 và cap 5/7/8 theo vùng xa nhất đã mở. Tốn 1 Mật Ấn cho 1 đồ; weight theo proposal `decay(level)^grade` với decay .55 + .04×(L−1). Cấu hình weights nguyên tương đương, chuẩn hóa trên các phẩm hợp lệ, slot đều. L9 tăng odds, không bảo đảm SSS. Phân rã `2^grade` Linh Năng trước gear bonus; Linh Năng nâng cấp `20×2^(L−1)`, Vàng `1500×3^(L−1)`, cả hai debit atomic và giữ XP dư. Không được phân rã một instance đã tiêu hoặc nâng vượt cap.

## 7. Cổ Vật

Giữ đúng [danh mục thường/siêu cấp V4](MVP2_DESIGN.md#7-cổ-vật) và vùng mở tương ứng. Common mua một lần với Vàng theo 500/1.200/3.000/7.500/20.000 × bội vùng, lên level 1; nâng Vàng bằng `ceil(base×1.35^(L−1))`. Supreme first-clear lên level 1; giá gốc nâng đề nghị 20.000 × bội vùng. Năm bucket mỗi cấp: DPS +4%, speed +2%, Vàng +5%, Tinh Hoa/s +3%, gain +2%; mỗi món một bucket. Supreme theo thứ tự vùng dùng DPS, speed, gain. Tệp config chốt ID không phụ thuộc text UI.

| Mở pool | Artifact ID đề xuất | Bucket lần lượt |
|---|---|---|
| Huyết Vực | `blood_fang`, `crimson_wing`, `blood_lens`, `crimson_orb` | DPS, speed, Tinh Hoa/s, gain |
| Hàn Vực | `frost_core`, `glacial_seal`, `frost_mirror` | DPS, Vàng, Tinh Hoa/s |
| Hư Không Giới | `void_eye`, `void_wing`, `void_heart` | DPS, speed, gain |

Pool tích lũy, mọi ID đã mở weight 1. Roll thường trên cả owned lẫn unowned. Món mới level 1, món trùng +10 mảnh đúng ID. Giá nâng hiếm = level mới, tổng 54 mảnh để lên 10. Một counter toàn pool, 0–9; lần thứ 10 ép roll trong tập unowned có weight gốc nếu 9 lần trước trùng và còn món mới. Món mới đặt về 0. Đã đủ pool thì counter = 0, mọi draw cho mảnh. Mở rộng khi pool cũ chưa đủ giữ counter; mở rộng từ pool đã đủ bắt đầu 0. Đổi vùng đang xem không đổi pool, pity hay RNG. Preview xác suất theo nhánh hiện tại, không hiển thị locked ID như eligible.

Mọi loại cap đầu 10, tại cap được Hiến Tế, tiếp tục nâng cap +5 đến 30, level về 1. Giữ ownership/mảnh dư và +1 sacrifice count. Đề nghị duy trì hiến tế ở cap 30 với hệ số `1+0.10×min(n,4)+0.01×max(n−4,0)`, effect mỗi cấp × level hiện tại × hệ số, cộng trong bucket. Không chi thêm phí hiến tế. Preview giảm effect hiện tại, cap/bonus vĩnh viễn tăng, charge/grant chỉ sau confirm hợp lệ.

## 8. Giao dịch, save, offline và UI

- Dùng GameManager điều phối lệnh đồng bộ và feature handler sở hữu state. Quote read-only kèm revision/đối tượng; xác nhận stale thì cập nhật quote. Stage debit + grant + one-shot keys + RNG cursor + pity + state mutation rồi commit một snapshot. Khi thất bại giữ nguyên state/RNG/counter và không phát signal thành công. Dưới cùng revision, retry command ID trả trạng thái đã commit hoặc báo stale, không lặp charge. Test replay cả trước/sau save.
- RNG game xác định: SplitMix64 đếm theo stream `combat_seal`, `combat_talisman`, `chest`, `rare_summon`; seed stream và cursor serialized chuỗi 64-bit. Dùng biến thể toán modulo 2^64 và logical shift xác định, kể cả khi backend chỉ có signed int; test vectors. Dùng rejection sampling unsigned cho range weights, giữ cursor sau các giá trị bị loại. Xác suất theo rational/fixed precision có đơn vị chuẩn, ở 0/1 đạt đúng biên. Không dựa vào RNG của UI, số frame hoặc hành vi signed overflow của runtime. Roll thứ tự canonical theo ID; rương roll phẩm rồi slot. Không consume stream khi xem quote, giao dịch fail hoặc encounter không hợp lệ.
- Kill key `run_id/stage_id/kill_index`, first-clear theo stable boss ID, quà theo unlock ID, item/roll theo command ID, hiến tế theo artifact và revision/counter. Lưu high-water mark và outcome cần cho retry thay cho nhật ký vô hạn. Kill combat chỉ hiển thị sau commit. Dùng snapshot kiểm soát save/backup; giao dịch có RNG, claim và reset phát kết quả sau khi ghi save thành công, batch kill của tick nếu cần. Nếu khôi phục backup hợp lệ, khôi phục cả RNG/currency/ledger tương ứng và báo recovery, không nhận lại một phần từ bản khác.
- AS-012A định nghĩa migration v1→v2 cho Thức Tỉnh và TS, giữ v0→v1; phiên bản cho feature bổ sung tăng theo schema thật. Giữ nguyên Power, phase/remainder, ví, nâng cấp, lifetime, setting và mastery hợp lệ. TS vòng mới mặc định 0; không suy từ lifetime để bỏ qua gate mới. Giữ legacy entitlement/preference hợp lệ theo §3. Unknown ID, duplicate, sai kiểu hay >2 entries được ghi chẩn đoán và bảo toàn payload ngoài phần active; chọn tối đa hai ID hợp lệ đầu tiên theo thứ tự legacy, không cấp quyền cho dữ liệu sai. Không tự ghi đè bản gốc chưa backup. Save từ phiên bản tương lai chỉ báo trạng thái; save hỏng thử backup theo kiến trúc. Default an toàn tầng cao là khóa, ví 0, ledger rỗng; chỉ lệnh mở thật sinh quà.
- Offline dùng cap 28.800s và tick 0.25s của V16, elapsed âm bằng 0, chia chunk giữ remainder và khóa command. Chạy Ấn/Tinh Thông/Tịnh Hóa và Dị Chất thụ động nếu đủ gate; combat, RNG combat, Phân Thân và reset đều pause. Timestamp, credit, remainder và snapshot mới commit chung; kill tiến trình catch-up thì thử lại snapshot cũ. Report chỉ đọc credit đã commit.
- UI V16: bốn footer trước AS-014 gồm Ấn, Cộng Hưởng/Thức Tỉnh, Hồn Điện, Cài đặt; AS-014 thêm Dị Điểm trước Cài đặt thành năm. AS-012B dùng đúng slot Thức Tỉnh với 3 tab, AS-020 mở Thiên Thực theo ngữ cảnh. Dùng frame/icon có sẵn, row 56 logical px ở baseline 360, giữ safe area và mục tiêu chạm theo [spec](UI_IMPLEMENTATION_SPEC.md#v16-settings-and-selected-rune-cycle). Các concept cũ là tham chiếu art ở phần còn áp dụng. Giá, odds và hiệu ứng lấy snapshot đã validate. UI khóa/mở, song ngữ [VI/EN](LOCALIZATION.md), popup ba cột dùng nhãn/mũi tên ngoài màu. Có distinct Cổ Phù/Mật Ấn và mảnh theo món; asset mới cần phê duyệt riêng.

Data JSON theo feature owner và typed config theo [DATA_DESIGN.md](DATA_DESIGN.md). Thức Tỉnh sở hữu cặp/quyền/form/rank, prestige sở hữu bảng Tái Sinh/Đột Phá/Đồ, Rune sở hữu production/Tinh Thông, Tịnh Hóa và Phân Thân sở hữu state tầng mình, combat sở hữu stage/kill/reward, Trang Bị sở hữu gear/XP/rương, Cổ Vật sở hữu pool/mảnh/hiến tế. Config xác thực trước khi publish: schema, ID ổn định, cross-reference, trần/phí/pool không rỗng, phân bố chuẩn hóa, stage đúng số đếm, chỉ tier hợp lệ có Cổ Phù, đủ cổng và giá >0, item chỉ một vị trí. SaveService sở hữu migration/I/O. TRES/TSCN sở hữu visual; UI gọi command và đọc snapshot.

## 9. Kiểm hẹp và quyết định đã duyệt

- Giá trị V16 đã đối chiếu tại [economy](data/config/economy.json), [Ấn](data/runes/runes.json), [Thăng Hoa](data/progression/ascension.json): 10–120 giây, ×4, gain 0.0036, giá 1.095, level cap 100+25A, gain ×15 và giá ×10 mỗi Thăng Hoa. Fixture TS1/5/10 chỉ xét đội đã mở, level cap tại A tối thiểu (0×10; 2×10; 5 cho năm Ấn đầu + 4 cho năm Ấn cuối), Power đầu 1, bỏ modifier và bỏ thời gian mua/Thăng Hoa. Xấp xỉ `P_i≈speed_i×gain_i×t` rồi tích phân thu nhập với speed cố định, cho thời gian tích ngưỡng lần lượt **6.66e3 / 1.34e9 / 2.95e18 giờ** ở cấu hình cố định. Đây là đối chiếu độ lớn, không phải thời gian chơi: người chơi có thể đạt thêm Thăng Hoa, mua bonus và chọn build. Các giá trị không chứng minh cổng bất khả thi, nhưng cổng tối thiểu tự nó chưa chứng minh nhịp khả dụng. Bổ sung một lộ trình tham chiếu bên dưới để kiểm tính khả thi; AS-021/024 vẫn sở hữu tuning nhiều build.
- **Đối chiếu nhịp bổ sung (Dot, 2026-12-30):** một mô hình số học float đơn giản từ save mới, tick 0,25 giây, xét đúng ngưỡng và điều kiện TS1–10, tối đa 1 thao tác mỗi 2 giây (ưu tiên mở Ấn, sau đó luân phiên mua MAX hoặc Thăng Hoa Ấn đang cap). Từ vòng TS2 chọn hai Cộng Hưởng mặc định (bonus chỉ khi cả hai Ấn mở); từ vòng TS4 dùng Tụ Linh Trận miễn phí đúng mẫu, chỉ hiệu lực khi cả 10 Ấn mở. Không mua Hồn Điện/Tinh Luyện/bonus tùy chọn, không tuning thông số. Kết quả đại diện: vòng TS1 **2.628 giây (43:48)**; TS5 **2.442 giây (40:42)**; TS10 **3.174 giây (52:54)**; tổng 10 vòng **25.938 giây (7:12:18)**. Tất cả 10 cổng đạt trong lộ trình tham chiếu. Đây là kiểm khả thi mô hình đơn giản, không phải Godot runtime, không phải số đo APK hay cam kết thời gian chơi thực tế. Mức Thăng Hoa tham chiếu có thể vượt điều kiện tối thiểu, giải thích chênh lệch với fixture cố định ở trên. Huy duyệt giữ nguyên ngưỡng và cấu hình khởi điểm; không mô phỏng rộng hoặc chỉnh balance trước code. AS-021/024 đo nhiều lộ trình và cân bằng.
- Kiểm cổng không vòng phụ thuộc: TS3 có hai cặp miễn phí, TS4 có Tụ Linh miễn phí ngay sau TS3; TS7/8/10 không đòi vật phẩm tầng cao, Thăng Hoa 5 không bị chặn bởi cap riêng. TS11+ dùng lại TS10, dị điểm TS≥10 và 1e300, điểm Thiên Phú 3/4/5/9 ở TS10/15/20/40; có thể chủ động Tái Sinh để đạt tiếp, Hợp Nhất giữ build và khóa đúng lớp Đột Phá. Tịnh Hóa tier IV giá 1 cũng đủ mở từ lần Đột Phá thành công đầu.
- Kiểm số học Huyết Vực: 475H, 3.750 Vàng, kỳ vọng 4.15 Mật Ấn/lượt, 2.4 Cổ Phù/lượt trước modifier. Boss Huyết cần 750 DPS hiệu dụng để diệt trong 480 tick, Quái đầu cần 5. Đội không có sát thương dương thì chưa được bắt đầu. Quà 10 Mật Ấn tạo đường vào gear trước clear. Timeout, HP và giá chỉ là giá trị thử; cần đo thực tế ở AS-021. Equip đầy A/SSS tại Quái kháng 0 cho ×2.523/×6.623. Khi pool đã đủ, duplicate 10 mảnh không mở item ngoài pool. At-cap 30, 4 hiến tế và DPS +4%/level cho +168%; xác nhận cảm nhận tiến trình và stacking ở AS-021.
- Guard cần triển khai fixture: zero/finite/compare sát ngưỡng, Đột Phá lần 9→10→retry, save v0/v1 và legacy malformed/unknown, hai bậc cache quote stale, TS3/4 điều kiện miễn phí, mastery biên 99→100 và nhảy nhiều mốc, tick Tịnh Hóa không truyền hai tầng, combat timeout/kill tie và farm fallback, clear gift/first-clear replay, pity draw 9/10 và pool mở rộng, đồng tick hai Phân Thân, resume giữa catch-up.
- **Quyết định Huy duyệt baseline (2026-12-30):** (1) Hợp Nhất giữ build, post10 lặp TS10, quote 1–3 trước bonus, TS vòng legacy khởi tạo 0 và giữ entitlement legacy có gate khi quay vòng. (2) Giữ mốc TS sau kiểm nhịp hẹp, hoãn cân bằng rộng đến AS-021/024. (3) Duyệt bảng cấu hình khởi điểm combat online, timeout/kháng/drop/pool, cap 30 + hiến tế tiếp, k=.1 và Đồ mốc 1/2/4. (4) Hoãn HP/phòng thủ đội người chơi; không tự đưa vào MVP2.
