# UI Design — Abyssal Singularity

Draft v0.2. Android portrait first; Dark Cosmic Fantasy, compact, readable, original art. GDD owns gameplay rules. This is a text specification, not final artwork.

## Design tokens
Reference viewport 360×800 logical units; responsive containers and device safe areas. Minimum touch target 48×48 logical units; spacing 4/8/12/16/24; radius 6/10/14. Background #0B0B12, panel #15131C, border #39303F, primary #B68AE8, gold #E2CA96, text #F1EAF8, muted #B1A6BF, success #79BB9D, danger #EF777F. Verify contrast on device; never encode state by color alone. Body 14–16, labels 12–14, currency 28–32; tabular numerals. Use licensed fonts with Vietnamese glyphs; fallback system font.

## Main screen

- Give Essence and Soul Stones equal wallet widths and align their values and secondary lines. Essence shows income per second. Soul Stones reserve a secondary line for the authoritative reward and leave it blank until Rebirth is ready. The three global stats share a row of icon-and-value buttons with one contextual explanation at a time.
- Fit the ten-Rune orbit, selected card, and icon-only footer into the usable portrait viewport. Use the approved static nebula behind the bounded energy flows and Rune portraits. Use a check for selection, plus for a ready unlock, and shield lock for a locked Rune. The orbit remains available throughout the Rune screen. Reduced Motion, application pause and opening another page stop orbit animation.
- Keep ×1, ×10, ×100 and MAX in one right-aligned row. The selected card keeps the level and Ascension badges beside the name, with live Power, cycle and requirements. The two actions show the authoritative buy count/price or unlock on the left and Ascension on the right. At the cap, Buy is disabled and Ascension is available when the progression command is active.
- An eligible central crystal opens the Rebirth confirmation. Ascension, Rebirth, and the offline report share the safe-area dialog. Cancel, Back and Close return focus and input to the page. Fit the offline report to the credited duration and Essence lines, scrolling when those lines exceed the safe area. Use a subtle violet focus indicator on controls and a circular indicator on Rune portraits.
- The fixed, safe-area footer is icon-only with localized accessible names and active states. MVP1 footer order is fixed from the first launch: Runes, Resonance, Soul Hall, Settings. Resonance and Soul Hall remain visible but locked before the first Rebirth, slightly dimmed with a top-right lock badge clear of the illustration; navigation stays on the current page and an accessible lock explanation is available. Both unlock in place, without reordering. Resolve unavailable saved destinations to Runes. On Android, keep the system bars visible, use the reported display-safe area, and reserve space for system bars when the edge-to-edge surface reports missing insets. When AS-014 is implemented, the fixed MVP2 order becomes Runes, Resonance, Soul Hall, Singularity, Settings; no sixth destination. The Singularity tab uses the approved singularity icon, is visible but locked before 10 Rebirths (Transcendence), and unlocks in place. The reset separately requires the approved Essence threshold. Rebirth and Ascension are contextual actions. Mastery remains tracked from MVP1 and is first shown after Siêu Việt in MVP2.

## Screen contracts
| Screen | Content | States / actions |
|---|---|---|
| Runes | Essence, rate, orbit, global stats, selected Rune detail | locked/unlocked, affordable/unaffordable, max level, ascend; bulk purchase |
| Rebirth dialog | Reward, reset/retain summary from GDD | confirm/cancel; disable invalid action; prevent duplicate taps |
| Soul Hall | Upgrades, next effect, cost. Soul Stones are shown in the persistent header. | locked before first Rebirth, buy, maxed, insufficient balance |
| Resonance | Rune graph and active links, bonus preview | locked before first Rebirth; connect/disconnect, capacity reached, invalid link; list alternative to graph |
| Singularity (AS-014/015) | Dedicated Dark Matter/Energy header, reset eligibility and reward, core production chain | locked before 10 Rebirths, explicit confirmation at eligible Essence threshold; cores available when implemented and unlocked |
| Mastery/statistics | Rune milestones, totals, playtime | progress and locked milestones |
| Offline report | elapsed/capped time, gain, summary | dismiss; reward already applied exactly once by domain |
| Settings | language, reduced motion, later audio/notation/save controls | destructive actions require confirmation; no silent save overwrite |
| Phân Thân (AS-016) | Three fixed summon-once skills Tụ Ấn, Thăng Hoa, Tái Sinh | locked until 3 Singularity resets; Energy price/owned toggle, minimum Soul Stone reward input only when owned |
| Later screens | Talent tree, Stellar Cores, challenges, boss, relics, Echoes | only after approved GDD contracts |

