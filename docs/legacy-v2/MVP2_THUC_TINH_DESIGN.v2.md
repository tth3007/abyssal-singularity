> **LEGACY V2 — PENDING FOR V3.** Historical V2 reference only; not an active V3 requirement. V2 completion statuses below are historical and unchanged. No gameplay, UI scene or workflow is carried into V3 unless separately approved.

# Thức Tỉnh — MVP2 Feature Design

> **Core V2 (target, chưa áp dụng runtime vc13):** Xem [CORE_V2_CONTRACT.md](CORE_V2_CONTRACT.md). Khi AS-CORE2-A/B triển khai, contract mới có ưu tiên đối với các công thức, mốc economy, offline và save đã thay đổi; nội dung cũ dưới đây là baseline Core V1/vc13. Core V2 dùng save mới tách biệt real/QA, không migrate hoặc ghi vào save V1. Cộng Hưởng Huyết–Viêm và Tinh Luyện chuyển từ gain mỗi chu kỳ sang PowerBonus; giá, gate và UI không thay ngoài label/derived stat. Bảng TS cũ là lịch sử; bảng TS Core V2 ở §4.


**Status:** Owner-approved design and initial values; implementation is gated behind MVP1 acceptance and AS-012. Values are starting values, not balance-tuned results. AS-012 owns the initial modifier ordering, save migration, deterministic transaction, reset and offline contracts. AS-021/AS-024 own broader balance and integrated QA. Here, TS means the current-cycle Tái Sinh count.

Thức Tỉnh is the MVP2 evolution of the current Cộng Hưởng screen. MVP1 keeps its current five pairs, two active links, effects and behavior unchanged. When the MVP2 feature is implemented, the existing Cộng Hưởng footer slot becomes **Thức Tỉnh** with three internal tabs: **Cộng Hưởng**, **Linh Trận**, and **Tinh Luyện**. It occupies the same fixed footer position; no sixth footer destination is added.

## 1. Access and presentation

- Cộng Hưởng opens after the first Tái Sinh in the current cycle.
- Linh Trận opens at current-cycle Tái Sinh 3.
- Tinh Luyện opens at current-cycle Tái Sinh 6.
- Đột Phá 1–9 resets current-cycle progression and returns these tabs to their cycle gates. Hợp Nhất/Đột Phá 10 preserves the build and keeps the feature open.
- Use the approved V16 shell with four footer slots until AS-014. Reuse its frames, icons and 56 logical px rows where applicable. The feature references provide the approved cosmic silver-violet art direction. The five owner-approved concept references are tracked in `art/mvp2/concepts/thuc_tinh/README.md`; they are reference art, excluded from Godot import. This docs PR changes no runtime UI implementation.

## 2. Cộng Hưởng pairs and activation

The five existing pair IDs remain stable in `data/resonance/resonance.json`. Two are available by default. The current localization keys `feature.resonance` and `nav.resonance` (plus their associated explanatory text) remain unchanged during MVP1; the MVP2 UI task updates EN/VI labels and copy when this feature is implemented. This docs PR leaves both `.po` files untouched. The other three are purchased once with Hồn Thạch in Hồn Điện after reaching their current-cycle Tái Sinh threshold.

| Stable pair ID | Rune pair | Access | Effect when active |
|---|---|---|---|
| `blood_flame` | Huyết–Viêm | Default | GainPerCycle ×3 for both Runes |
| `light_nature` | Quang–Mộc | Default | Global upgrade cost ×0.85 |
| `frost_storm` | Băng–Lôi | TS2; price 2 Hồn Thạch | Speed ×2 for both Runes |
| `shadow_soul` | Nguyệt–Nhật | TS4; price 5 Hồn Thạch | Hồn Thạch reward ×4 |
| `time_void` | Tuế–Hư Không | TS7; price 10 Hồn Thạch | Exponent +0.03 |

