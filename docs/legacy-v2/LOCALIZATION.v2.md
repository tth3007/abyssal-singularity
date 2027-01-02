> **LEGACY V2 — PENDING FOR V3.** Historical V2 reference only; not an active V3 requirement. V2 completion statuses below are historical and unchanged. No gameplay, UI scene or workflow is carried into V3 unless separately approved.

# Localization — Abyssal Singularity / Vực Thẳm Vô Tận

Status: v0.1 glossary and UI implementation contract. English and Vietnamese (en, vi). Scope: presentation only. GDD.md remains authoritative for gameplay; UI_DESIGN.md for layouts; DATA_DESIGN.md for schemas. Do not implement later-phase gameplay just to add translations.

## 1. Brand and tone

| Stable key | English (en) | Vietnamese (vi) |
|---|---|---|
| game.title | Abyssal Singularity | Vực Thẳm Vô Tận |
| generator.name | Purification core | Hạch Tịnh Hóa |

The Vietnamese title is a localized brand, not a literal translation. Use it for the in-game title in Vietnamese. Generator tiers I–IV use Crystal / Tinh Thể; Star Orb / Tinh Cầu; Nebula / Tinh Vân; Star Realm / Tinh Giới. Preserve stable tiers, technical IDs and existing asset filenames. Do not use the former Lõi Vực Thẳm display label. Do not use the previous working translations “Điểm Kỳ Dị Vực Thẳm” (game title) or “Bộ Sinh” (Generator).

Tone: Hán Việt for lore, celestial artifacts, abilities and progression; clear everyday Vietnamese for controls, explanations and accessibility. Use consistent labels, short buttons, and normal Vietnamese sentence case for descriptions; preserve the approved proper names and glossary capitalization. Avoid literal or invented jargon where a familiar Vietnamese term exists.

## 2. Core vocabulary

| Stable key | English | Vietnamese |
|---|---|---|
| rune.name | Rune | Ấn |
| currency.essence | Essence | Tinh Hoa |
| stat.power | Power | Sức Mạnh |
| currency.soul_shards | Soul Stones | Hồn Thạch |
| currency.dark_matter | Singular Matter | Dị Chất |
| stat.mastery | Mastery | Tinh Thông |
| feature.resonance | Resonance | Cộng Hưởng |
| stat.multiplier | Multiplier | Khuếch Đại |
| stat.exponent | Exponent | Lũy Thừa |
| stat.speed | Speed | Tốc Độ |
| stat.income | Income | Thu nhập |
| stat.income_per_second | Income/s | Thu nhập/giây |
| stat.level | Level | Cấp |
| stat.max_level | Max level | Cấp tối đa |
| stat.cycle | Cycle | Chu kỳ |
| rune.cycle_seconds | %ss remaining (1.2s) | Còn %ss (1,2s) |
| status.not_producing | Inactive | Chưa tạo Sức Mạnh |
| stat.gain_per_cycle | Gain per cycle | Sức mạnh mỗi chu kỳ |
| stat.phase | Progress | Tiến độ |
| stat.cost | Cost | Chi phí |
| stat.reward | Reward | Phần thưởng |
| stat.bonus | Bonus | Thưởng thêm |

## 3. Ten Runes

The IDs below are immutable gameplay/config/save IDs. Translate the display name using the corresponding localization key. Never use a translated display name as an ID. V11 renames only presentation: legacy IDs `shadow`, `soul`, `time` keep their existing localization keys, visual IDs, save references, and resonance pair IDs `shadow_soul` / `time_void`. The approved names are Moon Rune / Nguyệt Ấn, Sun Rune / Nhật Ấn, Age Rune / Tuế Ấn. Do not rename these IDs or migrate saves merely to match display names.

| ID | Stable key | English | Vietnamese |
|---|---|---|---|
| blood | rune.blood.name | Blood Rune | Huyết Ấn |
| flame | rune.flame.name | Flame Rune | Viêm Ấn |
| light | rune.light.name | Light Rune | Quang Ấn |
| nature | rune.nature.name | Nature Rune | Mộc Ấn |
| frost | rune.frost.name | Frost Rune | Băng Ấn |
| storm | rune.storm.name | Storm Rune | Lôi Ấn |
| shadow | rune.shadow.name | Moon Rune | Nguyệt Ấn |
| soul | rune.soul.name | Sun Rune | Nhật Ấn |
| time | rune.time.name | Age Rune | Tuế Ấn |
| void | rune.void.name | Void Rune | Hư Không Ấn |

## 4. Seven progression layers

