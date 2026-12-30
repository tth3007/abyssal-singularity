# Thức Tỉnh — MVP2 Feature Design

**Status:** Owner-approved design and initial values; implementation is gated behind MVP1 acceptance and AS-012. Values are starting values, not balance-tuned results. AS-012 owns the initial modifier ordering, save migration, deterministic transaction, reset and offline contracts. AS-021/AS-024 own broader balance and integrated QA. Here, TS means the current-cycle Tái Sinh count.

Thức Tỉnh is the MVP2 evolution of the current Cộng Hưởng screen. MVP1 keeps its current five pairs, two active links, effects and behavior unchanged. When the MVP2 feature is implemented, the existing Cộng Hưởng footer slot becomes **Thức Tỉnh** with three internal tabs: **Cộng Hưởng**, **Linh Trận**, and **Tinh Luyện**. It occupies the same fixed footer position; no sixth footer destination is added.

## 1. Access and presentation

- Cộng Hưởng opens after the first Tái Sinh in the current cycle.
- Linh Trận opens at current-cycle Tái Sinh 3.
- Tinh Luyện opens at current-cycle Tái Sinh 6.
- Đột Phá 1–9 resets current-cycle progression and returns these tabs to their cycle gates. Hợp Nhất/Đột Phá 10 preserves the build and keeps the feature open.
- Keep the approved cosmic silver-violet visual language and current V10/V11/V12 concept baseline. New Thức Tỉnh concept art is pending Huy's approval and will be a separate asset update. This design PR changes no artwork or UI implementation.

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

Linh Trận opens at current-cycle TS3. Its screen has a separate ten-position diagram. The player drags or swaps all ten Ấn into one of three predefined templates. Exactly one arrangement is selected at a time; switching is free.

- **Tụ Linh Trận:** all five linked Rune pairs occupy adjacent positions; +15% Tinh Hoa/second.
- **Luân Chuyển Trận:** all five linked Rune pairs occupy opposite positions; +10% Speed.
- **Ngưng Hồn Trận:** Nguyệt and Nhật occupy opposite positions, and the remaining eight Runes match the template; +20% Hồn Thạch reward.

All ten current-cycle Runes must be open, and the selected arrangement must match its template exactly, before a bonus is active. A dormant or invalid arrangement grants no bonus. Only one template bonus can apply; bonuses do not stack. The selected arrangement persists through Tái Sinh and remains dormant until all ten Runes are open again.

Template matching uses fixed, labeled position IDs and the explicit adjacency/opposite graph. The default contract is an exact orientation match: do not treat rotation, reflection, or a different slot permutation as equivalent. AS-012 records each template's full ten-slot Rune mapping and graph in data so the game has no inferred or ambiguous layouts. Save the selected arrangement by stable position/Rune IDs, not display order.

## 4. Tinh Luyện

Tinh Luyện opens at current-cycle TS6. Each Rune has an independent rank from 0 to 5. The next rank requires that Rune's current-cycle Ascension count to be at least the rank being purchased. Prices by next rank are 1, 2, 4, 8, and 16 Hồn Thạch.

Tinh Luyện is separate from Tinh Thông: Tinh Luyện is the per-Rune Hồn Thạch purchase system opening at TS6, while Tinh Thông remains the mastery milestone reward that becomes available after Siêu Việt/current-cycle TS10. They use separate progression and do not share ranks or counters. Each owned rank gives that Rune +5% GainPerCycle after that Rune has Ascended at least once in the current cycle. The rank effects add linearly within this feature, for up to +25% at rank 5; they do not add exponent. A rank persists through Tái Sinh but is dormant until its Rune Ascends once in the new cycle. Purchase is an atomic Hồn Thạch spend and rank grant; a retry or duplicate input cannot charge twice.

## 5. Save, reset and modifier contracts

Persist pair permissions, up to two active pair IDs, the selected Linh Trận arrangement, and per-Rune Tinh Luyện rank. Store stable IDs and configuration state, not derived bonuses. Preserve existing save fields and migrate old `resonance_links` without changing MVP1 saves before the feature ships.

- Ordinary Tái Sinh keeps purchased pair permissions and Tinh Luyện ranks. Active pair effects require both Runes to be open. Linh Trận stays selected but is dormant until all ten Runes are open. Each Tinh Luyện rank is dormant until its Rune has Ascended once in the current cycle.
- Đột Phá 1–9 keeps default pair access, revokes permission for the three purchased pairs, resets all Tinh Luyện ranks, and re-locks feature tabs to their current-cycle gates. Keep selected preferences only when the reset/migration contract can preserve them safely. A dormant selected Linh Trận never grants a bonus.
- Hợp Nhất/Đột Phá 10 keeps the build, permissions, ranks and current arrangement.
- All seven existing currencies remain unchanged; Thức Tỉnh adds no currency.

AS-012 must define modifier order across GainPerCycle, Speed, global cost, Hồn Thạch reward and Exponent so no effect is duplicated, and must specify transaction rollback, migration fixtures, reset atomicity and online/offline invariants. Check only narrow safety and feasibility boundaries at AS-012; do not run broad progression or balance simulations. Evaluate aggregate multiplier, speed, reward and exponent interactions during AS-021/AS-024.

For context, the current MVP1 baseline reports first Tái Sinh at 21–45 minutes and five Tái Sinh at 72–165 minutes in [MVP1_QA.md](MVP1_QA.md). These are existing baseline measurements, not measurements of Thức Tỉnh or predictions of its pacing.
