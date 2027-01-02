> **LEGACY V2 — PENDING FOR V3.** Historical V2 reference only; not an active V3 requirement. V2 completion statuses below are historical and unchanged. No gameplay, UI scene or workflow is carried into V3 unless separately approved.

# Vực Thẳm Vô Tận — MVP2 Design V4
**2026-12-29 · Phạm vi thiết kế Huy đã chốt qua thảo luận; chưa triển khai.** Bản draft AS-012/JSON trước V4 không còn là hợp đồng reset hay economy mới; chỉ tái sử dụng tham số không mâu thuẫn sau owner review. Thay bản V3 và mọi concept có thuật ngữ/mốc cũ. AS-012 sau MVP1 kiểm hợp đồng, chốt số liệu/công thức, reset matrix và kiểm an toàn tối thiểu; AS-021/024 đo cân bằng, không mô phỏng rộng trước code. Mọi số ngoài milestone được ghi rõ là ví dụ/giá trị khởi điểm cần duyệt. Không dùng ảnh mockup làm dữ liệu. [MVP2_RESOURCE_PROPOSAL.md](MVP2_RESOURCE_PROPOSAL.md) là tập trung các tham số ứng viên cho AS-012 (DPS/HP, drop, rương/gear/cổ vật, Tịnh Hóa, Phân Thân, Dị Chất); không có hiệu lực contract trước owner review. Quy tắc Cổ Phù/duplicate mảnh/pity trong mục 7 và Thức Tỉnh đã chốt có ưu tiên.

Bản [contract AS-012](MVP2_AS012_CONTRACT.md) tập hợp công thức, dữ liệu khởi điểm và quyết định đã được Huy duyệt 2026-12-30; sau khi PR AS-012 merge, dùng contract làm chuẩn triển khai, các thông số vẫn có thể tuning có duyệt ở AS-021/024.

## 1. Cây tính năng

- MVP1: 10 Ấn, Thăng Hoa, Tái Sinh, Hồn Điện, Cộng Hưởng, Tinh Thông tích ngầm, lưu/offline. MVP2 Thức Tỉnh giữ nguyên pair IDs hiện hữu và bổ sung Linh Trận/Tinh Luyện theo [thiết kế riêng](MVP2_THUC_TINH_DESIGN.md).
- SIÊU VIỆT: 10 Tái Sinh trong vòng hiện tại; Thiên Phú 16 node, Tinh Thông từng Ấn.
- DỊ ĐIỂM: sau Siêu Việt, nút Đột phá khi 10 Tái Sinh vòng hiện tại và Tinh Hoa ≥1e300. Thưởng Dị Chất; Đột Phá 1–9 reset các lớp thấp. Dị Điểm Đồ cấp thưởng một lần theo mốc. Tịnh Hóa tạo Nguyên Năng qua Tinh Giới → Tinh Vân → Tinh Cầu → Tinh Thể. Phân Thân mở theo mốc và mua bằng Nguyên Năng.
- HỢP NHẤT: mốc Đột Phá cuối cùng dự kiến 10; không còn Đột Phá/reset Dị Điểm sau đó, tự phát sinh Dị Chất/giây khi Tinh Hoa ≥1e300 mà không tiêu hao hoặc giới hạn Tinh Hoa. Mở Thiên Thực cùng mốc. Đề xuất lần 10 là giao dịch cuối nhận thưởng và giữ build hiện tại; xác nhận ngoại lệ reset ở AS-012.
- THIÊN THỰC: Dị Vực → Đội hình Ấn, DPS, chiến đấu farm Vàng/Mật Ấn/Cổ Phù; Trang Bị 6 loại, rương 9 phẩm, phân rã Linh Năng; Cổ Vật thường/hiếm/siêu cấp, Hiến Tế tăng sức mạnh vĩnh viễn và cap.
- Sau MVP2: Cổ Vật Tối Thượng, **Thử Thách Siêu Việt (tùy chọn, MVP3)**, Chiều Không Gian, Khai Nguyên, thêm Dị Vực và admin cân bằng riêng. Thử Thách không phải điều kiện hay nội dung MVP2. Không hiện chức năng chưa triển khai ngoài trạng thái Đang phát triển phù hợp.