| Stable key | English | Vietnamese |
|---|---|---|
| layer.awakening | Awakening | Thức Tỉnh |
| layer.ascension | Ascension | Thăng Hoa |
| layer.rebirth | Rebirth | Tái Sinh |
| layer.transcendence | Transcendence | Siêu Việt |
| layer.singularity | Singularity | Dị Điểm |
| layer.eclipse | Eclipse | Thiên Thực |
| layer.genesis | Genesis | Khai Nguyên |

“Dị Điểm” replaces the former working translation “Điểm Kỳ Dị” as the progression layer name, distinct from the game title. Keep Ascension/Thăng Hoa distinct from Upgrade/Nâng cấp and Rebirth/Tái Sinh. Do not infer new reset rules from names.

## 5. Navigation and actions

| Stable key | English | Vietnamese |
|---|---|---|
| nav.runes | Runes | Ấn |
| orbit.title | Rune Array (%d/%d) | Ấn Đồ (%d/%d) |
| nav.soul_shop | Soul Hall | Hồn Điện |
| nav.resonance | Resonance | Cộng Hưởng |
| nav.more | More | Thêm |
| nav.settings | Settings | Cài đặt |
| nav.statistics | Statistics | Thống kê |
| nav.talent | Talent | Thiên Phú |
| nav.abyss | Abyss | Vực Thẳm |
| nav.singularity | Singularity | Dị Điểm |
| nav.relics | Artifacts | Cổ Vật |
| nav.generators | Purification | Tịnh Hóa |
| nav.automation | Echoes | Phân Thân |
| echo.gather_runes | Rune Refinement | Luyện Ấn |
| echo.ascend | Ascension | Thăng Hoa |
| echo.rebirth | Rebirth | Tái Sinh |
| echo.min_soul_reward | Minimum Soul Stones | Hồn Thạch tối thiểu |
| currency.energy | Primal Energy | Nguyên Năng |
| detail.current | Current | Hiện tại |
| detail.new | New | Mới |
| settings.energy_warning | Energy spending warning | Cảnh báo tiêu hao Nguyên Năng |
| action.summon | Summon | Triệu hồi |
| warning.do_not_show_again | Do not show this warning again | Không hiện lại cảnh báo này |
| nav.challenges | Challenges | Thử Thách |
| action.buy | Buy | Mua |
| action.upgrade | Upgrade | Nâng |
| action.unlock | Unlock | Mở khóa |
| action.buy_max | Buy Max | Mua tối đa |
| action.ascend | Ascend | Thăng Hoa |
| action.rebirth | Rebirth | Tái Sinh |
| action.confirm | Confirm | Xác nhận |
| action.cancel | Cancel | Hủy |
| action.close | Close | Đóng |
| action.connect | Connect | Kết nối |
| action.disconnect | Disconnect | Ngắt kết nối |
| action.save | Save | Lưu |
| action.load | Load | Tải |
| status.sealed | Sealed | Phong Ấn |
| status.locked | Locked | Đã khóa |
| status.unlocked | Unlocked | Đã mở |
| status.maxed | Maxed | Đạt tối đa |
| status.insufficient_essence | Insufficient Essence | Không đủ Tinh Hoa |
| status.insufficient_soul_shards | Insufficient Soul Stones | Không đủ Hồn Thạch |
| offline.title | Offline Reward | Thưởng ngoại tuyến |
| offline.duration | Time away | Thời gian vắng mặt |
| offline.claimed | Reward received | Đã nhận thưởng |
| settings.version | Version | Phiên bản |
| settings.language | Language | Ngôn ngữ |
| settings.sound | Sound | Âm thanh |
| settings.reduced_motion | Reduced motion | Giảm chuyển động |
| settings.notation | Number format | Định dạng số |

Use Phong Ấn / Sealed for the shared rim-chain and rune seal state. Explain the actual unlock requirement in accessibility copy and distinguish ready-to-open states. Use Nâng for already-owned levels and permanent Hồn Điện upgrades, Mở for unlocking Runes, and Mua for acquiring new items.

The buy modes x1, x10, x100 and MAX remain concise numeric controls (the full action label is Mua tối đa). Example: `Huyết Ấn • Cấp 84/100`, `+3.84e119/giây`. Do not localize decimal exponent syntax or reinterpret scientific notation.

The glossary is the baseline for MVP labels and reserved future names only. Additional copy (tutorial, error messages, reset warnings, settings and later-phase names) should follow the same tone and be reviewed in context. Keep tooltips explicit about actual effects, especially what a reset retains or loses.