Buying a pair grants permission to use it; it does not activate the bonus. A player may have at most two active pairs. Both Runes in a pair must be open for that pair's effect to apply. Switching active pairs is free, an active pair cannot be selected twice, and no effect is granted twice. Purchased permission persists through ordinary Tái Sinh. Active choices are preferences and never make a locked or unopened Rune count as open.

Legacy saves that already have a pair configured in `resonance_links` must retain that configured pair's permission and active preference through migration without charging Hồn Thạch or silently removing an earned right. Migration is deterministic and idempotent. AS-012 must define safe handling for malformed or unknown legacy IDs; it must not discard them silently.

## 3. Linh Trận

Linh Trận opens at current-cycle TS3 with a separate fixed 2×5 grid, row-major positions 1–10. The player swaps any two slots by tapping them. There is one selected form; changing to another owned form is free. The grid has a single top control, “Đồ án: <name> ▾”, opening a compact centered selector with owned/current/locked state, distinct form icon, bonus, small X, and Hồn Điện hint. The selector replaces permanent form buttons. Show the canonical target as two lines of Vietnamese Rune names and 0/10…10/10 progress. Correct slots use a thin mint outline, the selected slot gold, and wrong slots neutral. Form bonuses are active only when all ten current-cycle Runes are open and every slot matches exactly.

| Form | Fixed row-major template | Unlock/purchase | Active bonus |
|---|---|---|---|
| Tụ Linh Trận | Huyết, Viêm, Quang, Mộc, Băng / Lôi, Nguyệt, Nhật, Tuế, Hư Không | TS3, free | +15% Tinh Hoa/s |
| Luân Chuyển Trận | Huyết, Quang, Băng, Nguyệt, Tuế / Viêm, Mộc, Lôi, Nhật, Hư Không | TS5, 3 Hồn Thạch | +10% Speed |
| Ngưng Hồn Trận | Huyết, Quang, Băng, Viêm, Nguyệt / Mộc, Lôi, Tuế, Hư Không, Nhật | TS8, 6 Hồn Thạch | +20% Hồn Thạch reward |

Purchase each additional form once in Hồn Điện. Only owned forms can be selected; no purchase confirmation modal. Positions are fixed row-major, with orthogonal adjacency and no wrap. Matching is exact: no rotation, reflection, or alternate permutation. Luân Chuyển puts each linked pair opposite by column; Ngưng Hồn puts Nhật/Nguyệt opposite by column, with the other eight matching its fixed template. One active form at a time; bonuses do not stack. Save the selected configuration by stable form/position/Rune IDs. It persists through Tái Sinh and is dormant until all ten Runes are open. Đột Phá 1–9 revokes purchased forms, may retain safe preferences, and grants no dormant bonus; Hợp Nhất 10 keeps the build.

AS-012 defines the template schema and validates all fixed mappings and graph relations; UI may not infer equivalence from display layout.

## 4. Tinh Luyện

Tinh Luyện opens at current-cycle TS6. Each Rune has an independent rank from 0 to 5. The next rank requires that Rune's current-cycle Ascension count to be at least the rank being purchased. Prices by next rank are 1, 2, 4, 8, and 16 Hồn Thạch.

Tinh Luyện is separate from Tinh Thông: Tinh Luyện is the per-Rune Hồn Thạch purchase system opening at TS6, while Tinh Thông remains the mastery milestone reward that becomes available after Siêu Việt/current-cycle TS10. They use separate progression and do not share ranks or counters. Each owned rank gives that Rune +5% GainPerCycle after that Rune has Ascended at least once in the current cycle. The rank effects add linearly within this feature, for up to +25% at rank 5; they do not add exponent. A rank persists through Tái Sinh but is dormant until its Rune Ascends once in the new cycle. Purchase is an atomic Hồn Thạch spend and rank grant; a retry or duplicate input cannot charge twice.

## 5. Save, reset and modifier contracts

Persist pair permissions, up to two active pair IDs, the selected Linh Trận arrangement, and per-Rune Tinh Luyện rank. Store stable IDs and configuration state, not derived bonuses. Preserve existing save fields and migrate old `resonance_links` without changing MVP1 saves before the feature ships.