## 2. Siêu Việt và Thiên Phú
Mở ở 10 Tái Sinh VÒNG HIỆN TẠI, không reset tại thời điểm mở. Bốn nhánh, mỗi nhánh 4 node (3 node chuẩn và capstone), tổng 16 node. Có thể mua node đầu của mỗi nhánh ngay khi có điểm. Ba node sau cần node liền trước trong cùng nhánh. Ngân sách 3 điểm tại TS10, thêm 1 mỗi 5 TS, tối đa 9 tại TS40. Giữ ID và hiệu ứng của các node nhánh. Respec miễn phí ngoài reset/fight. Khi nạp save v3 cũ, bỏ phân bổ Khởi Nguyên và hiệu ứng +10% Khuếch Đại. Giữ các phân bổ nhánh hợp lệ và tính số điểm còn lại từ ngân sách.
| Nhánh | Node 1–3 (giá trị draft) | Capstone |
|---|---|---|
| Phá Diệt | Huyết Nộ +10%, Cuồng Năng +15%, Thiên Phá +20% gain | Thần Phá +10% gain nếu Ấn đã Thăng Hoa |
| Thời Không | Thời Lưu +5%, Gia Tốc +10%, Thời Vực +15% tốc độ | Vĩnh Hằng +20% với basePeriod ≥15s |
| Hồn Sư | Tụ Hồn +10%, Nhiếp Hồn +20%, Vạn Hồn +30% thưởng Hồn Thạch | Luân Hồi +15% nếu ≥6 Ấn mở trước reset |
| Sáng Thế | Khắc Ấn +0.003, Hư Không Pháp +0.005, Thiên Luật +0.007 số mũ | Thiên Luật Vô Cực +0.005 mỗi cặp Cộng Hưởng hiệu lực, tối đa 0.01 |
Các mức đề xuất, AS-012 duyệt modifier order, cap, giá điểm, reset. Tinh Thông từng Ấn tích ngầm trước Siêu Việt, khi mở thưởng cao nhất 100/10k/1m chu kỳ (+1/3/5% gain, không cộng dồn, không hồi tố). Xem MVP2_MASTERY_PLAN.md.


