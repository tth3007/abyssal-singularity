> **LEGACY V2 — PENDING FOR V3.** Historical V2 reference only; not an active V3 requirement. V2 completion statuses below are historical and unchanged. No gameplay, UI scene or workflow is carried into V3 unless separately approved.

# Abyssal Singularity — Game Idea

This is the original vision, not the final MVP2 implementation contract. For MVP2 use `MVP2_DESIGN.md`, `MVP2_THUC_TINH_DESIGN.md` and `ROADMAP.md`; `MVP2_RESOURCE_PROPOSAL.md` supplies candidate AS-012 values only. Approved Cổ Phù, per-artifact fragments/pity and reset rules override earlier draft terminology/mechanics.

## 1. Tổng quan
- Thể loại: Idle / Incremental / Strategy, lấy cảm hứng từ [Revolution Idle](https://revolutionidle.wiki.gg/wiki/Revolution).
- Chủ đề: Dark Cosmic Fantasy. Người chơi là thực thể cổ đại khai thác năng lượng Rune, thao túng thời gian và tái tạo vũ trụ.
- Công nghệ: Godot 4.x, GDScript; Android ưu tiên, có thể mở rộng PC/Web.
- Single-player, offline, màn hình dọc 9:16; mục tiêu dài hạn 100–300 giờ nội dung.
- Trọng tâm: tăng trưởng cấp số nhân, reset nhiều tầng, cộng hưởng và tự động hóa; hạn chế asset và animation phức tạp.

## 2. Core gameplay
Rune tự vận hành theo chu kỳ, tăng Power và sản xuất Essence. Dùng Essence nâng cấp Rune, mở khóa Rune mới, Ascension và Rebirth để tăng tốc tiến trình.

Tên hiển thị EN/VI theo V11; ID dữ liệu/save bất biến theo GDD và `LOCALIZATION.md`. Đổi tên hiển thị không đổi ID hoặc gameplay.

| Stable ID | English | Tiếng Việt | Màu | Giá mở khóa (Essence) | Chu kỳ cơ bản |
|---|---|---|---|---:|---:|
| `blood` | Blood Rune | Huyết Ấn | Đỏ | 0 | 10 giây |
| `flame` | Flame Rune | Viêm Ấn | Cam | 100 | 15 giây |
| `light` | Light Rune | Quang Ấn | Vàng | 1e3 | 20 giây |
| `nature` | Nature Rune | Mộc Ấn | Xanh lá | 1e5 | 30 giây |
| `frost` | Frost Rune | Băng Ấn | Xanh băng | 1e8 | 40 giây |
| `storm` | Storm Rune | Lôi Ấn | Xanh dương | 1e12 | 50 giây |
| `shadow` | Moon Rune | Nguyệt Ấn | Tím | 1e18 | 65 giây |
| `soul` | Sun Rune | Nhật Ấn | Hồng tím | 1e25 | 80 giây |
| `time` | Age Rune | Tuế Ấn | Bạc | 1e40 | 100 giây |
| `void` | Void Rune | Hư Không Ấn | Trắng đen | 1e60 | 120 giây |

Thuộc tính Rune: Level, Speed, Power, Power Gain, Ascension, Resonance, Mastery.

Công thức sản xuất dự kiến:
`Essence/s = (Product(UnlockedRune.Power) * GlobalMultiplier)^Exponent * TotalSpeed`

V15 kéo dài chu kỳ để dễ đọc nhịp từng Ấn. Hệ số cơ bản 4 và gain cơ bản `"0.0036"` bù thời gian chờ, với tăng giá 1.095. Xem [đo nhịp V14 và V15](MVP1_QA.md#mvp1-v15--cân-bằng-b).

Hỗ trợ Buy x1/x10/x100/MAX, milestone và achievement. Các công thức và thông số trong tài liệu là giả thuyết thiết kế, cần chốt contract và giá trị ban đầu, kiểm khả thi/an toàn hẹp, sau đó đo và tune ở mốc QA/balance trong ROADMAP.md.

## 3. Progression và reset
| Tầng | Cơ chế chính |
|---|---|
| 1. Awakening | Rune, Essence, Upgrade, Milestone |
| 2. Ascension | Reset level từng Rune, tăng Power Gain và giới hạn level |
| 3. Rebirth | Reset tiến trình cơ bản, nhận Soul Shards để nâng multiplier, exponent, speed |
| 4. Transcendence | Talent Tree, specialization, respec |
| 5. Singularity | Dark Matter, Tinh Hạch nhiều tầng, Phân Thân |
| 6. Eclipse | Dimension, Challenge, Relic, Abyss Boss |
| 7. Genesis | Nhiều vũ trụ, quy luật vật lý riêng, hợp nhất vũ trụ, endgame |

- Ascension ví dụ: Level 100 → 1, Max Level 100 → 125, Power Gain 0.1 → 1.5.
- Rebirth dự kiến mở ở 1e12 Essence: `SoulShards = floor((Essence / 1e12)^0.15)`.
- Singularity mở màn sau 10 Tái Sinh, reset khi đủ 1e300 Essence. Tinh Hạch IV → III → II → I → Năng Lượng → Khuếch Đại; hệ số theo số Năng Lượng khả dụng.
- Cần Reset Matrix quy định rõ dữ liệu mất/giữ ở từng tầng.

## 4. Cơ chế tạo bản sắc
### Rune Resonance
Giới hạn số kết nối giữa Rune, buộc người chơi lựa chọn build:
- Blood + Flame: Power Gain x3.
- Frost + Storm: Speed x2.
- Moon + Sun (Nguyệt Ấn + Nhật Ấn; stable pair ID `shadow_soul`) tăng Hồn Thạch ×4.
- Age + Void (Tuế Ấn + Hư Không Ấn; stable pair ID `time_void`) tăng Exponent thêm 0,03.
- Light + Nature: giảm Upgrade Cost 15%.

### Talent Tree
- Destruction: Power Gain và Essence.
- Chronomancer: tốc độ game và Rune.
- Necromancer: Soul Shards và Ascension.
- Architect: Resonance và Exponent.

### Mastery, Boss và Challenge
- Mastery tích lũy qua chu kỳ, giữ lại qua một số reset; mở passive, cosmetic và resonance.
- Abyss Boss: Rune gây sát thương theo chu kỳ; boss có HP lớn, kháng nguyên tố và thưởng Relic. Không cần combat RPG phức tạp.
- Challenge nhiều cấp: Frozen Time (giảm speed), Broken Rune (cấm Ascension), Silent Void (chỉ Blood), Endless Night (cấm Rebirth), Collapse (tăng giá), Chaos (kết hợp giới hạn). Thưởng bonus vĩnh viễn.

### Phân Thân (Echo)
Mở sau 3 Dị Điểm, trả Năng Lượng để triệu hồi một lần từng kỹ năng Tụ Ấn (chế độ mua chung), Thăng Hoa (đạt cap), Tái Sinh (ngưỡng Hồn Thạch). Bật/tắt độc lập, giá trị và thứ tự/cooldown chốt trong AS-012. Không rule builder, auto Talent hay auto Dị Điểm trong MVP2.

## 5. UI/UX
- Dark Fantasy tối giản: nền đen tím, viền đồng cổ, Rune phát sáng theo nguyên tố.
- Header: Essence, Essence/s, Global Multiplier, Exponent, Speed.
- Trung tâm: ma trận vòng Rune đồng tâm xoay quanh Void Core.
- Danh sách Rune compact: icon, level, power, progress, nút Buy/Ascend.
- Nút Rebirth hiển thị phần thưởng dự kiến.
- Bottom navigation: Runes, Talent, Abyss, Relics, Auto; mở khóa theo progression.
- Dùng Godot Control, SVG, shader và particle; tách animation khỏi simulation.

## 6. Kiến trúc kỹ thuật
```text
assets/                 # icons, shaders, fonts, audio
scenes/                 # main, shared UI
scripts/
  core/                 # bootstrap, manager facade, runtime, clock, state, events
  shared/               # BigNumber, contracts, utils
  infrastructure/       # config, persistence, visual resources
  features/             # feature-owned models, systems, calculators, UI
data/                   # gameplay JSON
resources/              # TRES visuals/theme/audio
tools/                  # simulation, validation, quality
tests/                  # formula, reset, offline, automation
```

- BigNumber ngay từ đầu, hỗ trợ giá trị vượt 1e308; cân nhắc dạng mantissa/exponent và mở rộng khi cần.
- Tách domain/game logic khỏi UI; simulation tick độc lập render FPS.
- Batch calculation thay vì loop từng vòng Rune; kiểm tra tính nhất quán giữa online và offline.
- Data-driven balancing qua JSON; save local có version, migration và backup.
- Reset Policy và bộ điều phối Phân Thân độc lập; unit test công thức, reset, offline gain.

## 7. MVP và roadmap
MVP: 10 Rune, Upgrade, Ascension, Rebirth/Soul Shards, Resonance, Save/Load, Offline Progress và màn hình chính hoàn chỉnh.

| Phase | Thời gian dự kiến | Nội dung |
|---|---|---|
| 1 | Tuần 1–2 | BigNumber, game loop, Rune, save, offline |
| 2 | Tuần 3–4 | UI, Ascension, Rebirth, Milestone |
| 3 | Tuần 5–7 | Talent, Resonance, Singularity, Tinh Hạch |
| 4 | Tuần 8–9 | Phân Thân |
| 5 | Tuần 10–13 | Eclipse, Boss, Relic, Challenge |
| 6 | Tuần 14–16 | Balancing, QA, Android build, polish |

Roadmap chỉ là ước lượng cho solo developer có AI hỗ trợ; Genesis và cân bằng dài hạn nằm ngoài phạm vi bản đầu.

## 8. Monetization
Free-to-play, hạn chế pay-to-win. Ưu tiên skin Rune, theme, hiệu ứng cosmetic, supporter pack, remove ads và rewarded ads tùy chọn. Không khóa Phân Thân cơ bản sau paywall. Giá tham khảo: cosmetic $0.99–4.99, remove ads $2.99, supporter pack $4.99.

## 9. Nguyên tắc triển khai
- Giữ cảm giác tăng trưởng và mở khóa liên tục của incremental game, nhưng xây dựng công thức, hình ảnh và hệ thống riêng.
- Ưu tiên core gameplay, kiểm an toàn hợp đồng trước code; đo/tune vertical slice và cân bằng toàn MVP theo ROADMAP.md trước khi mở rộng nội dung.
- Tài liệu này là concept, không phải GDD hoàn chỉnh. Bước tiếp theo: đặc tả công thức, progression, reset matrix, data schema và acceptance tests cho từng module.

## Data convention (DATA_DESIGN.md)
JSON for gameplay/economy/save; TRES for visual/theme/audio; TSCN for scenes; typed GDScript for logic. See DATA_DESIGN.md for implementation contract.

## Modular convention (MODULAR_ARCHITECTURE.md, CODE_QUALITY.md)
Use Hybrid Feature-based Architecture; main.gd stays thin, GameManager delegates, new responsibilities get feature-owned scripts. See MODULAR_ARCHITECTURE.md and CODE_QUALITY.md.