### MVP2 V4 — thêm khóa khi triển khai (không đổi IDs cũ)
| Display/topic | EN đề xuất | VI |
|---|---|---|
| action.singularity | Breakthrough | Đột phá |
| nav.singularity_tree | Singularity Array | Dị Điểm Đồ |
| status.converged | Converged | Đã Hợp Nhất |
| feature.convergence | Convergence | Hợp Nhất |
| echo.soul_shop | Soul Hall | Hồn Điện |
| echo.talent | Talent | Thiên Phú |
| nav.expedition | Domain | Dị Vực |
| region.blood | Blood Realm | Huyết Vực |
| region.frost | Frost Realm | Hàn Vực |
| region.void | Void Realm | Hư Không Giới |
| enemy.mini_boss | Guardian | Hộ Vệ |
| enemy.boss | Boss | Thủ Lĩnh |
| nav.equipment | Equipment | Trang Bị |
| equipment.chest | Equipment Chest | Rương Trang Bị |
| equipment.disassemble | Dismantle | Phân rã |
| currency.gold | Gold | Vàng |
| currency.seal | Secret Seal | Mật Ấn |
| currency.spirit_energy | Spirit Energy | Linh Năng |
| currency.ancient_talisman | Ancient Talisman | Cổ Phù |
| relic.fragment | Artifact Fragment | Mảnh Cổ Vật |
| relic.summon_pity | New Artifact Guarantee | Bảo hiểm Cổ Vật mới |
| relic.common | Common | Thường |
| relic.rare | Rare | Hiếm |
| relic.supreme | Supreme | Siêu Cấp |
| relic.ultimate | Ultimate | Tối Thượng (MVP3) |
| action.sacrifice_relic | Sacrifice Artifact | Hiến Tế Cổ Vật |
| status.in_development | In Development | Đang phát triển |
Cũ → mới chỉ là display names; stable IDs reward/save/schema không đổi. Tên EN còn đề xuất cần duyệt AS-012; không đổi resource dịch runtime MVP1 từ tài liệu này.

## 6. Codex implementation contract

- Implement the MVP localization foundation as part of AS-009 (UI) unless Huy explicitly authorizes a separate earlier task. This document is a specification, not a claim that localization is already implemented. Do not move or mark roadmap gates complete now. AS-006 persistence and AS-007 simulation are unaffected by translation work.
- Keep source code identifiers, filenames, Git commits, config IDs, JSON field names, save keys, currency IDs, and user:// save path in English/unchanged. Do not translate BigNumber `m/e`, alter formulas, add a gameplay schema field or bump save version simply to translate UI.
- Use stable keys in a dedicated localization resource, e.g. a UTF-8 Godot-compatible translation table at `localization/strings.csv` with English and Vietnamese columns; use Godot's translation APIs for display rather than hardcoded localized text. Resolve a Rune display key from its stable ID; preserve the current gameplay JSON `name` as an English fallback. Keep TRES presentation and JSON gameplay separate. Any later localization preference stored in settings must follow the already-approved persistence contract; no save schema change without approval.
- Use formatted translatable templates for text with runtime values (cost, level, time, reward, error); keep placeholders identical in both languages. Never concatenate translated sentence fragments to construct grammar. Avoid locale-dependent number parsing in domain, save, or config.
- Offer English / Tiếng Việt in Settings at the appropriate UI task. Apply nav labels as accessible names and tooltips on icon-only tabs. Use the selected application locale consistently, and English fallback for missing keys. Switching language must never mutate gameplay progress, purchase results or balances.
- Maintain a shared glossary rather than scattered labels. A new key must have both en and vi text (or clearly documented fallback), a missing-key check, and appropriate context. Use one documented key naming convention; do not duplicate translation IDs.
- Use licensed Vietnamese-capable fonts, readable diacritics and accessible touch targets. Check 320×568, 360×800 and 412×915 viewports, long labels (especially Phân Thân Tái Sinh / Hư Không Ấn), large scientific numbers, and settings language changes without cropping. Test startup, language fallback, placeholder parity, all 10 Rune names and UI reset confirmations. Verify translation assets are included in Android export later. Report screenshots/device limitations honestly.
- Preserve Git approval gates. Treat implementation as a focused UI/localization task; run relevant tests and CI, create a task-scoped PR, wait for owner approval before merge.

### Suggested implementation prompt (at AS-009)

Read AGENTS.md, ROADMAP.md, UI_DESIGN.md, LOCALIZATION.md, DATA_DESIGN.md, CODE_QUALITY.md and MODEL_ROUTING.md. Add the en/vi localization foundation and apply approved glossary to the existing AS-009 UI. Keep stable English IDs, save schema, numeric notation and core gameplay untouched. Test both languages, translation-key and placeholder coverage, fallback, portrait viewports, and existing regression suites. Follow GIT_WORKFLOW.md and stop at AWAITING_APPROVAL.

## Core V2 terminology (owner 2027-01-01)

Cộng Hưởng → **Tổ Hợp** (EN: Combination) for all player-facing titles, descriptions, Hồn Điện items, reset notes, and GM. Preserve all existing resonance keys, IDs, config and save contracts.