## Components and Godot implementation
- `MainShell`, `ResourceHeader`, `RuneOrbit`, `RuneCard`, `BuyModeSelector`, `StatChip`, `BottomNav`, `ResetPreviewDialog`, `OfflineReportDialog`, `UpgradeCard`, `ResonanceGraph`, `TooltipPanel`.
- Control + MarginContainer/VBoxContainer/HBoxContainer/ScrollContainer; reusable Theme resource; anchors and size flags, not fixed absolute positioning. Keep layout independent of simulation.
- UI receives read-only snapshots/signals and emits commands to GameManager. No currency mutation, reset formula or offline calculation in UI.
- Update numeric labels on changed snapshots, at most simulation cadence; interpolate orbit visually using delta. For very fast Rune cycles show continuous glow instead of flickering. Reduced motion disables rotation/particles without changing income.
- Rune colors: Blood red, Flame orange, Light gold, Nature green, Frost cyan, Storm blue, Shadow violet, Soul pink, Time silver, Void monochrome. Give each a unique glyph and text label.
- Display scientific notation for large numbers; never cast BigNumber to float for formatting. Use concise labels and tooltip for full effect. Handle 1e1000 and long localized strings.

## Asset pipeline (MVP)
Prefer procedural SVG/CanvasItem drawing for state badges and glyphs, shared shaders and Theme for panels; avoid generated full-screen UI baked into textures. Generate only approved background or decorative icon concepts when needed. Keep original assets, source/license metadata, consistent silhouette and palette. Export icons as transparent PNG or SVG where supported; use 128/256 px as initial sizes, background 720×1600 candidate, compress after device review. One approved style reference before batch creation. No copyrighted game asset reuse. Do not generate multiple variants without approval.

## Approved AS-009 artwork

Use the existing ten Rune textures via RuneVisualRepository and the approved [MVP1 UI asset kit](assets/ui/README.md). The kit includes six standalone resource/action icons and five blank decorative frames (card, resource banner, buttons and dialog). The resource chips use theme borders without the decorative resource banner. Reuse these assets for AS-009 rather than commissioning new art or baking localized text into images. Implement all live labels, numbers, interaction and accessible states as responsive Godot Controls; preserve frame proportions/corners, use Theme/StyleBox for scalable layouts, and follow the kit's mapping and viewport checks. Cộng Hưởng artwork is available for AS-010, but does not expand AS-009 gameplay scope.

## Approved V7 visual direction

All future panels, buttons, and confirmations, including MVP2 pages, use the shared [dark fantasy theme](resources/themes/dark_fantasy.tres) and the [approved MVP1 frame assets](assets/ui/README.md) as their visual source. Match the thin silver-violet metallic trim, chamfered corners and corner etching of `assets/ui/frames/rune_void_trim.svg`. Pair it with the dark indigo/navy Hư Không background, subtle glow, and the established dark cosmic fantasy icon family. Reuse the approved artwork in subsequent designs and retain this palette and trim across screens. Color has a semantic role and is paired with a label, icon, outline or badge that communicates the state independently.

Use NinePatch or StyleBoxTexture with consistent corner-preserving stretch margins and enough content padding for localized text. Design for compact 360×800 portrait, preserve readable type and 48×48 touch areas, and respect display and system navigation safe areas. Check both languages and narrow viewports when extending the layout. Frame the scrollable Settings body separately from the fixed header and footer. Match its controls to the shared theme and show the effective language on first launch and after a restart.

