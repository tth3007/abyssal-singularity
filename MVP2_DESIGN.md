# Vực Thẳm Vô Tận — MVP2 Design Backlog

**Abyssal Singularity | Bản thiết kế V2 đã chốt nội dung | 2026-12-28**

Tài liệu ghi lại các ý tưởng hậu MVP1 để chuẩn bị review AS-012+. Không phải lệnh triển khai, không thay đổi GDD, ROADMAP, công thức, save schema hoặc scope AS-006–AS-011. MVP1 phải hoàn tất và được playtest trước. Các mốc/công thức đã có lấy từ GDD; mọi thông số mới bên dưới chỉ là đề xuất để cân bằng và duyệt sau.

## 1. Cây mở khóa dự kiến

```text
MVP1: Thức Tỉnh → Thăng Hoa → Tái Sinh
│  └─ 10 Ấn, Hồn Thạch, Cộng Hưởng, Tinh Thông, Save/Offline
│
MVP2 (sau MVP1)
├─ SIÊU VIỆT — 10 lần Tái Sinh
│  └─ Thiên Phú: chọn lối build, không reset khi mở khóa
├─ ĐIỂM KỲ DỊ — 1e300 Tinh Hoa
│  ├─ Vật Chất Tối
│  ├─ Lõi Vực Thẳm IV → III → II → I → Năng Lượng
│  └─ Tự Động hóa
└─ THIÊN THỰC — 10 lần Điểm Kỳ Dị
   ├─ Thám Hiểm Vực Thẳm
   │  ├─ Quái thường → Quái tinh anh → Tiểu Thủ Lĩnh → Thủ Lĩnh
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

## 2. Thám Hiểm Vực Thẳm (Abyss Expedition)

**Hướng đã thống nhất:** đi cảnh và đánh Thủ Lĩnh theo hình thức viễn chinh tự động, không biến game incremental thành action RPG.

- Khi mở Thiên Thực, người chơi chọn khu vực đang mở và bắt đầu viễn chinh.
- Mỗi khu gồm các cảnh nối tiếp: quái thường, quái tinh anh, tiểu thủ lĩnh, thủ lĩnh vùng. Vượt qua cảnh thường mới mở cảnh tiếp theo; khi đến cửa Thủ Lĩnh (kể cả Tiểu Thủ Lĩnh), người chơi có thể tiếp tục farm cảnh trước hoặc chủ động chọn thách đấu. Chiến đấu vẫn diễn ra tự động khi đã bắt đầu.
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

Ví dụ: đã vượt cảnh 3, thua Thủ Lĩnh ở cảnh 4 → trở lại cảnh 3 và tự farm liên tục. Người chơi tự quyết định lúc thách đấu Thủ Lĩnh lần nữa. Nếu thua cảnh 3, tương tự lùi về cảnh 2. Mỗi lượt farm chỉ thưởng Vàng cho quái đã hạ hợp lệ; không lặp lại thưởng mở vùng/Di Vật lần đầu.
- Vertical slice đầu tiên: một vùng, một chuỗi cảnh, một Thủ Lĩnh và một số Di Vật; ưu tiên trải nghiệm đầy đủ trước khi mở rộng nội dung.

## 3. Tài nguyên

| Tài nguyên | Nguồn chính | Công dụng |
|---|---|---|
| Tinh Hoa (Essence) | Chu kỳ Ấn | Nâng cấp/mở Ấn |
| Hồn Thạch (Soul Stones) | Tái Sinh | Nâng cấp vĩnh viễn trong Tiệm Linh Hồn |
| Vật Chất Tối (Dark Matter) | Điểm Kỳ Dị | Lõi Vực Thẳm và hệ thống tương ứng |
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

### Hiến Tế: chi tiết đề xuất

- Điều kiện: sở hữu Di Vật, cấp hiện tại = cấp tối đa; không hiến tế liên tiếp khi chưa nâng lại tới cap.
- Hiển thị trước khi xác nhận: cấp cũ/mới, hiệu ứng cấp bị giảm, % vĩnh viễn cũ/mới.
- Tăng bộ đếm hiến tế và bonus vĩnh viễn đúng một lần trong cùng giao dịch với reset cấp. Không reset game, Ấn, Vàng hay tài nguyên khác.
- Đề xuất cộng dồn theo một lớp multiplier riêng, không tự nhân lũy tiến giữa từng hiến tế. Ví dụ mỗi lần +5 điểm phần trăm: 1 lần = +5%, 10 lần = +50%, hệ số 1.5. **5% là ví dụ minh họa, chưa phải balance cuối.**
- Đề xuất giữ điểm thưởng hiến tế, quyền sở hữu, cấp Di Vật, Vàng và mốc khu vực qua Tái Sinh/Điểm Kỳ Dị; chính sách reset Thiên Thực/Khai Nguyên và reset matrix cần phê duyệt trước code.
- Hiệu ứng Di Vật thường có thể tăng damage, GainPerCycle, Speed hoặc reward; phân biệt rõ effect cấp hiện tại và bonus hiến tế vĩnh viễn. Vị trí chính xác của bonus trong công thức sức mạnh chiến đấu/income phải được phê duyệt để tránh đếm đôi vào exponential growth.
- Cần cân bằng giá mua, cấp tối đa, giá tăng cấp, độ khó và phần thưởng Thủ Lĩnh, tốc độ farm Vàng, bonus/chi phí theo số lần hiến tế. Không hardcode giá trị thử nghiệm vào gameplay.

### Ví dụ nội dung (chưa duyệt)

| Khu vực | Thủ Lĩnh | Di Vật đặc trưng |
|---|---|---|
| Huyết Ngục | Huyết Vương | Huyết Tâm |
| Hàn Vực | Băng Ma | Băng Tinh |
| Vực Hư Không | Hư Không Chi Chủ | Hư Vô Chi Nhãn |

Tên, hình ảnh, nguyên tố và số lượng vùng là đề xuất, không phải danh sách asset bắt buộc.

## 5. UI và thuật ngữ

Footer MVP2 gồm tối đa năm icon theo thứ tự Ấn, Cộng Hưởng, Vực Thẳm, Tiệm Linh Hồn, Cài đặt. Thám Hiểm, Thủ Lĩnh, Di Vật và Lõi Vực Thẳm thuộc Vực Thẳm.

- Mục Thám Hiểm: chọn vùng, tiến trình cảnh, HP mục tiêu, damage, đội hình Ấn, phần thưởng Vàng. Hiển thị rõ cảnh đang farm, cảnh bị chặn và trạng thái farm lặp lại. Nút **Thử lại cảnh** / **Thách đấu Thủ Lĩnh** để người chơi chủ động tiến lên; cho phép tiếp tục farm mà không tự retry.
- Mục Di Vật: cửa hàng và danh sách sở hữu, cấp/cap, giá Vàng, nâng cấp, xác nhận Hiến Tế, tổng % vĩnh viễn.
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

## 6. Backlog triển khai đề xuất (chưa gán AS ID)

| Thứ tự | Hạng mục | Điều kiện hoàn thành |
|---|---|---|
| 0 | Review sau MVP1 | Playtest MVP1; chốt GDD, công thức, reset matrix, schema và tiêu chí QA |
| 1 | Siêu Việt | Gate, Thiên Phú, giới hạn điểm, respec |
| 2 | Điểm Kỳ Dị + Lõi Vực Thẳm | Reward/reset đúng, sản xuất theo tick, economy ổn định |
| 3 | Tự Động | Priority, cooldown, không reset vô hạn, trạng thái hợp lệ |
| 4 | Thiên Thực + Thám Hiểm | Gate, battle state, cảnh, Thủ Lĩnh first-clear, lùi cảnh + farm lặp, chủ động retry, một vùng playable |
| 5 | Gold economy | Chỉ phát thưởng cho kill hợp lệ; mua/nâng cấp không âm số dư |
| 6 | Di Vật + Hiến Tế | Sở hữu, cap, giao dịch atomic, bonus vĩnh viễn, preview, save/load |
| 7 | UI/QA/Balance | Android portrait, game loop chiến đấu ↔ tăng trưởng Ấn; thêm vùng sau playtest |
| Sau vertical slice | Thử Thách / Chiều Không Gian | Thiết kế và duyệt riêng, không chặn vertical slice |

AS-012+ vẫn phải review và phân rã task chính thức trong ROADMAP.md khi bắt đầu. Không tự đánh dấu hoàn thành hoặc bump phiên bản.

## 7. Kiến trúc, dữ liệu và kiểm thử cần chuẩn bị

- Feature-owned modules đề xuất: expedition/combat, gold economy, relics/sacrifice. GameManager chỉ điều phối; UI không sửa state trực tiếp; luồng sự kiện sau commit; tránh phụ thuộc vòng. Duyệt các thay đổi contract trước khi code.
- JSON cấu hình gameplay cho region/stage/enemy/reward/relic, stable ID, tham chiếu được validate và cache typed ở startup; TRES cho icon/visual/audio. Không lưu dữ liệu gameplay vào TRES.
- Save state cần có gold, khu vực/cảnh đã mở, ledger first-clear, sở hữu/cấp/số lần hiến tế Di Vật, trạng thái viễn chinh nếu resume được duyệt (cảnh farm hiện tại, cảnh bị chặn, trạng thái chờ người chơi retry; không tự retry do load). Migration có default an toàn cho save MVP1; dùng BigNumber string m/e; version, backup và recovery theo AS-006.
- Online theo fixed tick; không nhân thưởng từ event trùng, reload hoặc claim nhiều lần. Cần quyết định rõ trước khi thêm offline combat: có chạy viễn chinh khi offline không, cap, resume, thất bại và reward parity. MVP1 offline contract giữ nguyên.
- Tests: gate, chuyển cảnh, first-clear chỉ một lần, thua cảnh/thủ lĩnh lùi đúng cảnh farm hợp lệ; farm lặp không tự retry, chỉ tiến khi người chơi chủ động thử lại; cảnh đầu thất bại không sinh Vàng ảo; reward không trùng, chi phí đúng ranh giới, MaxLevel, hiến tế sai điều kiện, reset cấp + thưởng atomic, không đếm đôi bonus, persist qua save/load và reset, số lớn, deterministic tick, offline (nếu được duyệt), Android UI.
- Tuân thủ AGENTS.md, GDD.md, ROADMAP.md, DATA_DESIGN.md, MODULAR_ARCHITECTURE.md, CODE_QUALITY.md, MODEL_ROUTING.md và GIT_WORKFLOW.md. Feature dùng Sol mức phù hợp, critical economy/reset/migration review theo routing. Không tự mở Codex task cho tài liệu này. Mỗi PR cần CI pass và Huy duyệt đúng head SHA trước merge.

## 8. Các quyết định cần chốt trước khi code

- Damage/HP/nguyên tố và chiến đấu lấy snapshot hay cập nhật live; phạm vi đội hình, tiêu chí thất bại (HP/thời hạn); cơ chế lùi cảnh, farm lặp và retry thủ công đã thống nhất.
- Cách phát thưởng Thủ Lĩnh first-clear, nguồn và mức Vàng, danh sách Di Vật, giá, cap, curve nâng cấp/hiến tế.
- Bonus hiến tế áp vào chỉ số nào, stacking/cap/diminishing returns; reset matrix của các tầng sau, dữ liệu và offline.
- Số cảnh/vùng, hướng art, UX và nội dung vertical slice.
- Sau review, cập nhật GDD/ROADMAP/LOCALIZATION và các contract liên quan bằng PR riêng, rồi mới triển khai.