- Ordinary Tái Sinh keeps purchased pair permissions and Tinh Luyện ranks. Active pair effects require both Runes to be open. Linh Trận stays selected but is dormant until all ten Runes are open. Each Tinh Luyện rank is dormant until its Rune has Ascended once in the current cycle.
- Đột Phá 1–9 keeps default pair access, revokes permission for the three purchased pairs, resets all Tinh Luyện ranks, and re-locks feature tabs to their current-cycle gates. Keep selected preferences only when the reset/migration contract can preserve them safely. A dormant selected Linh Trận never grants a bonus.
- Hợp Nhất/Đột Phá 10 keeps the build, permissions, ranks and current arrangement.
- Thức Tỉnh adds no currency. The MVP2 economy has eight shared currencies per MVP2_DESIGN.md; Cổ Phù and per-rare-artifact fragments belong only to Thiên Thực/Cổ Vật.

AS-012 must define modifier order across GainPerCycle, Speed, global cost, Hồn Thạch reward and Exponent so no effect is duplicated, and must specify transaction rollback, migration fixtures, reset atomicity and online/offline invariants. Check only narrow safety and feasibility boundaries at AS-012; do not run broad progression or balance simulations. Evaluate aggregate multiplier, speed, reward and exponent interactions during AS-021/AS-024.

For context, the current MVP1 baseline reports first Tái Sinh at 21–45 minutes and five Tái Sinh at 72–165 minutes in [MVP1_QA.md](MVP1_QA.md). These are existing baseline measurements, not measurements of Thức Tỉnh or predictions of its pacing.


## 6. Approved MVP2 Rebirth gates and reward draft

These gates apply only after MVP2 implementation; MVP1 behavior remains unchanged until then. Each cycle Rebirth requires all ten currently open plus the current-cycle Tinh Hoa threshold and listed Ascension/link/form conditions:

| Next current-cycle TS | Tinh Hoa | Additional conditions |
|---:|---:|---|
| 1 | 1e65 | All ten open |
| 2 | 1e80 | All ten Ascension ≥1 |
| 3 | 1e100 | Any five Ascension ≥2; both default resonance links active |
| 4 | 1e125 | All ten Ascension ≥1; one active Linh Trận (free Tụ Linh qualifies) |
| 5 | 1e150 | All ten Ascension ≥2 |
| 6 | 1e175 | All ten Ascension ≥2; at least five ≥3 |
| 7 | 1e200 | All ten Ascension ≥3 |
| 8 | 1e230 | All ten Ascension ≥3; at least five ≥4 |
| 9 | 1e260 | All ten Ascension ≥4 |
| 10 | 1e285 | All ten Ascension ≥4; at least five ≥5 |

Siêu Việt unlocks at TS10 and does not reset. Further Rebirths after TS10 use these TS10 requirements unless AS-012 selects an explicit alternative; the contract must keep talent-point milestones at 15, 20, and later reachable. Đột Phá still requires cycle TS10 and Tinh Hoa ≥1e300.

Candidate MVP2 reward base: `min(3, 1 + floor(max(0, (log10(E) - log10(T_i))/25)))`, where E is current Tinh Hoa and T_i is the threshold for this Rebirth. Apply approved Hồn Thạch gain/resonance modifiers after the bounded base, then floor using BigNumber-safe operations. AS-012 verifies economics, rounding, and cap. This replaces the MVP1 1e12-relative formula only after MVP2 implementation. AS-021/024 handle broad tuning; no broad simulation at AS-012.

The core remains tappable while unready and opens a compact “Yêu cầu Tái Sinh” modal with met/total progress, per-condition icon/status, and current/required values. When ready, the core glows and opens the existing confirmation with actual reward. Viewing never mutates gameplay; no separate header icon. Offline/Phân Thân must not auto-Rebirth unless all gates pass and the user’s explicit minimum reward threshold is met. Quote, charge, reward and reset are one deterministic atomic transaction.