## UI acceptance checklist
- 360×800 reference, 320×640 narrow and 412×915 tall; 320×568 short smoke. Check gesture and three-button insets, and validate the Android safe area and font scale on device.
- All actions accessible without clipping; scroll and touch targets work; disabled actions explain why.
- Rebirth confirmation matches the domain quote; offline reward not granted twice; locked content cannot be accessed prematurely.
- Long numbers, Vietnamese labels, reduced motion and low-end device performance checked. Target 60 FPS where feasible, measure rather than claim; fallback 30 FPS acceptable if simulation unaffected.
- Screenshot review before/after visual changes; report untested device cases. No asset generation required for initial wireframe.

## Resource contract (DATA_DESIGN.md)
Use typed `.tres` for Theme, StyleBox, RuneVisual, materials, particles and audio. Resolve visual_id from JSON through visual repository; never duplicate gameplay stats in resources. Reuse shared resources without runtime mutation; see DATA_DESIGN.md.

## Modular UI (MODULAR_ARCHITECTURE.md, CODE_QUALITY.md)
Main shell and generic reusable controls live under scenes/main and scenes/shared; feature screens/controllers/cards/rings and corresponding scenes live in scripts/features/<feature>/ui. A screen coordinates interaction/navigation, controller (only when needed) maps commands/snapshots to view state; reusable components display data and emit intents. No gameplay or save logic in any UI script. Connect/disconnect signals at lifecycle boundaries; avoid duplicate subscriptions. Follow script size review in CODE_QUALITY.md; maintain UI_DESIGN.md visual tokens and DATA_DESIGN.md TRES contract.

## Localization (EN/VI)
Read `LOCALIZATION.md` before implementing or modifying any player-facing text. It defines the bilingual glossary, localized title Vực Thẳm Vô Tận, and UI implementation and acceptance rules. Implement the foundation in AS-009 unless separately authorized. Keep game IDs, formulas and save schema unchanged.

## MVP2 design reference (do not enable in MVP1)
Follow the current MVP2_DESIGN.md and ROADMAP.md AS-012–024. Use approved staged concept and standalone art in [art/mvp2/README.md](art/mvp2/README.md); `.gdignore` ensures staged art is not a runtime texture in MVP1. Abyss hub shows 4-tier node counts, cleared/active/locked badges, contextual Gold, DPS and stage kill/reward data; shop separates purchasable common relics from first-clear boss rewards. Never hardcode numbers from concept screenshots.

## Dedicated Singularity screen (MVP2, approved layout)

The Singularity footer item is immediately before Settings. Entering it swaps the ordinary Essence/Soul Stones header for two same-height wallets: Dark Matter (reward quote only when eligible) and Energy (actual rate after AS-015). Keep global title, frame style and footer; no duplicate four wallets. Contextual Energy multiplier explanation shows actual current Energy, production rate and global coefficient; spending current Energy decreases the coefficient and production replenishes it. See the approved GDD contract, not mockup values. Initial subpages: Singularity (current Essence, required threshold, reward, count and explicit reset confirmation) and Stellar Cores (Tinh Hạch) (IV → III → II → I → Energy, owned count, actual output rate and icon/price purchase controls). Read actual snapshot/config, not sample values. AS-014 does not pre-enable AS-015. Leaving this screen restores the ordinary header; Runes returns to orbit, other icons navigate to their screens. AS-016 adds the third subpage Phân Thân (Echo) after 3 Singularity resets, locked before that milestone. Replace general rule builder with the fixed three owned/locked skill cards specified in MVP2_DESIGN.md. Future AS-020 functions fit the same five-destination navigation.