Vào Thiên Phú bằng icon Siêu Việt ở góc trái dưới Ấn Đồ. Trước TS10 vòng hiện tại, Phong Ấn mở thông báo điều kiện màu đỏ. Khi đủ cổng, cây mở toàn màn hình trong safe area với bốn khung Cổ Ấn song song và đủ 16 node; X hoặc Back về đúng Ấn đang chọn. Hồn Điện giữ Cơ bản, Cộng Hưởng và Linh Trận. Sau Siêu Việt, ký hiệu Tinh Thông cạnh cấp/Thăng Hoa mở popup mốc, tiến độ và thưởng của Ấn được chọn. Xem [đặc tả UI](UI_IMPLEMENTATION_SPEC.md#as-013-thiên-phú-và-tinh-thông).

## 3. Dị Điểm Đồ, Đột Phá và Hợp Nhất
Điều kiện lần đầu mở màn: 10 Tái Sinh vòng hiện tại. Sau mở, màn Dị Điểm, tiến trình tầng cao và các tài nguyên tầng cao luôn còn; trước mỗi lần Đột Phá 1–9 phải hoàn thành lại 10 Tái Sinh vòng hiện tại và Tinh Hoa hiện có ≥1e300. Reward draft max(1,floor(sqrt(log10(E)-299))) grant một lần đúng lúc xác nhận; UI hiển thị quote giữ/mất ba cột. Thiên Phú/Siêu Việt và vòng Tái Sinh reset, lịch sử lifetime giữ riêng.
| Mốc Đột Phá | Dị Điểm Đồ — thưởng vĩnh viễn (số liệu AS-012) |
|---|---|
| 1 | Tăng Tinh Hoa sinh ra |
| 2 | Giảm chi phí nâng Ấn |
| 3 | Mở Luyện Ấn, Thăng Hoa, Tái Sinh |
| 4 | Tăng Hồn Thạch từ Tái Sinh |
| 5 | Mở Phân Thân Hồn Điện |
| 7 | Mở Phân Thân Thiên Phú |
| 10 | Hợp Nhất và Thiên Thực |
Ledger milestone derived count/claim atomic, không cộng lặp, không reset Đồ. Không tự Đột Phá. Tốc độ các vòng sau nhanh hơn nhưng phải chơi lại lower loop. AS-012 xác nhận mốc, tỷ lệ/stacking, reset thứ 10 ngoại lệ, không mốc bất khả thi.
Hợp Nhất (Convergence) là mốc cuối, **không chuyển trừ bất kỳ Tinh Hoa nào**. Tinh Hoa không bị cap ở 1e300, tiếp tục tăng tới vô tận; sản lượng Dị Chất/giây là hàm tăng đơn điệu theo Tinh Hoa hiện có, bằng 0 dưới ngưỡng. Ví dụ draft k×sqrt(log10(E)-299) ở E≥1e300, k/tích phân tick cần duyệt. Không grant reward Đột Phá mỗi tick, không tự bấm reset, không dùng double overflow. Trước Hợp Nhất header preview thưởng khi đủ điều kiện và CTA Đột phá; sau Hợp Nhất header +x/s, badge Đã Hợp Nhất CTA không hoạt động. Rebirth/Thăng Hoa vẫn hoạt động khi người chơi chủ động; chỉ kết thúc reset tầng Dị Điểm. Thiên Thực mở vĩnh viễn.

### Thức Tỉnh (AS-012 contract; implementation after MVP1 acceptance)
Cộng Hưởng keeps the two default links and adds one-time Hồn Thạch permission purchases at TS2/4/7; max two links active and both Runes must be open. Linh Trận opens at TS3 with one exact ten-position template active and requires all Runes open. Tinh Luyện opens at TS6, ranks each Rune 0–5 for 1/2/4/8/16 Hồn Thạch and grants linear +5% GainPerCycle per owned rank after a current-cycle Ascension. Values are initial approved design values, not balance-tuned. See [MVP2_THUC_TINH_DESIGN.md](MVP2_THUC_TINH_DESIGN.md) for template matching, legacy migration and reset detail.

### Ma trận reset (AS-012 xác nhận)
K=giữ, R=reset, +=nhận/mở, — không tác động. Siêu Việt là unlock, không reset.
| State | Thăng Hoa | Tái Sinh | Siêu Việt | Đột Phá 1–9 | Hợp Nhất lần 10 (đề xuất) |
|---|---|---|---|---|---|
| Tinh Hoa | K | R | K | R | K |
| Ấn mở/cấp/power/phase | R Ấn mục tiêu, giữ unlock | R | K | R | K |
| Thăng Hoa count theo Ấn | + | R | K | R | K |
| Tinh Thông (counter vòng) | K | K | mở bonus | R | K |
| Hồn Thạch | K | + | K | R | K |
| Hồn Điện nâng cấp | K | K | K | R | K |
| Thức Tỉnh (pair permissions, active links, Linh Trận selection, Tinh Luyện ranks) | K | permissions/ranks/selection K; bonuses dormant until gates | K | keep only safe preferences; revoke purchased pair permissions and all ranks; re-lock cycle gates | K |
| Siêu Việt, điểm/alloc Thiên Phú | K | K/+ | + | R | K |
| Tái Sinh vòng hiện tại | K | + | K | R | K |
| Lifetime Tái Sinh/thống kê/cài đặt | K | +/K | K | K | K |
| Dị Chất | K | K | K | + | +, sau đó passive |
| Dị Điểm count, Đồ | K | K | K | + | +/final |
| Tịnh Hóa, Nguyên Năng, Phân Thân sở hữu/bật tắt/ưu tiên | K | K | K | K; chờ feature hợp lệ | K |
| Thiên Thực, Dị Vực, Vàng/Mật Ấn/Linh Năng/Cổ Phù, mảnh từng Cổ Vật hiếm, rương, Trang Bị, Cổ Vật, Hiến Tế | K | K | K | K | mở vĩnh viễn |
Không giữ DPS cũ khi thấp tầng reset; kết thúc/tạm dừng lượt chiến đấu và recompute tại safe boundary, không phát thưởng hai lần. Không tự retry boss sau load/reset. Quyết định mastery reset vòng thay thế planning cũ giữ qua Dị Điểm.

## 4. Tịnh Hóa và Phân Thân
Tịnh Hóa (Purification) dùng Dị Chất mua 4 tầng, giữ stable tier IDs và tài nguyên. Tên theo bậc:
| Bậc | Tên VI | EN đề xuất | Art/sản xuất |
|---|---|---|---|
| IV | Tinh Giới | Star Realm | Tiểu vũ trụ tím-vàng, sinh Tinh Vân |
| III | Tinh Vân | Nebula | Dải tinh vân tím, sinh Tinh Cầu |
| II | Tinh Cầu | Star Orb | Cầu xanh, sinh Tinh Thể |
| I | Tinh Thể | Crystal | Tinh thể xanh, sinh Nguyên Năng |
Chuỗi snapshot tick IV→III→II→I, nhất quán online/offline; không đếm đôi sản lượng trong cùng tick. Giá/scaling, rates từ JSON. Khuếch Đại từ số dư Nguyên Năng hiện có, chi tiêu giảm hệ số, sản xuất phục hồi. Formula draft 1+0.5 log10(1+Energy), chưa final. Từng Phân Thân sở hữu vĩnh viễn bằng Nguyên Năng một lần, bật/tắt riêng, mặc định auto reset tắt:
- Luyện Ấn: chế độ x1/x10/x100/MAX đang chọn, thứ tự deterministic và kiểm affordability.
- Thăng Hoa khi cap và hợp lệ.
- Tái Sinh: ngưỡng Hồn Thạch tối thiểu người dùng nhập, chỉ reset khi quote đạt; không offline auto reset.
- Hồn Điện (mốc 5): tự mua nâng cấp hợp lệ theo ưu tiên do user chọn, không tiêu quá ví.
- Thiên Phú (mốc 7): tự cộng điểm theo nhánh/priorities hợp lệ, không tự respec, không nhận lại điểm; chờ Siêu Việt của vòng hiện tại.
Tối đa một reset/tick, cooldown/order do AS-012 chốt, no auto Đột Phá. Cảnh báo tiêu hao Nguyên Năng ba cột, checkbox Không hiện lại (mặc định off) chỉ lưu sau confirm thành công; tùy chọn cài đặt bật/tắt cảnh báo không bỏ validation.

## 5. Thiên Thực — Dị Vực
Mở vĩnh viễn ở Hợp Nhất/10 Đột Phá. 3 tab con: Dị Vực, Trang Bị, Cổ Vật. Chiến đấu viễn chinh auto, không biến game thành action RPG. Đội hình tối đa 3 Ấn đã mở, DPS lấy từ chu kỳ/nguyên tố, modifier từ Tinh Hoa/giây dùng log/sublinear để không lấn át đồ, nhân Trang Bị và Cổ Vật đúng một lần. Không lấy trực tiếp số dư Tinh Hoa làm DPS, không dùng Tinh Hoa mua đồ, không dùng Vàng nâng Ấn. Chốt damage/HP, kháng, thời hạn, snapshot/live, modifier ordering trong AS-012.
| Vùng | Quái | Tinh Anh | Quái | Hộ Vệ | Thủ Lĩnh |
|---|---:|---:|---:|---:|---|
| Huyết Vực | 50 | 10 | 100 | 5 | 1 Huyết Vương |
| Hàn Vực | 50 | 10 | 100 | 5 | 1 Băng Đế |
| Hư Không Giới | 50 | 10 | 100 | 5 | 1 Hư Không Chi Chủ |
Tăng HP/phần thưởng và drop theo vùng thay vì thay đổi số kills tùy tiện. Khó hơn và tier tinh anh/hộ vệ/thủ lĩnh có xác suất Mật Ấn cao hơn. User chủ động chọn thử cảnh hoặc thách đấu; thua lùi cảnh farm hợp lệ gần nhất đã vượt, bảo toàn tiến trình, không auto retry. Nếu chưa có cảnh farm thì dừng, không sinh Vàng/Mật Ấn/Cổ Phù ảo. Farm kill hợp lệ phát Vàng và roll Mật Ấn đúng một lần; riêng Tinh Anh/Hộ Vệ/Thủ Lĩnh có thêm roll Cổ Phù một lần theo cấu hình tier/vùng, Quái thường không rơi Cổ Phù. Drop Cổ Phù không phụ thuộc first-clear và không grant first-clear lần nữa. Tỉ lệ khởi điểm và nhịp farm do AS-012 chốt, đo tại AS-021/024. Ledger kill/reward/cảnh, RNG persist deterministic nếu cần, save/load atomic; offline combat cần AS-012 chốt parity/cap, không phát ảo. First clear Huyết Vương mở Hàn Vực, Băng Đế mở Hư Không Giới; sau Hư Không Chi Chủ có vùng tiếp theo 'Đang phát triển'. UI năm stage, icon theo tier, đã diệt huy hiệu, đang đánh kiếm chéo, khóa xích/Phong Ấn, HP, DPS, Vàng/kill/phút/lượt, counter, đội hình Ấn, retry/farm controls.

## 6. Trang Bị, Rương, Mật Ấn và Linh Năng
- Tặng 10 Mật Ấn đúng một lần khi mở Thiên Thực. Hạ quái valid mới roll Mật Ấn; xác suất tăng theo map/tier, không thưởng khi thua. Mở Rương bằng Mật Ấn, không Vàng/tiền thật. Cost/odds/grade table AS-012 duyệt, deterministic RNG với persist ledger, không re-roll khi reload. Một rương mở trả 1 item theo loại và phẩm, có preview xác suất thực theo level.
- Sáu slot cho CẢ đội hình: Nón, Giáp, Áo Choàng, Vũ Khí Chính, Vũ Khí Phụ, Giày. 9 phẩm F→E→D→C→B→A→S→SS→SSS. Vũ khí tăng damage; các slot còn lại có chỉ số chiến đấu hữu ích (crit, tốc độ, DPS theo config). Không tự giả định player-HP mechanic.
- Rương level 1–9 đề xuất, phẩm cao mở dần theo cấp + mốc map (Huyết Vực ≤A, Hàn Vực S/SS, Hư Không Giới SSS là hướng; AS-012 chốt). Phẩm thấp vẫn có ích, odds minh bạch, không đảm bảo SSS.
- Khi mở đồ: popup Hiện tại/Mới (DPS & stats có ↑ xanh/↓ đỏ), Trang bị hoặc Phân rã. Đồ cũ chuyển kho, không tự thay; item chưa dùng hoặc dư vào kho. Gear đang trang bị không thể phân rã trực tiếp. Phân rã nhận Linh Năng theo phẩm/giá trị một lần, tiêu item atomic; không hoàn Vàng. Đủ ngưỡng Linh Năng thì trả Vàng nâng Rương, dùng đúng ngưỡng và giữ dư, tăng cấp/odds; không mất dư hoặc trả phí hai lần.
- Kho đồ, chest level/XP, equipped slot, roll results, balances and once-only gift persist, save versions backward-compatible; không hardcode rarity percentages; AS-021/024 đo pacing, rơi, cost và DPS.

## 7. Cổ Vật
| Mốc | 5 Cổ Vật thường mua bằng Vàng (effect dự kiến) | Siêu cấp first-clear |
|---|---|---|
| Huyết Vực | Huyết Phù (DPS), Linh Vũ (tốc độ Ấn), Kim Ấn (Vàng), Hắc Tinh (Tinh Hoa/s), Huyết Châu (gain/chu kỳ) | Huyết Tâm |
| Hàn Vực | Băng Nha, Hàn Vũ, Ngân Chương, Sương Ngọc, Băng Liên tương ứng cùng 5 nhóm effect | Băng Phách |
| Hư Không Giới | Hư Không Phù, Tinh Vũ, Thiên Kim Ấn, Tử Tinh, Hạch Hư Vô tương ứng cùng 5 nhóm effect | Hư Vô Chi Nhãn |
Mở nhóm 5 theo tiến độ vùng; mua mỗi món Cổ Vật thường bằng Vàng và nâng cấp bằng Vàng. 3 Cổ Vật siêu cấp tự thưởng 1 lần khi first-clear, không bán như thường. Không thêm Tối Thượng trong MVP2. Tổng scope 28 Cổ Vật.

### Cổ Vật hiếm — Cổ Phù và mảnh (Huy chốt 2026-12-30)
- 10 món hiếm, pool mở theo mốc vùng. Triệu hồi dùng **Cổ Phù** (khởi điểm 1 Cổ Phù/lượt), không dùng Vàng, Mật Ấn hay tiền thật. Cổ Phù rơi từ Tinh Anh/Hộ Vệ/Thủ Lĩnh; không rơi Quái thường. Tên, effect, xác suất theo pool và drop table chốt ở AS-012.
- Ra món chưa sở hữu: mở sở hữu cấp 1. Ra món đã sở hữu: không cấp thêm bản sao; cộng 10 mảnh riêng của chính món đó (giá trị khởi điểm). Mảnh theo stable artifact ID, không là ví toàn cục và không dùng cho món khác.
- Nâng Cổ Vật hiếm chỉ bằng mảnh của chính món, không Vàng. Chi phí khởi điểm bằng cấp mới (1→2 tốn 2 mảnh, 2→3 tốn 3 mảnh...). Hiển thị mảnh đang có/cần và giá trị hiện/mới; đủ mảnh mới nâng, giữ số dư. Cấp 1→10 tổng 54 mảnh theo draft, không coi là cân bằng cuối.
- Bảo hiểm khởi điểm: tối đa 10 lượt triệu hồi liên tiếp không ra món mới khi còn món chưa sở hữu *trong pool đang mở*; lượt thứ 10 bảo đảm một món chưa sở hữu hợp lệ. Khi nhận món mới đặt lại bộ đếm; nếu pool đã sở hữu hết, mọi lượt hợp lệ đổi mảnh bình thường và không tạo món ngoài pool. Quy tắc khi pool mở rộng/chuyển vùng chốt AS-012; hiển thị tiến độ bảo hiểm và xác suất áp dụng thật.
- Lưu ví Cổ Phù, RNG, bộ đếm bảo hiểm, quyền sở hữu/cấp/cap, từng số dư mảnh theo ID, ledger roll/drop; charge/roll/grant mảnh hoặc sở hữu là một giao dịch atomic, không reroll khi reload, không cấp trùng do retry. Nâng cấp quote/charge/grant atomic; không âm mảnh. Legacy save default-safe; không thay runtime MVP1.

Cổ Vật thường/siêu cấp nâng bằng Vàng tới cap; Cổ Vật hiếm nâng bằng mảnh tới cap. Tất cả dùng Hiến Tế khi đạt cap. Preview cấp hiện/mới, effect giảm, cap tăng, vĩnh viễn tăng (ba cột). Reset level về 1, giữ ownership và mảnh còn dư của món hiếm, tăng sacrifice count/bonus/cap atomic. Cổ Vật hiếm dùng cap khởi điểm 10, +5 mỗi Hiến Tế; bonus vĩnh viễn và cap ceiling cần chốt AS-012 như các nhóm khác. Không yêu cầu Vàng để Hiến Tế món hiếm. Draft cap khởi đầu 10, +5 mỗi hiến tế đến cap 30 rồi vẫn hiến tế lấy +1% vĩnh viễn mỗi lần (đề xuất; cần cân bằng). Không reset game/vùng/Vàng; bonus layer riêng không chồng nhân giàu nhanh vô hạn. Áp dụng modifier đúng vị trí: GainPerCycle, Essence/sec, Speed, reward Gold/DPS; không tính hai lần. Dữ liệu JSON, TRES art.

## 8. Tám tài nguyên, UI và phạm vi
| Tài nguyên | Nguồn | Công dụng |
|---|---|---|
| Tinh Hoa | Ấn | Mở/nâng Ấn; liên kết DPS qua tốc độ, Hợp Nhất sinh Dị Chất theo số dư không tiêu hao |
| Hồn Thạch | Tái Sinh | Hồn Điện |
| Dị Chất | Đột Phá trước Hợp Nhất; sau đó passive | Tịnh Hóa |
| Nguyên Năng | Tinh Thể | Khuếch Đại và mua Phân Thân |
| Vàng | kill hợp lệ | nâng Rương, mua/nâng Cổ Vật thường và nâng Cổ Vật siêu cấp |
| Mật Ấn | quà đầu + drop kill | mở rương Trang Bị |
| Linh Năng | phân rã | tiến trình nâng rương, dùng Vàng thanh toán |
| Cổ Phù | kill Tinh Anh/Hộ Vệ/Thủ Lĩnh hợp lệ | triệu hồi Cổ Vật hiếm |
Mảnh Cổ Vật hiếm là tiến trình riêng từng món, không phải tài nguyên dùng chung thứ chín.
Không quy đổi làm giảm Tinh Hoa sau Hợp Nhất; không trộn economy hay trả phí thật.

Footer giữ bốn slot theo V16 trước AS-014. Thức Tỉnh thay cùng slot Cộng Hưởng và có ba tab Cộng Hưởng / Linh Trận / Tinh Luyện. Xem [thiết kế Thức Tỉnh](MVP2_THUC_TINH_DESIGN.md). AS-014 thêm Dị Điểm trước Cài đặt thành năm slot cố định; vào Dị Điểm dùng header hai ví Dị Chất, Nguyên Năng không tên riêng, cùng baseline, chạm mở chú thích. Các subpage Dị Điểm | Dị Điểm Đồ | Tịnh Hóa | Phân Thân; lối vào Thiên Thực sau Hợp Nhất không thêm icon thứ sáu, AS-020 chốt chuyển trang contextual. Thiên Thực dùng tài nguyên theo ngữ cảnh, tab Dị Vực|Trang Bị|Cổ Vật. So sánh 3 cột: nhãn/Hiện tại/Mới, tăng xanh đậm ↑, giảm đỏ đậm ↓; popup nhỏ, không che thao tác; close x nhỏ. Áp dụng approved concept baseline UI_DESIGN.md: gameplay ưu tiên 1; khoảng 80% tương đồng tổng thể là đủ nhưng giữ chuẩn khung, viền, nền, icon và hệ nhận diện. 14 concept V4 đã duyệt tại `art/mvp2/concepts/v4/`; ảnh cũ chỉ tham khảo art, không là visual spec. Chuỗi icon Tịnh Hóa khác silhouette, luồng năng lượng qua ấn chú thay mũi tên. Stable technical IDs và tên file art hiện hữu không đổi vì thuật ngữ.

## 9. Handoff, QA và scope gate
Mỗi hạng mục mở AS riêng (ROADMAP.md), branch từ release, PR, Godot import/start + kiểm đường thay đổi và invariant critical khi đụng save/reset/RNG/currency; UI đối chiếu concept trước review. AS-012A/012B implement Thức Tỉnh only after MVP1 acceptance and approved AS-012 contract; use the Huy-approved reference image set; no runtime assets change in this docs PR. Không broad simulation ở AS-012; full balance & device QA tại AS-021/024. Giữ BigNumber, fixed tick snapshot, schema/data validation, migration backup, after-commit events, ownership boundaries. Mọi milestone claim/drop/first-clear/summon/upgrade/sacrifice/chest/equip phải atomic idempotent và không âm ví. Thức Tỉnh có các giá trị khởi điểm đã được duyệt trong [MVP2_THUC_TINH_DESIGN.md](MVP2_THUC_TINH_DESIGN.md); AS-012 vẫn chốt công thức và thứ tự modifier cùng hợp đồng save/reset/offline trước production. Với feature khác chưa có công thức/cost/effects/rarity/drop/UX cụ thể, đề xuất ở AS-012, Huy duyệt trước production. Không triển khai trước MVP1 exit QA và balance approval.


### Clarification: Thử Thách Siêu Việt
Optional player-selected restriction challenges (for example, no resonance or limited upgrades) with a small permanent bonus are MVP3 only. They are not required for MVP2 progression. Siêu Việt itself unlocks at current-cycle TS10 without a reset. Additional post-TS10 Rebirth requirements and the bounded reward formula are specified in `MVP2_THUC_TINH_DESIGN.md` and must be resolved at AS-012 while keeping later talent-point milestones reachable.
