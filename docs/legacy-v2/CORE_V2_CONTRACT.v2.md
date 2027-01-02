> **LEGACY V2 — PENDING FOR V3.** Historical V2 reference only; not an active V3 requirement. V2 completion statuses below are historical and unchanged. No gameplay, UI scene or workflow is carried into V3 unless separately approved.

# Abyssal Singularity — Core V2: hợp đồng kinh tế và tiến trình

> **Cân bằng 1.0 · Huy duyệt 01-01-2027** — [§11](#11-cân-bằng-10-huy-duyệt-01-01-2027) thay thế các con số và công thức tương ứng ở §2–§6. Chỗ khác nhau thì theo §11. Chưa nghiệm thu nhịp chơi trên máy thật.

> **Core V2 QA · Huy, 31-12-2026** — Quy định này thay thế hướng dẫn GM cũ bên dưới. Bản QA chơi và dùng GM trên cùng một MainShell, GameManager và save `user://core_v2/qa`. Giữ màn chơi GM vc13, hiển thị QA và tốc độ. Đóng công cụ trở về chính phiên đó. Reset phải xác nhận, đưa về game mới ×1. Đo pacing từ đầu ở ×1, không dùng lệnh GM. Bản thường tắt GM và chỉ dùng `user://core_v2/real`. Hai bản không dùng chung save, không đụng dữ liệu V1.

> **AS-CORE2-A** triển khai logic và save schema 7 trong namespace Core V2. Huy đã duyệt `versionName = 1.2.0` cho APK V2 đầu tiên. Giữ version nội bộ và versionCode hiện tại ở A. Chỉ đổi cấu hình build và xuất APK trong đợt QA/export được duyệt. UI giữ nguyên asset, khung, layout và padding, chỉ cập nhật số liệu và nhãn cần thiết.

**Trạng thái:** Contract mục tiêu Core V2; có hiệu lực định hướng triển khai khi PR này được owner duyệt merge. Hướng cộng sản lượng thay cho tích Power đã được Huy chọn ngày 31-12-2026; Huy yêu cầu Core V2 áp dụng công thức mới ngay, bỏ migration V1 (31-12-2026). Save Core V2 khởi tạo mới trong namespace riêng, không xóa hoặc sửa save Core V1. Các tham số thử nghiệm và policy dưới đây được trình duyệt qua PR trước khi sửa runtime.

**Branch:** Core V2 uses `release2` forked from the exact Core V1 vc13 baseline; all Core V2 PRs/fixes/APK exports target `release2`. `release` remains frozen, never merge V2 there. See [GIT_WORKFLOW.md](GIT_WORKFLOW.md).

**Baseline:** release 0.2.0 QA vc13, commit `6d256986d41df9a4c602e516978d2b72e29a305a` (AS-015 + UI V4). Không áp dụng cho APK vc13 đã phát hành. Phạm vi chỉ thay engine kinh tế Ấn, reward/gate phụ thuộc Tinh Hoa, offline và UI liên quan; không thay danh mục, asset, ID, luồng mở Thức Tỉnh/Siêu Việt/Dị Điểm/Thiên Thực đã chốt. Không triển khai Phân Thân hoặc Thiên Thực trong task này.

## 1. Mục tiêu và quyết định

- Mỗi lần mua Cấp/Thăng Hoa có tác động nhìn thấy ngay. Không tạo thêm Power mỗi chu kỳ; nếu cấu hình không đổi, sản lượng/giây không đổi qua thời gian (ngoại lệ bonus mở mốc Tinh Thông hoặc modifier Nguyên Năng thay đổi).
- Ấn là nguồn sản lượng độc lập, không lấy tích sức mạnh 10 Ấn. Header có công thức dễ hiểu, giá trị sản lượng từng Ấn có thể cộng lại một cách nhất quán.
- Ấn sau tạo bậc thang sản lượng rõ ràng. Ấn đầu tiếp tục có giá trị do tốc độ, Cộng Hưởng, điều kiện Thăng Hoa, DPS và các bonus riêng.
- Mục tiêu thử nghiệm: nâng đầu 15–30 giây, Viêm khoảng 4 phút, Thăng Hoa đầu 12–15 phút, Tái Sinh 1 khoảng 18–25 phút. 10 Tái Sinh trong vòng đầu ~3–5 giờ thao tác/đợi tích lũy, Đột Phá 1 ~4–5 giờ; Hợp Nhất 10 khoảng 20 giờ theo mô hình đại diện. Đây không phải thời gian cam kết.
- Offline snapshot một lần, không mô phỏng 115.200 tick khi vắng 8h. Giữ quyết định online và offline khác nhau có chủ ý. Không có loop tự nâng, reset, combat hoặc cascade generator khi offline.

## 2. Định nghĩa canonical

Mỗi Ấn có stable ID, cờ đã mở, cấp hiện tại L (bắt đầu 1), số Thăng Hoa A (bắt đầu 0), phase trong [0,1), số chu kỳ vòng và lifetime. MaxLevel = 100 + 25A. Định nghĩa số bước nâng cấp đã mua trong vòng Tái Sinh:

```
n = (L - 1) + 99*A + 25*A*(A-1)/2
```

Không cộng biến n trong save riêng: dẫn xuất từ L/A để không đếm hai lần, dùng số nguyên có kiểm tra miền. MaxLevel và A phải là số nguyên hợp lệ. Thăng Hoa từ (A, 100+25A) → (A+1, 1) giữ nguyên n; sức mạnh không tụt, tốc độ không tụt, chỉ cấp hiển thị về 1 và phase về 0. Mọi thao tác vẫn dùng quote/revision và staging nguyên tử. Tái Sinh, Đột Phá 1–9 khởi tạo L/A/phase theo matrix cũ; giữ unlock/buff theo hợp đồng tầng tương ứng, không giữ n của Ấn reset. Hợp Nhất 10 giữ nguyên build.

### 2.1. Tham số thử nghiệm

| ID | Ấn | Chi phí mở U | Chu kỳ gốc (giây) | P0 | Giá cấp đầu C0 |
|---|---|---:|---:|---:|---:|
| blood | Huyết | 0 (mở sẵn) | 10 | 1 | 6 |
| flame | Viêm | 100 | 15 | 7,5 | 12 |
| light | Quang | 1e3 | 20 | 100 | 120 |
| nature | Mộc | 1e4 | 30 | 1.500 | 1.200 |
| frost | Băng | 1e5 | 40 | 20.000 | 12.000 |
| storm | Lôi | 1e6 | 50 | 250.000 | 120.000 |
| shadow | Nguyệt | 1e7 | 65 | 3,25e6 | 1,2e6 |
| soul | Nhật | 1e8 | 80 | 4e7 | 1,2e7 |
| time | Tuế | 1e9 | 100 | 5e8 | 1,2e8 |
| void | Hư Không | 1e10 | 120 | 6e9 | 1,2e9 |

P0 của Ấn #2–10 = U × basePeriod / 200, C0 = 0,12U. Ở thời điểm vừa mở, với K gốc ×4 và E=1, riêng Ấn mới đóng góp U/50 mỗi giây trước mọi bonus. Các số được lưu trong JSON, không suy ngược từ UI. Mở Ấn trả đúng U, phải mở Ấn trước đó, cùng gate hiện có; không giảm giá mở bởi costModifier của nâng cấp.

### 2.2. Sức mạnh, tốc độ, thu nhập

```
Power_i = P0_i × 1.085^n_i × 2^A_i × PowerBonus_i
Speed_i = (1 + 0.02*n_i) / basePeriod_i × SpeedBonus_i
Raw_i = Power_i × Speed_i
RawTotal = sum(Raw_i)                 # chỉ Ấn đã mở
K = 4 × SoulHallMultiplier × OriginEnergyMultiplier
Exponent = 1 + exponent_upgrade + resonance_exponent + talent_exponent
EssencePerSec = (RawTotal × K)^Exponent × GlobalIncomeBonus × 1.5^min(breakthroughCount,10)
```

K, Exponent và GlobalIncomeBonus là pipeline nguồn duy nhất cho cả domain và UI; không lấy giá trị format từ UI, không nhân thêm tổng Speed ở cuối. Nếu không có Ấn hợp lệ thì thu nhập = 0, không log zero. Dùng BigNumber cho Power, tổng và giá trị lớn; tính lũy thừa/modifier bằng API numeric guard hiện có hoặc helper đã test, không convert số lớn sang float. Không lưu Power như state tự tăng; nếu cần trường compatibility/hiển thị thì dẫn xuất, validator không coi Power cache là nguồn sự thật. Chỉ tính lại stat khi state/bonus thay đổi và ở snapshot đầu tick khi generator ảnh hưởng K; không tính lại toàn bộ mỗi frame.

Ví dụ Huyết (L1,A0, không bonus): Power=1, Speed=0,1, Essence/s=0,4. L2: Power=1,085, Speed=0,102, Essence/s=0,44268. Khi Thăng Hoa giữ n, Power gấp 2 và Speed không giảm trước bonus khác. Thanh tiến độ chỉ thể hiện phase chu kỳ; Tinh Hoa vẫn được credit liên tục theo tick như game hiện tại, không chờ thanh đầy để thưởng lần thứ hai.

### 2.3. Giá nâng cấp và mua số lượng

```
Cost_i(n,A) = C0_i × 1.09^n × 1.5^A × costModifier_i
CostBulk_i(k) = Cost_i(n,A) × (1.09^k - 1) / 0.09
```

Tại cùng A, k nguyên 0..MaxLevel-L. Hệ số cost chỉ áp một lần; Tinh Hoa BigNumber nên giữ độ chính xác canonical, không làm tròn UI để charge. Nếu có quy tắc rounding canonical hiện hành thì gom một lần nhất quán cho quote và debit; bulk phải tương đương mua lẻ trên giá trị canonical theo định nghĩa đã test. MAX tìm số k lớn nhất đủ tiền (binary search). Không vượt cap, không tràn n hay tạo số âm. Khi đúng cap, action là Thăng Hoa miễn phí, reset L về 1, A+1, n bất biến, giá cấp kế tăng ×1,5 chứ không nhảy về giá cấp 1. Không tự Thăng Hoa từ lệnh mua MAX.

## 3. Modifier và liên kết tính năng

Giữ ID, entitlement, chi phí Hồn Điện và thứ tự bucket của AS-012. Chỉ thay target từ gain/cycle sang PowerBonus. Một effect chỉ xuất hiện đúng một lần.

| Bucket | Core V2 |
|---|---|
| Power riêng Ấn | Hệ số Thăng Hoa gốc 2^A; Hồn Điện Sức mạnh Thăng Hoa giữ cách gate/composition hiện tại; Cộng Hưởng Huyết–Viêm ×3; nhóm Phá Diệt; Tinh Luyện +5%/rank khi đã Thăng Hoa trong vòng; Tinh Thông 0/1/3/5%; Cổ Vật gain chuyển thành Power. |
| Speed | Từ tổng n, Hồn Điện, Băng–Lôi, Linh Trận Luân Chuyển, node Thời Không đúng basePeriod, Cổ Vật speed. Gear speed chỉ dùng trong DPS. |
| K và Exponent | K gốc 4, Hồn Điện Khuếch Đại, Nguyên Năng cuối cùng (1+0,5log10(1+Energy)); Exponent gốc 1, Hồn Điện Lũy Thừa, Tuế–Hư Không, nhóm Sáng Thế; capstone đếm đúng cặp đang thực sự hiệu lực. |
| GlobalIncomeBonus | Tụ Linh +15%, Đồ mốc 1 +25%, Cổ Vật Tinh Hoa/s; nhân sau Exponent. Bonus mới 1,5^b độc lập với Đồ hiện có, không nhân trong Power, Speed hoặc K. |
| Cost | Quang–Mộc ×0,85, Đồ mốc 2 ×0,90 và modifier đã chốt. Không chi Tinh Hoa cho Ấn chưa mở ngoài giá U. |
| Reward Hồn Thạch | Nguyệt–Nhật ×4, Ngưng Hồn +20%, nhóm Hồn Sư, Đồ mốc 4 +25%; floor đúng một lần. |
| Tịnh Hóa | Giữ giá và số lần mua tier, lượng sở hữu, Nguyên Năng, slope 0,05/s, thứ tự snapshot. K chỉ đọc số dư Energy đầu tick; tiêu Energy có thể làm K giảm ở tick sau. |
| Phân Thân | Không đổi gate, price, priority/toggle và an toàn quote. Khi triển khai AS-016 dùng API quote Core V2, không gọi logic cũ; online only. |

Recheck Hồn Điện Sức mạnh Thăng Hoa với source thực tế trước sửa: không tạo multiplier thứ hai dựa trên cùng rank; nếu gate cũ chỉ bonus khi A>0 thì giữ gate. Tên effect Gain trong data/localization đổi nghĩa và mô tả, không đổi stable ID hay số thưởng đã chốt. Không retune chỉ số Cộng Hưởng/Hồn Điện/Thiên Phú/Tinh Thông trong lượt core trừ giá trị vướng mâu thuẫn được owner duyệt.

Sản lượng UI từng Ấn = EssencePerSec × Raw_i / RawTotal (zero khi khóa hoặc RawTotal=0). Như vậy tổng các giá trị canonical khớp header kể cả khi Lũy Thừa/bonus chung tồn tại; không cộng riêng K^Exponent từng Ấn. Làm tròn hiển thị có thể lệch ở chữ số cuối, không ảnh hưởng gameplay. Popup có Power, tốc độ, Tinh Hoa/s, cấp/Thăng Hoa, Tinh Thông; bỏ dòng Gain mỗi chu kỳ, đổi label Tinh Luyện thành Sức mạnh Ấn, Thăng Hoa preview Power/Speed/giá mới. Header giữ tài nguyên, ba chỉ số và bố cục/asset/padding hiện hành. No change layout unrelated.

## 4. Tái Sinh, Đột Phá, Hợp Nhất

Cổng theo TS vòng hiện tại +1, tất cả yêu cầu Ấn phải thực sự đã mở. Giữ mốc mở tính năng AS-012. **TS1 thêm Huyết Ấn Thăng Hoa ≥1** (đề xuất mới để người chơi học loop trước reset; yêu cầu duyệt). Với các mốc 'ít nhất 5' không áp thứ tự ID trong runtime; mô hình tham chiếu chỉ chọn năm Ấn đầu.

| Lần TS | Tinh Hoa tối thiểu | Yêu cầu thêm |
|---:|---:|---|
| 1 | 1e11 | 10 Ấn, Huyết TH≥1 |
| 2 | 1e15 | 10 Ấn đều TH≥1 |
| 3 | 1e17 | ≥5 Ấn TH≥2, 2 Cộng Hưởng mặc định hiệu lực |
| 4 | 1e18 | 10 Ấn đều TH≥1, Linh Trận đúng mẫu hoạt động |
| 5 | 1e20 | 10 Ấn đều TH≥2 |
| 6 | 1e24 | 10 Ấn đều TH≥2, ≥5 TH≥3 |
| 7 | 1e27 | 10 Ấn đều TH≥3 |
| 8 | 1e31 | 10 Ấn đều TH≥3, ≥5 TH≥4 |
| 9 | 1e34 | 10 Ấn đều TH≥4 |
| 10+ | 1e38 | 10 Ấn đều TH≥4, ≥5 TH≥5 |

TS11+ dùng điều kiện TS10, giữ ngân sách Thiên Phú/mốc mở. Thưởng cơ bản 1 Hồn Thạch tại T, 2 tại 10T, 3 tại 100T (thay ×1e25/×1e50 bằng tỷ lệ phù hợp thang mới). Nhân modifier Hồn Thạch rồi floor. Không giới hạn tổng thưởng sau hệ số ngoài numeric guard, không tự reset. So ngưỡng bằng BigNumber exact compare, không so float log tại ranh giới.

Đột Phá: TS vòng ≥10, Tinh Hoa ≥ B=1e40, count<10; chỉ lệnh tay. Reward Dị Chất = max(1, floor(sqrt(1 + log10(E/B)))) tại E≥B, dưới B đóng. Dùng log10(E)-40 hữu hạn và clamp sai số rất nhỏ tại ranh giới sau exact compare. Quà, ledger, reset một lần trong cùng transaction. Lần 1–9 reset lower loop theo AS-012, lần 10 Hợp Nhất giữ build; 10 Mật Ấn chỉ grant một lần; cấm Đột Phá tiếp. Bonus vĩnh viễn Tinh Hoa/s = 1,5^count (count clamped 0..10), lưu dựa trên count đã commit, không cộng riêng lần thứ hai. Mốc Đồ 1/2/3/4/5/7/10 giữ intact. Thiên Thực gate giữ nguyên.

Dị Chất thụ động sau Hợp Nhất và E≥B: 0,1 × sqrt(1 + log10(E/B)) mỗi giây, không giảm Tinh Hoa. Trước gate bằng 0. Ví dụ tại B reward Đột Phá=1, passive=0,1/s; tại 1e43 reward=2, passive=0,2/s. Remainder và integer guard như AS-012.

## 5. Online và offline

Online fixed tick 0,25s. Snapshot → credit EssencePerSec×dt → increment phase/mastery bằng floor(phase+speed×dt) (không đổi Power từng chu kỳ) → credit Dị Chất/Tịnh Hóa từ snapshot đầu tick → combat/Phân Thân online khi được triển khai và đủ gate → publish state sau commit. Khi mastery vượt mốc, PowerBonus mới ở tick sau; cả batch tick dùng đầu tick. Bảo toàn remainder, không loop từng chu kỳ, không giao dịch dựa trên giá format.

Offline cap 28.800 giây. Save timestamp và snapshot state là nguồn sự thật. Khi background/quit/autosave, ghi state và timestamp cùng giao dịch. Khi resume/load: elapsed=max(0,min(now-lastSaved,28800)); đọc state đã lưu hợp lệ, dẫn xuất đúng một snapshot rate (không persist rate trùng lặp). Chỉ đọc save Core V2 hợp lệ trong namespace V2. Save mới có timestamp bắt đầu tại thời điểm tạo; không claim thời gian từ save V1. Không cấp lại credit đã commit hoặc chạy Core V1 để tính offline.

| Hệ thống | Credit offline |
|---|---|
| Tinh Hoa | EssencePerSec(snapshot) × elapsed |
| Dị Chất | rate(snapshot) × elapsed + remainder; floor vào ví, giữ phần lẻ; nếu chưa đủ gate tại snapshot thì 0 cả khoảng |
| Tịnh Hóa | Mỗi tier chỉ dùng lượng ở snapshot ×0,05×elapsed để credit tầng dưới; Tinh Thể credit Nguyên Năng. Không cascading lượng vừa sinh trong khoảng offline. Nếu chưa mở thì 0. |
| Phase/Tinh Thông (đề xuất bảo toàn tracking) | Một phép batch/Ấn đã mở: cycles=floor(phase+Speed(snapshot)×elapsed), phase mới phần lẻ; tăng counter vòng/lifetime một lần. Nếu vượt mốc, bonus mới chỉ có hiệu lực khi resume, không hồi tố vào offline credit. |
| Nâng cấp, reset, combat, RNG, Phân Thân | Pause, không chi ví/auto claim/auto reset. |

Offline chỉ có tối đa 10 phép cập nhật phase, 4 tier, 3 ví, không chạy 115.200 tick/loop elapsed. Ghi atomically timestamp, ví, remainder, counters và phase. Timestamp mới không lùi (clock rollback → zero và giữ high-water accepted time); crash giữa claim giữ cả snapshot cũ hoặc mới; nếu ghi thất bại không phát UI reward. Đóng ứng dụng/resume nhiều lần hoặc retry không double-credit. UI popup chỉ hiện phần credit commit thành công; bổ sung thụ động Dị Chất/Nguyên Năng nếu có, không thay nút Nhận hoặc thêm X. Mục tiêu kỹ thuật: tính offline 8h không phụ thuộc thời gian vắng (O(số Ấn + số tầng)); đo Android riêng, không hứa số ms trước test. Online/offline parity chỉ yêu cầu với hàm rate cố định cùng snapshot/cap; kết quả khác live nếu modifier/chain thay đổi là đúng contract.

## 6. Save Core V2 mới (không migrate V1)

**Owner decision, 31-12-2026:** không migrate Core V1, đi thẳng vào Core V2 theo công thức mới. Core V2 bắt đầu từ trạng thái mặc định ngay khi mở lần đầu (Huyết Ấn L1/A0, Tinh Hoa 0, mọi feature/gate/counter/ví khác theo fresh-game defaults). Không quy đổi số dư, không nhập Cấp/TH/TS/Đột Phá, không tự grant quyền, quà, currency hoặc offline của save V1.

- Định danh rule và schema riêng (đề xuất schema v7 và `economy_rules = "core_v2"`), cả read/write/autosave/backup/QA fixture/reset đều dùng namespace Core V2 mới, tách real và GM. Tên chính xác theo cấu trúc SaveStore hiện tại, ví dụ `user://core_v2/real/` và `user://core_v2/qa/`. Never fall back to legacy path. Không dùng lại đường dẫn save V1 của vc13.
- Save Core V1 giữ nguyên tại đường dẫn cũ, không xóa, không ghi đè, không transform, không copy sang V2 kể cả reset, uninstall không nằm trong workflow. Nếu phát hiện legacy data có thể hiển thị ghi chú “Core V2 bắt đầu tiến trình mới; save Core V1 vẫn được giữ”. Không load/unmarshal toàn bộ legacy để làm UI nếu chỉ cần existence.
- V2 load chỉ chấp nhận đúng economy_rules/schema và snapshot hợp lệ; nếu thiếu, tạo fresh save hoặc recovery từ backup **V2 cùng namespace** tuân policy cũ. Nếu file V1 được đặt nhầm vào namespace V2, không tự migrate, không overwrite data không nhận diện được. Báo lỗi và giữ file; yêu cầu người dùng chọn reset V2 hoặc recovery an toàn. File tương lai/corrupt: xử lý như policy hiện hành, không rơi về V1.
- State V2 lưu ổn định ID/Ấn mở/Cấp/TH/phase/counter, TS/lifetime, quyền và ví, Tịnh Hóa/remainder, ledger và one-shot keys, settings theo cấu trúc hiện tại; Power derived không lưu như nguồn sự thật. Không cần chuỗi migration v0–v6 cho Core V2, không chạy các loader legacy trên save cũ. Không xóa các chức năng legacy không liên quan hay làm thay đổi APK vc13 đã phát hành.
- V2 có thể cài đè bản trước nếu cùng signing key và versionCode tăng khi owner duyệt. Bắt đầu tiến trình mới đúng chủ ý; real V1 và QA V1 vẫn ở nguyên chỗ. Không hướng dẫn gỡ app. Rollback sang build tương thích V1 dưới quy trình an toàn riêng nếu cần; không ngụ ý downgrade APK có thể cài đè.
- Kiểm thử: fresh real, fresh QA, V1 real/QA/các backup hiện diện trước cài, byte-for-byte hash trước/sau V2 load/autosave/reset, V2 save/load, V2 corrupt backup V2 recovery, V1 file bị đặt nhầm V2 path reject without write, future schema, duplicate claim, GM không đụng real, save V2 mới không nhận offline/TS/one-shot rewards V1. Không test migration hoặc quy đổi V1; kiểm isolation thay thế.

## 7. Nhịp tham chiếu (Dot, model số học độc lập)

Mô hình gồm 0, 10 Ấn mở tuần tự; công thức §2, điều kiện TH và ngưỡng §4, không GM, không dùng runtime Godot. Cứ 5/15/30 giây credit thu nhập, mở Ấn đủ tiền rồi chọn nâng theo tỷ số tăng income/giá (ưu tiên mua nếu thu hồi vốn trước ngưỡng tiếp theo, giới hạn <=500 bước mua/lượt; auto TH chỉ của mô hình để mô phỏng người chơi bấm cap). Khi gate còn thiếu TH, ưu tiên Ấn cần TH; mô hình chọn năm Ấn đầu cho gate ≥5. Không trừ phí thao tác thực tế. Soul Hall simple multiplier 1/1,5/1,5/2/2/2/2/2,5/2,5/2,5 tương ứng 10 vòng, mô hình 1 Hồn Thạch/lần để mua Khuếch Đại 1,2,4; giả định cặp/Linh Trận đạt khi cần gate, chưa mô phỏng bonus của chúng, chưa tính Tinh Luyện/Thiên Phú/Tịnh Hóa/Phân Thân/Cổ Vật hay bonus Đồ cũ. Tính bằng số thực JS dưới giới hạn model; không chứng minh invariants BigNumber.

| TS | 5s | 15s | 30s (phút mỗi vòng) |
|---:|---:|---:|---:|
| 1 | 18,5 | 20,25 | 23 |
| 2 | 15,92 | 18,75 | 22 |
| 3 | 16,75 | 20 | 24 |
| 4 | 15,08 | 19,5 | 24,5 |
| 5 | 16,67 | 22 | 28 |
| 6 | 19 | 24 | 31 |
| 7 | 19,33 | 24,25 | 31,5 |
| 8 | 19,33 | 25 | 32,5 |
| 9 | 19,33 | 25,25 | 32,5 |
| 10 | 20,58 | 26,5 | 34 |
| Tổng | 180,5 | 225,5 | 283 |

Vòng TS1 model 15s: upgrade đầu 15s; Viêm 4:00; Quang 6:45; Mộc 9:00; Băng 11:00; Lôi 12:45; Nguyệt 14:15; Nhật 15:45; Tuế 17:15; Hư Không 18:45; TH đầu 12:15; TS1 20:15.
Đột Phá vòng đầu model 15s: 225,5 phút đến TS10 + 28,25 phút ở vòng mới → 253,75 phút. Lặp với boost 1,5^b: khoảng 254 / 207 / 166 / 135 / 112 / 95 / 79 / 66 / 60 / 53 phút cho từng Đột Phá 1..10, tổng ~20,42 giờ. Giá trị chỉ dùng định hướng, không khẳng định thời gian thực; thao tác nhiều bước trong một lần là optimistic, bỏ bonus thật là conservative. AS-024 phải đo click/bulk thực và check-in thưa, không GM cho pacing.

DPS giữ khung cũ (speed_i × (1+max(0,log10(Power_i))) của 3 Ấn, bounded EssenceFactor × Gear × Relic). Model khi Đột Phá 10: DPS 3 Ấn tốt nhất khoảng 353 chưa tính Gear/Relic hoặc bonus thực, với EssenceFactor ≈2,68; H=600 cho boss 90.000 HP/120s → 750 DPS hiệu dụng (chưa kháng), có nguy cơ cao quá. **Ứng viên Huyết Vực H=300** (45.000 HP boss, cần 375 DPS hiệu dụng) để benchmark AS-021/024, chưa thay combat config trước khi test. Giữ drop/rarity/kháng/multipliers vùng đã duyệt. Quà 10 Mật Ấn đúng một lần tạo lối trang bị trước boss. Không dùng số dư Tinh Hoa làm DPS. Không đảm bảo boss qua nếu chưa đo gear/absorb/kháng.

## 8. Phạm vi triển khai, QA và approval

**AS-CORE2-C (contract):** chỉ Markdown, document branch `features/update-core-v2-contract` → `release2`; thêm file này và các pointer/supersede rõ ràng vào GDD, MVP2_AS012_CONTRACT, MVP2_THUC_TINH_DESIGN, MVP2_MASTERY_PLAN, DATA_DESIGN, ARCHITECTURE, ROADMAP/model routing; các số cũ giữ làm lịch sử baseline vc13, runtime chưa đổi. Không sửa config/code hoặc versionCode trong PR này. Docs-only local verify links/facts, required CI và exact-head merge approval.

**AS-CORE2-A (logic + save isolation, Astra High):** sau contract merged. Data/BigNumber, derived rune economy/purchase/ascension, TS, breakthrough/energy, offline snapshot credit, save V2 mới và isolation V1, safety gates. Giảm facade GameManager về policy ≤400 hoặc ghi ngoại lệ owner riêng, tách feature handler thay vì nhồi logic. Không thay art, không AS-016. Test không dùng GM ở pacing, dùng GM cho fixture tính năng.

**AS-CORE2-B (UI + QA, Sol Medium):** sync labels/post-TH preview/production row/header/offline/GM fixture, không đổi theme, padding, concept; Android import/start + focused regression + actual captures; một APK QA ký cũ sau CI, owner duyệt versionCode. Cài đè vc13 thử namespace save riêng, check full UI, 8h offline đo thời gian, gameplay fresh start. Sau đó mới làm AS-016 để không xây automation trên core cũ.

Acceptance logic tối thiểu: n tại cap và sau TH bất biến; Power×2, Speed bất biến, giá ×1,5 trước modifier; Ấn khóa contribution=0; sum và UI attribution cùng K/exponent; mỗi modifier đúng một lần; MAX/bulk vs lẻ, compare sát giá và cap; TS1–10 & gates không unlock vòng; reward edge T/10T/100T; Đột Phá B, B×1e3, lần 9→10, no replay; save V2/legacy isolation, hash V1 bất biến + future/corrupt; offline 0/âm/1s/8h/9h, no cascade, fixed snapshot no retroactive mastery, no duplicate credit, 10-Ấn budget, 8h không chạy tick loop; BigNumber >1e308; UI timer cap; save QA/real độc lập; model + Android pacing before acceptance.
**Đặt hàng rào:** mọi tham số thử (bao gồm save isolation/economy, TS1 mới, reward threshold, offline mastery credit, multiplier Đột Phá, ứng viên H) cần chỉnh khi Huy duyệt; mọi PR và APK vẫn qua gate. Không tự bắt đầu AS-CORE2-A hay gọi Codex chỉ vì đã phê duyệt định hướng.


## 9. AS-015A — Ám Điện (Huy duyệt 01-01-2027)

Ám Điện mở vĩnh viễn từ Đột Phá 2, mua bằng Dị Chất nguyên. Data `data/progression/dark_hall.json` có ID ổn định, gate, step và bảng giá từng cấp. Phân Thân theo §10.

| ID | Tên | Mỗi cấp | Giá cấp 1 / 2 / 3 (Dị Chất) | Mở |
|---|---|---|---|---|
| matter_reward | Cường Hóa Dị Chất | +1 Dị Chất cho quote Đột Phá, kể cả lần 10 | 2 / 5 / 12 | ĐP2 |
| purification_discount | Tinh Lọc | -10% giá Tịnh Hóa | 3 / 7 / 15 | ĐP2 |
| energy_yield | Dẫn Năng | +10% Nguyên Năng/giây | 5 / 12 / 30 | ĐP2 |
| convergence_yield | Hợp Nhất | +10% Dị Chất/giây sau Hợp Nhất | 5 / 12 / 30 | ĐP10 |

Mỗi item tối đa 3 cấp. Bonus cộng theo cấp, không lũy thừa. Thưởng Đột Phá = thưởng cơ sở đã làm tròn nguyên + cấp Cường Hóa, áp dụng trước guard ví, không hồi tố, không ảnh hưởng passive. Giá Tịnh Hóa = max(1, ceil(c × 1.6^n × (10-L)/10)); tính thập phân chính xác, làm tròn một lần cuối, không giảm giá các lần mua đã commit. Dẫn Năng chỉ nhân output cuối từ Tinh Thể sang Nguyên Năng, không tăng các tầng trung gian. Hợp Nhất nhân passive rate cũ với (1 + 0.1L), không thay gate hoặc tiêu Tinh Hoa. Online và offline đều đọc cấp ở snapshot đầu, không tự mua item offline và không sinh cascade. Giá/level/balance/revision từ quote live, revalidate, stage, ghi save rồi mới publish; stale, vượt trần, thiếu ví/mốc hoặc lỗi save không debit/cấp rank.

Schema 8 của Core V2 thêm dictionary `dark_hall` theo ID/rank nguyên 1..3; giá trị 0 không lưu. Load schema 7 hợp lệ (chỉ `economy_rules=core_v2`) mặc định cấp 0, không thay số dư hoặc progression, ghi v8 ở lần save tiếp theo và giữ cơ chế backup/rollback. Không chuyển đổi V1, không thay namespace. Unknown ID, rank không nguyên, vượt cap hay rank chưa đạt gate bị từ chối. Giữ cấp qua Thăng Hoa, Tái Sinh, Đột Phá 1–9 và Hợp Nhất; GM Reset QA mới xóa. GM có fixture ĐP2 và Hợp Nhất, không chạy pacing bằng fixture. Mọi sửa giá/mốc/hiệu ứng sau đây cần Huy duyệt; chưa nghiệm thu pacing thật.

## 10. AS-016 — Phân Thân

Phân Thân dùng Nguyên Năng mua quyền vĩnh viễn một lần, theo `data/progression/phantoms.json`:

| ID | Tên | Mở | Giá Nguyên Năng |
|---|---|---:|---:|
| rune | Luyện Ấn | ĐP3 | 30 |
| ascension | Thăng Hoa | ĐP3 | 100 |
| rebirth | Tái Sinh | ĐP3 | 1000 |
| soul_shop | Hồn Điện | ĐP5 | 10 |
| talent | Thiên Phú | ĐP7 | 10000 |

Mua bằng quote live, so sánh Nguyên Năng và Khuếch Đại trước/sau; tùy chọn không hiện lại cảnh báo chỉ được lưu nếu mua thành công. Quyền, bật/tắt, ưu tiên và cooldown được giữ qua các reset thấp hơn và Hợp Nhất. Luyện Ấn/Hồn Điện/Thiên Phú bật khi mua; Thăng Hoa và Tái Sinh mặc định tắt. Tái Sinh cần ngưỡng thưởng Hồn Thạch nguyên dương được người chơi xác nhận; không tự Đột Phá. Hồn Điện ưu tiên nhóm đã chọn rồi thứ tự chuẩn, Thiên Phú ưu tiên nhánh đã chọn rồi các nhánh còn lại, chỉ mua node hợp lệ khi Thiên Phú đã mở (§11.4). Luyện Ấn ưu tiên mở Ấn còn khóa hợp lệ và đủ Tinh Hoa theo thứ tự chuẩn. Sau đó, trong các Ấn đã mở, ưu tiên nâng Ấn có bậc Thăng Hoa thấp nhất, rồi cấp thấp nhất, rồi vị trí đầu trong `rune_ids()`. Bỏ qua Ấn chạm trần cấp, không mua được theo chế độ hiện hành hoặc có quote lỗi số, không dành Tinh Hoa để chờ. Thăng Hoa chọn Ấn đủ điều kiện có bậc thấp nhất, nếu bằng bậc thì theo thứ tự `rune_ids()`.

Online xử lý sau mỗi tick 0,25 giây theo thứ tự Hồn Điện → Thiên Phú → Luyện Ấn → Thăng Hoa → Tái Sinh, đọc lại trạng thái sau từng thao tác. Mỗi loại tối đa một hành động thành công/giây; cooldown 4 tick chỉ bắt đầu khi giao dịch được ghi thành công. Tối đa một reset mỗi tick; nếu Thăng Hoa chặn Tái Sinh đang đủ điều kiện thì giữ ưu tiên Tái Sinh tick tiếp theo nếu còn hợp lệ. Stage trên state tách biệt, ghi save batch rồi publish; khi lỗi save không cấp quyền, không debit, không consume cooldown cho hành động chưa commit. Không chạy automation/cooldown hoặc auto-reset khi tính offline snapshot.

Schema 9 Core V2 lưu quyền, toggles, cooldown, ngưỡng, ưu tiên, cảnh báo và ưu tiên reset đang chờ. Chỉ load schema 7/8 hợp lệ `economy_rules=core_v2` làm mặc định Phân Thân trống; giữ Ám Điện v8, không sửa V1 hoặc namespace save. GM fixture ĐP3/7 phục vụ kiểm thử tính năng, pacing vẫn chạy tự nhiên. Giá/mốc và cân bằng chưa nghiệm thu trên thiết bị.

## 11. Cân bằng 1.0 (Huy duyệt 01-01-2027)

Giữ nguyên tính năng và lối chơi. Số liệu nằm trong `data/`, bảng dưới chỉ ghi phần khác với §2–§6.

### 11.1. Ấn và công thức nền

Giá một cấp = C0 × 1.105^n × 1.5^A × giảm giá. K gốc 7. Power growth 1.085, tốc độ 0.02 mỗi cấp, chu kỳ gốc giữ nguyên.

| ID | Giá mở | Giá cấp đầu | Power gốc |
|---|---:|---:|---:|
| blood | 0 | 6 | 1 |
| flame | 60 | 7 | 7.5 |
| light | 700 | 85 | 110 |
| nature | 1e4 | 1200 | 1800 |
| frost | 1e5 | 1.2e4 | 2.7e4 |
| storm | 1e6 | 1.2e5 | 3.6e5 |
| shadow | 1e7 | 1.2e6 | 5.2e6 |
| soul | 1e8 | 1.2e7 | 7e7 |
| time | 1e9 | 1.2e8 | 9.7e8 |
| void | 1e10 | 1.2e9 | 1.3e10 |

**Giới hạn Thăng Hoa:** bậc tối đa = min(7, 4 + floor(số Đột Phá / 3)). Ấn ở bậc tối đa vẫn nâng cấp tới 100 + 25A rồi dừng, lệnh Thăng Hoa trả `ASCENSION_CAP`. Save cũ có bậc cao hơn thì giữ bậc đó, không Thăng Hoa thêm.

### 11.2. Tái Sinh

| TS | Tinh Hoa T | Điều kiện Thăng Hoa | Điều kiện riêng | Hồn Thạch gốc |
|---:|---:|---|---|---:|
| 1 | 1e12 | không | Huyết bậc 1 | 3 |
| 2 | 1e20 | 10 Ấn bậc 1 | | 3 |
| 3 | 1e21 | 5 Ấn bậc 2 | 2 cặp mặc định | 4 |
| 4 | 1e23 | 10 Ấn bậc 1, 5 Ấn bậc 2 | Linh Trận | 5 |
| 5 | 1e24 | 10 Ấn bậc 1, 8 Ấn bậc 2 | | 6 |
| 6 | 1e25 | 10 Ấn bậc 2 | | 8 |
| 7 | 1e26 | 10 Ấn bậc 2, 5 Ấn bậc 3 | | 11 |
| 8 | 1e27 | 10 Ấn bậc 2, 8 Ấn bậc 3 | | 14 |
| 9 | 1e28 | 10 Ấn bậc 3 | | 18 |
| 10+ | 1e29 | 10 Ấn bậc 3, 5 Ấn bậc 4 | | 22 |

Mọi T nhân 100^(số Đột Phá đã có), kể cả sau Hợp Nhất. Hồn Thạch = floor(gốc × hệ số chờ × Hồn Sư × Đồ Trận mốc 4). Hệ số chờ là 1 tại T, 1.5 tại 10T, 2 tại 100T. Cộng 1e-9 trước floor để sai số float không làm mất 1 Hồn Thạch (ví dụ 6 × 2 × 1.4 × 1.25 = 21).

### 11.3. Hồn Điện, Tổ Hợp, Linh Trận, Tinh Luyện

- Giá cấp L: Khuếch Đại 1 × 2^L (+0.5), Lũy Thừa 8 × 3^L (+0.01, tối đa 20), Tốc Độ 2 × 2^L (+0.2), Sức Mạnh Thăng Hoa 2 × 2^L (+0.3).
- Huyết–Viêm Power ×4. Quang–Mộc giá ×0.7. Băng–Lôi Speed ×5. **Nguyệt–Nhật Power ×6, không còn nhân Hồn Thạch.** Tuế–Hư Không số mũ +0.01. Giá và mốc mở giữ nguyên.
- Tụ Linh thu nhập +20%, giá 0. Luân Chuyển Speed +35%, giá 6. **Ngưng Hồn số mũ +0.008, giá 14, không còn thưởng Hồn Thạch.**
- Tinh Luyện +10% mỗi bậc.

### 11.4. Thiên Phú và Tinh Thông

- Thiên Phú và Tinh Thông được **giữ qua Đột Phá** và có hiệu lực khi TS vòng ≥ 10 hoặc đã Đột Phá ít nhất một lần.
- Điểm = min(12, 3 + số Đột Phá + floor(max(0, TS − 10) / 5)). Đột Phá đưa TS về 0 nên điểm từ Tái Sinh phụ trội mất đi. Nếu số nút vượt số điểm mới thì bỏ các nút học sau cùng, không bao giờ hỏng thứ tự tiên quyết.
- Phá Diệt .15/.20/.25/.25, Thời Không .10/.15/.20/.25, Hồn Sư .15/.25/.35/.25, Sáng Thế .002/.003/.004/.002.
- Tinh Thông 500 / 5000 / 50000 chu kỳ cho +5% / +10% / +20% Power. ID mốc giữ nguyên (`cycles_100`, `cycles_10k`, `cycles_1m`).

### 11.5. Dị Điểm và Tịnh Hóa

- Mốc Đột Phá B = 1e38 × 100^(số Đột Phá đã có), cần TS vòng ≥ 10.
- Dị Chất = (2 + số Đột Phá đã có) × floor(sqrt(1 + log10(E/B))) + cấp Cường Hóa Dị Chất (§9).
- Dị Chất thụ động sau Hợp Nhất dùng mốc nền 1e38, không nhân 100.
- Giá đầu của Tinh Giới, Tinh Vân, Tinh Cầu và Tinh Thể lần lượt là 10, 5, 2 và 1 Dị Chất. Giá tăng ×1,6 mỗi lần mua. Hệ số Khuếch Đại từ Nguyên Năng giữ nguyên ở 0,5.
- Huy duyệt phương án B (TH-B2) ngày 02-01-2027. Mỗi đơn vị Tinh Giới sinh 0,004 Tinh Vân/giây, mỗi Tinh Vân sinh 0,003 Tinh Cầu/giây, mỗi Tinh Cầu sinh 0,002 Tinh Thể/giây và mỗi Tinh Thể sinh 0,001 Nguyên Năng/giây. Dẫn Năng chỉ nhân sản lượng Nguyên Năng (§9).
- Mỗi tick dùng số dư đầu tick. Lần đầu tải save V2 cũ giữ nguyên số dư và áp dụng các hệ số mới cho thời gian vắng mặt theo §5 (tối đa 8 giờ). Cả khoảng chỉ dùng lượng đã lưu, không dồn tầng hay cộng bù cho thời gian đã quyết toán.

### 11.6. Save

Không đổi schema. Save đang chơi giữ Hồn Thạch, cặp, trận và bậc Ấn đã có, vòng đang dở dùng mốc mới. Khi load, Tinh Thông lấy theo `mastery_lifetime`, nên chu kỳ bị xóa ở các lần Đột Phá trước được trả lại. Thiên Phú đã mất ở Đột Phá trước không tự khôi phục, nhưng điểm mở lại ngay.

### 11.7. Dữ liệu chỉ đọc cho UI

- `rune_actions[id]`: `rank_cap`, `rank_limit` (giới hạn cuối), `next_rank_stage` (tổng số Đột Phá cần để tăng giới hạn, 0 nếu hết), `rank_maxed`.
- `RebirthQuote`: `base_reward` và `bands` (`factor`, `essence`, `reached`, tăng dần) luôn có, kể cả khi chưa đủ điều kiện. `band_factor` và `reward` chỉ có nghĩa khi `ok`.
- `BreakthroughQuote.talents_lost`: ID các nút Thiên Phú sẽ bị bỏ nếu Đột Phá ngay, theo đúng luật giữ nút ở §11.4. Rỗng nếu giữ đủ.
- `BreakthroughQuote.now` và `.after`: giá trị ở số Đột Phá hiện tại và sau một lần nữa, có cả khi chưa đủ điều kiện. `after` rỗng sau Hợp Nhất. Mỗi dict gồm:
  - `income_factor`: tổng hệ số thu nhập vĩnh viễn từ Đột Phá, gồm 1,5 mỗi lần và mốc Đồ 1 (×1,25).
  - `matter_factor`: hệ số Dị Chất (2 + số Đột Phá). 0 khi không còn Đột Phá nào nữa.
  - `threshold`: mốc Tinh Hoa của lần Đột Phá tiếp theo. Rỗng khi không còn.
  - `rebirth_threshold`: mốc Tinh Hoa của Tái Sinh lần 1.
  - `rank_cap`: giới hạn Thăng Hoa.
- `BreakthroughQuote.gate_growth` (100) và `.income_growth` (1,5): mức nhân mỗi lần Đột Phá.

### 11.8. Giới hạn kiểm chứng

Mô phỏng chỉ tính online: thong thả khoảng 19,9 giờ, tối ưu 15 giây khoảng 10,7 giờ đến Hợp Nhất. Chưa tính offline và hiệu ứng tự động của Phân Thân, chưa chơi trên máy thật. Mô phỏng này dùng hệ số cũ 0,001/giây ở cả bốn tầng, trước TH-B2. Trong mô phỏng đó (chưa trừ tiền mua), Nguyên Năng cuối mỗi vòng Đột Phá 2–10 là khoảng 33, 129, 289, 548, 1109, 2219, 4127, 7877 và 15869; vì vậy quyền Thiên Phú giá 10000 chỉ mua được ở vòng cuối dù mở từ ĐP7. Ám Điện mới được ước lượng bằng cách cộng thêm 1–2 Dị Chất mỗi Đột Phá, tổng thời gian đổi dưới 0,4 giờ.