## Shared three-column detail and confirmation tables (all features)
- Any action preview, detail/upgrade comparison, reset, summon cost, or changed stat list uses one reusable table component: column 1 stat or content label (header deliberately blank), column 2 **Hiện tại / Current**, column 3 **Mới / New**. Allow multiple rows and wrap long localized labels, align numeric columns consistently. Pure informational detail without hypothetical new state uses a neutral em dash in the New cell; never fabricate a prediction.
- Current values use neutral high-contrast text. In the New column actual numerical increases use bold saturated green plus ↑, decreases bold saturated red plus ↓; equal values remain neutral. For semantic state changes use explicit text/icon, not color alone; do not classify a decrease as numerically increasing just because it is beneficial. Establish reusable semantic tokens; ensure readable contrast on the void panel. Do not flash colors merely because the value ticks upward over time.
- All data comes from actual domain snapshot/command quote, not hardcoded concepts; compare BigNumber values without lossy conversion and preserve authoritative action checks. Keep the concise reset retain/loss summary, warnings and confirm/cancel actions. Show no MVP1 Mastery counters before Siêu Việt. For narrow viewports wrap and scroll only within the popup's safe content region; retain compact close glyph, 44–48 touch area, accessible labels, focus and outside-tap behavior.
- Apply the standard to existing Ascension/Rebirth and Soul Hall details through a separate approved MVP1 UI task; future Dị Điểm, Tinh Hạch, Phân Thân, Di Vật, Hiến Tế and other features reuse it. Do not alter gameplay/price/save to display a comparison.
- Phân Thân purchase warning says spending current Energy decreases Khuếch Đại; show both before/after, price and relevant ownership. Checkbox “Không hiện lại cảnh báo này” default unchecked, suppress only after confirmed successful purchase. Settings key/value “Cảnh báo tiêu hao Năng Lượng” [Bật/Tắt] can restore it; cancellation/failed purchase changes neither resource nor preference. Toggling changes presentation only, not validation. Body after unlock: omit duplicate title/count, unlocked sentence, “Triệu hồi bằng Năng Lượng”, redundant footer statements; three fixed cards, Energy price if unowned, Bật/Tắt if owned, Tái Sinh reward threshold editable only once owned. Before unlock show clear 3 Dị Điểm gate.

## V9 Ấn Đồ, Hồn Điện and Phong Ấn

- The shell keeps its system safe area. The header has two wallets and a three-row stat column. Wallets share icon size, amount font and baselines. Keep a secondary row for live Essence income and eligible Rebirth reward. Both wallets open a read-only, two-column explanation with current values, a compact × and a Close action. Transaction comparisons still use the three-column table.
- Show Ấn Đồ / Rune Array with the current unlocked count and compact x1, x10, x100 and MAX controls. Place all ten nodes on one circle, exactly 36° apart starting with Blood at the top. Use the artwork center and equal diameters with about 14% smaller visible portraits than V8, plus 48 px circular targets. Set the radius from the free body to preserve visible gaps, the detail card and footer.
- Each producing rune has two thin colored ribbons twisting inward along its straight radial axis. Keep crossed strands for active linked pairs and their effect chips. Show a static presentation with effects off. When Rebirth is eligible, retain the awakened core and its confirmation.
- **Phong Ấn / Sealed** is the shared lock treatment. Draw a thin chain around the rim and a small arcane glyph over a lightly dimmed, readable portrait. For the two Resonance medallions, wrap each rim and place the seal at their intersection. Use a brighter seal plus readiness indicator when an explicit unlock is affordable, and clear the seal on success with a short chain break/fade. Reduced motion clears it immediately. Provide localized state and eligibility text for assistive technology. Reuse the independent overlay for future MVP2+ locked features.
- The footer retains the outer cell frame and uses borderless, transparent icons. The icon-only destinations remain in fixed order. The Hồn Điện / Soul Hall pager stays visible and disables unavailable directions, including both arrows on 1/1. Capacity follows the safe viewport and the card count.
- Settings include the build version name from ProjectSettings alongside effective language and the existing effects preference. The offline report uses a crescent and hourglass, actual applied time and the credited Essence, with one themed Close action.
