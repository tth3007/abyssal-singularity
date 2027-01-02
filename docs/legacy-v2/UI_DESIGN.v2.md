> **LEGACY V2 — PENDING FOR V3.** Historical V2 reference only; not an active V3 requirement. V2 completion statuses below are historical and unchanged. No gameplay, UI scene or workflow is carried into V3 unless separately approved.

# UI Design — Abyssal Singularity

Draft v0.2. Android portrait first; Dark Cosmic Fantasy, compact, readable, original art. GDD owns gameplay rules. This is a text specification, not final artwork.

## Design tokens
Reference viewport 360×800 logical units; responsive containers and device safe areas. Minimum touch target 48×48 logical units; spacing 4/8/12/16/24; radius 6/10/14. Background #0B0B12, panel #15131C, border #39303F, primary #B68AE8, gold #E2CA96, text #F1EAF8, muted #B1A6BF, success #79BB9D, danger #EF777F. Verify contrast on device; never encode state by color alone. Body 14–16, labels 12–14, currency 28–32; tabular numerals. Use licensed fonts with Vietnamese glyphs; fallback system font.

## Main screen

- Give Essence and Soul Stones equal wallet widths and align their values and secondary lines. Essence shows income per second. Soul Stones reserve a secondary line for the authoritative reward and leave it blank until Rebirth is ready. The three global stats share a row of icon-and-value buttons with one contextual explanation at a time.
- Fit the ten-Rune orbit, selected card, and icon-only footer into the usable portrait viewport. Use the approved static nebula behind the bounded energy flows and Rune portraits. Use the gold cardinal circlet for selection, the ready-unlock marker for a ready Rune, and the silver-violet X-chain for a sealed Rune. The orbit remains available throughout the Rune screen. Reduced Motion, application pause and opening another page stop orbit animation.
- Keep ×1, ×10, ×100 and MAX in one right-aligned row. The selected card keeps the level and Ascension badges beside the name, with live Power, cycle and requirements. The two actions show the authoritative buy count/price or unlock on the left and Ascension on the right. At the cap, Buy is disabled and Ascension is available when the progression command is active.
- The central crystal opens the Rebirth milestone modal with the live quote and conditions. Ascension, Rebirth, and the offline report share the safe-area dialog. Cancel, Back and Close return focus and input to the page. Fit the offline report to the credited duration and Essence lines, scrolling when those lines exceed the safe area. Use a subtle violet focus indicator on controls and a circular indicator on Rune portraits.
- The fixed, safe-area footer is icon-only with localized accessible names and active states. MVP1 footer order is fixed from the first launch: Runes, Resonance, Soul Hall, Settings. Resonance and Soul Hall remain visible but locked before the first Rebirth, slightly dimmed with a top-right lock badge clear of the illustration; navigation stays on the current page and an accessible lock explanation is available. Both unlock in place, without reordering. Resolve unavailable saved destinations to Runes. On Android, enter immersive full-screen at launch and on foreground resume. The footer follows the reported safe area, including cutouts and any reported insets while the user reveals transient system bars. A full safe rectangle uses the normal shell padding. When AS-014 is implemented, the fixed MVP2 order becomes Runes, Resonance, Soul Hall, Singularity, Settings; no sixth destination. The Singularity tab uses the approved singularity icon, initially sealed before 10 Rebirths (Transcendence), then remains accessible after lower-layer resets. Each breakthrough before Convergence requires current-cycle Rebirth and Essence thresholds. Rebirth and Ascension are contextual actions. Mastery remains tracked from MVP1 and is first shown after Siêu Việt in MVP2.

## Screen contracts
| Screen | Content | States / actions |
|---|---|---|
| Runes | Essence, rate, orbit, global stats, scrolling Rune overview and detail popup | locked/unlocked, affordable/unaffordable, max level, ascend; bulk purchase |
| Rebirth dialog | Reward, reset/retain summary from GDD | confirm/cancel; disable invalid action; prevent duplicate taps |
| Soul Hall | Upgrades, next effect, cost. Soul Stones are shown in the persistent header. | locked before first Rebirth, buy, maxed, insufficient balance |
| Resonance | Rune graph and active links, bonus preview | locked before first Rebirth; connect/disconnect, capacity reached, invalid link; list alternative to graph |
| Singularity (AS-014/014A/015) | Dedicated Dị Chất/Nguyên Năng header, breakthrough, milestones, Tịnh Hóa chain | initially sealed; stays open after first unlock; final Convergence disables breakthrough and shows passive Dị Chất/s |
| Tinh Thông (AS-013) | Ký hiệu trong chi tiết Ấn mở popup mốc, tiến độ và thưởng | Ẩn tới TS10 vòng hoặc Đột Phá lần đầu |
| Offline report | elapsed/capped time, gain, summary | dismiss; reward already applied exactly once by domain |
| Settings | language, reduced motion, later audio/notation/save controls | destructive actions require confirmation; no silent save overwrite |
| Phân Thân (AS-016) | Five skills Luyện Ấn, Thăng Hoa, Tái Sinh, Hồn Điện, Thiên Phú | milestones 3/5/7; Nguyên Năng price/owned toggle and configurable threshold/priority |
| Thiên Phú (AS-013) | Icon Siêu Việt ở góc trái dưới Ấn Đồ mở trang riêng | Phong Ấn tới TS10 vòng hoặc Đột Phá lần đầu |
| Later screens | Stellar Cores, challenges, boss, relics, Echoes | only after approved GDD contracts |

## Components and Godot implementation
- `MainShell`, `ResourceHeader`, `RuneOrbit`, `RuneCard`, `BuyModeSelector`, `StatChip`, `BottomNav`, `ResetPreviewDialog`, `OfflineReportDialog`, `UpgradeCard`, `ResonanceGraph`, `TooltipPanel`.
- Control + MarginContainer/VBoxContainer/HBoxContainer/ScrollContainer; reusable Theme resource; anchors and size flags, not fixed absolute positioning. Keep layout independent of simulation.
- UI receives read-only snapshots/signals and emits commands to GameManager. No currency mutation, reset formula or offline calculation in UI.
- Update numeric labels on changed snapshots, at most simulation cadence; interpolate orbit visually using delta. For very fast Rune cycles show continuous glow instead of flickering. Reduced motion disables rotation/particles without changing income.
- Rune colors: Blood red, Flame orange, Light gold, Nature green, Frost cyan, Storm blue, Moon violet, Sun pink, Age silver, Void monochrome. Give each a unique glyph and text label.
- Display scientific notation for large numbers; never cast BigNumber to float for formatting. Use concise labels and tooltip for full effect. Handle 1e1000 and long localized strings.

## Asset pipeline (MVP)
Prefer procedural SVG/CanvasItem drawing for state badges and glyphs, shared shaders and Theme for panels; avoid generated full-screen UI baked into textures. Generate only approved background or decorative icon concepts when needed. Keep original assets, source/license metadata, consistent silhouette and palette. Export icons as transparent PNG or SVG where supported; use 128/256 px as initial sizes, background 720×1600 candidate, compress after device review. One approved style reference before batch creation. No copyrighted game asset reuse. Do not generate multiple variants without approval.

## Approved AS-009 artwork

Use the existing ten Rune textures via RuneVisualRepository and the approved [MVP1 UI asset kit](assets/ui/README.md). The kit includes six standalone resource/action icons and five blank decorative frames (card, resource banner, buttons and dialog). The resource chips use theme borders without the decorative resource banner. Reuse these assets for AS-009 rather than commissioning new art or baking localized text into images. Implement all live labels, numbers, interaction and accessible states as responsive Godot Controls; preserve frame proportions/corners, use Theme/StyleBox for scalable layouts, and follow the kit's mapping and viewport checks. Cộng Hưởng artwork is available for AS-010, but does not expand AS-009 gameplay scope.

## Approved V7 visual direction

All future panels, buttons, and confirmations, including MVP2 pages, use the shared [dark fantasy theme](resources/themes/dark_fantasy.tres) and the [approved MVP1 frame assets](assets/ui/README.md) as their visual source. Match the thin silver-violet metallic trim, chamfered corners and corner etching of `assets/ui/frames/rune_void_trim.svg`. Pair it with the dark indigo/navy Hư Không background, subtle glow, and the established dark cosmic fantasy icon family. Reuse the approved artwork in subsequent designs and retain this palette and trim across screens. Color has a semantic role and is paired with a label, icon, outline or badge that communicates the state independently.

Use NinePatch or StyleBoxTexture with consistent corner-preserving stretch margins and enough content padding for localized text. Design for compact 360×800 portrait, preserve readable type and 48×48 touch areas, and respect display and system navigation safe areas. Check both languages and narrow viewports when extending the layout. Frame the scrollable Settings body separately from the fixed header and footer. Match its controls to the shared theme and show the effective language on first launch and after a restart.

## Approved concept is the visual acceptance baseline (mandatory; ~80% overall resemblance)

- The owner's latest approved concept image for each screen/state is the visual reference, not an optional inspiration or a loose wireframe. Gameplay correctness and stable interaction have highest priority; aim for approximately 80% overall visual resemblance by qualitative review, not pixel similarity. Obtain the actual approved image before implementing UI. Record the approved reference name/version in the task; if it is unavailable or conflicts with a newer owner decision, stop the affected UI work and resolve the reference first.
- Preserve the concept's icon artwork/identity, metallic frame and border style, background/nebula, palette, component hierarchy and meaningful state treatment. Reuse shared resources. Typography spacing, exact proportions, minor ornament, gradients and glow may differ for responsive layout, readability or implementation efficiency; no pixel-perfect requirement. Use approved standalone transparent art, scalable textured nine-slice frames, and shared Theme tokens. Existing assets/procedural drawing are acceptable when they retain the approved core appearance; do not substitute generic icons, flat borders, or arbitrary styling. If a specific approved asset is missing, prepare the matching standalone asset for review rather than silently approximating it.
- Build functional Godot Controls with live localized data and real interactions; never render a whole mockup image as a UI or hardcode its example numbers. Preserve safe areas, accessible tap targets and the domain contracts. Map the concept into the actual safe viewport proportionally and document necessary responsive differences; do not distort the artwork.
- Before handing off each UI-changing PR, capture representative actual Godot screenshots of directly changed screens and meaningful states at a comparable reference viewport. Compare side by side once against the approved concept. Check frame/border, background, icons, palette, functional hierarchy and states. Correct material deviations only; acceptable differences in spacing, decoration or glow do not need another polish cycle. If a core visual identity or usability requirement cannot be met, obtain explicit design approval. CI/import success alone is not visual acceptance. Present the reference and actual screenshots to the owner for the exact head. Full integrated viewport/device matrix remains an end-of-MVP gate.
- When no approved concept exists for a new feature, obtain approval of its concept before implementing its final visual design. Do not invent unapproved changes. Do not overwrite the latest approved visual reference with implementation screenshots.

## Shared selected footer trim and centered text ornaments

- Selected footer tabs use four corners from the same `NavigationRail` nine-slice texture and native margins. For the first or last tab, anchor the two outer patches directly to the corresponding rail edge and tint those exact slices. Draw the selected vertical stroke only at interior edges. Keep the existing faint slot separators, icon hit targets and independent Phong Ấn overlay.
- Use `OrnamentalTextSeparator` for centered live badges and short hints. It uses equal silver-violet rules with the shared gem on each end facing the label. Use a compact framed label for counts and plain centered text for hints. Stretch the rules to fit the localized label and keep every word and dynamic value in Godot controls.

- Formation uses a compact selection row with the owner-approved Cổ thư icon (`assets/ui/icons/formation_scroll.png`, 28 logical px), current pattern name and a centered, text-only localized Change button. Center the whole three-element group within its frame. Reuse the V12 `RuneBuyMode` active face: 26 logical px visible height, minimum 56 × 44 logical px touch target and existing texture margins. No new button frame or baked text. Each formation chooser item uses a distinct unframed icon and the same 56 logical px row height and CompactAction frame, including the selected row. Place a compact Effects panel after the grid and matching guidance. Render each inactive bonus line in the shared muted gray with the localized suffix “(Chưa kích hoạt)” / “(Inactive)”; an activated bonus is green with no suffix. Do not apply a chain seal to this panel. Preserve accessible state.

## UI acceptance checklist
- 360×800 reference, 320×640 narrow and 412×915 tall; 320×568 short smoke. Check gesture and three-button insets, and validate the Android safe area and font scale on device.
- All actions accessible without clipping; scroll and touch targets work; disabled actions explain why.
- Rebirth confirmation matches the domain quote; offline reward not granted twice; locked content cannot be accessed prematurely.
- Long numbers, Vietnamese labels, reduced motion and low-end device performance checked. Target 60 FPS where feasible, measure rather than claim; fallback 30 FPS acceptable if simulation unaffected.
- Mandatory scoped concept-vs-Godot comparison for representative directly changed screens/states before UI PR handoff; report material differences and untested device cases. ~80% qualitative resemblance is sufficient; core style and functional states remain required. Full screenshot/device matrix at end of MVP.

## Resource contract (DATA_DESIGN.md)
Use typed `.tres` for Theme, StyleBox, RuneVisual, materials, particles and audio. Resolve visual_id from JSON through visual repository; never duplicate gameplay stats in resources. Reuse shared resources without runtime mutation; see DATA_DESIGN.md.

## Modular UI (MODULAR_ARCHITECTURE.md, CODE_QUALITY.md)
Main shell and generic reusable controls live under scenes/main and scenes/shared; feature screens/controllers/cards/rings and corresponding scenes live in scripts/features/<feature>/ui. A screen coordinates interaction/navigation, controller (only when needed) maps commands/snapshots to view state; reusable components display data and emit intents. No gameplay or save logic in any UI script. Connect/disconnect signals at lifecycle boundaries; avoid duplicate subscriptions. Follow script size review in CODE_QUALITY.md; maintain UI_DESIGN.md visual tokens and DATA_DESIGN.md TRES contract.

## Localization (EN/VI)
Read `LOCALIZATION.md` before implementing or modifying any player-facing text. It defines the bilingual glossary, localized title Vực Thẳm Vô Tận, and UI implementation and acceptance rules. Implement the foundation in AS-009 unless separately authorized. Keep game IDs, formulas and save schema unchanged.

## MVP2 design reference (do not enable in MVP1)
Follow MVP2_DESIGN.md V4/ROADMAP. Approved concept is the mandatory visual baseline, with the ~80% qualitative target and core style constraints above. Keep the V9 Ấn Đồ bezel, ornate silver-violet trim, serif Vietnamese typography, cosmic nebula background, clean transparent artwork, five fixed footer icons (no sixth). Use the 14 owner-approved V4 portraits in `art/mvp2/concepts/v4/` and their manifest; older mixed mockups are art reference only. Numeric mockup examples not data.
- AS-013: bottom-left Siêu Việt icon in the Rune orbit. Keep the sealed icon disabled with an accessible TS10 description; unlock at TS10 of the cycle or after the first Breakthrough. Once unlocked, open Thiên Phú in a separate full-screen safe-area page with four equal parallel Cổ Ấn columns with four vertically connected icon-only nodes per branch (all 16 visible), text-only points, respec and one selected node comparison. X and Back return to the selected Rune. Soul Hall retains Cơ bản, Cộng Hưởng and Linh Trận. For unlocked Runes after Siêu Việt, the highest active Tinh Thông laurel wraps the bottom half of the overview-list portrait, never the orbit icon, and appears alongside level and Ascension in the detail. The detail control opens a compact centered milestone popup. Use the neutral glyph in detail below the first configured mastery milestone.
- Dị Điểm screen: two equal wallets Dị Chất and Nguyên Năng without redundant currency names, same amount baseline, tap tooltip for name and values. Header +reward before Hợp Nhất, +/s after, Nguyên Năng rate, Khuếch Đại từ Nguyên Năng detail (actual amount, rate, multiplier). Subtabs Dị Điểm | Dị Điểm Đồ | Tịnh Hóa | Phân Thân. Đột phá CTA eligibility and reset confirmation; after Hợp Nhất disable CTA / badge Đã Hợp Nhất; Tinh Hoa continues increasing and is not consumed for passive Dị Chất. Milestone permanent Đồ benefits and unlocks. Keep screen available after lower loop reset.
- Tịnh Hóa: top-down Tinh Giới IV, Tinh Vân III, Tinh Cầu II, Tinh Thể I, Nguyên Năng. Four individually recognizable cosmic sprites; flowing alchemical transfer glyphs instead of generic simple arrows; owned count, actual output/s, cost with Dị Chất icon.
- Phân Thân: five cards Luyện Ấn, Thăng Hoa, Tái Sinh, Hồn Điện, Thiên Phú; milestone and chain seal state, price icon/amount vs Bật/Tắt, rebirth threshold field and shop/talent build priority. No repeated 'Phân Thân' prefix or redundant heading. Nguyên Năng spending warning by three-column quote, settings preference.
- Thiên Thực: no extra footer; contextual navigation within higher layer, three subtabs Dị Vực|Trang Bị|Cổ Vật. Dị Vực lists Huyết Vực/Hàn Vực/Hư Không Giới/Đang phát triển. Five stages 50–10–100–5–1; tier icons, victory shield, swords while battling, seal pending. Enemy art, HP, DPS, Vàng/kill/min/current farm, Mật Ấn and elite/guard/boss Cổ Phù drops, 3 rune team, explicit farm/retry/boss.
- Trang Bị: six equipment slots; F–SSS grade articulated by color and label, contextual Mật Ấn and Linh Năng/Vàng, chest level and XP, actual drop odds, draw button price icon. Inventory and three-column DPS/stat compare with equip/dismantle; no accidental sacrifice equipped item. Chest upgrade quote threshold/XP consumed and gold cost.
- Cổ Vật: 5 common per region (15 total; purchase/upgrade with Vàng), 10 rare summon with Cổ Phù, 3 boss first-clear, owned/level/cap, separate first-clear; Tối Thượng after MVP2. Show Cổ Phù balance/cost and actual odds/eligible pool/pity progress, first ownership vs duplicate +mảnh of same artifact distinctly, rare cards show per-item fragment owned/required and upgrade state (no Vàng). Never reuse Mật Ấn icon for Cổ Phù. Use stable approved icon mapping, new Cổ Phù/fragment art requires separate visual approval. Hiến Tế comparison cap, level reset, effects and bonus, confirm/cancel. Do not show unsupported features as unlocked.
- Resource headers contextual; preserve fixed footer order/hit targets. All state tooltips and warnings live from domain snapshots/quotes.

## Shared three-column detail and confirmation tables (all features)
- Any action preview, detail/upgrade comparison, reset, summon cost, or changed stat list uses one reusable table component: column 1 stat or content label (header deliberately blank), column 2 **Hiện tại / Current**, column 3 **Mới / New**. Allow multiple rows and wrap long localized labels, align numeric columns consistently. Pure informational detail without hypothetical new state uses a neutral em dash in the New cell; never fabricate a prediction.
- Current values use neutral high-contrast text. In the New column actual numerical increases use bold saturated green plus ↑, decreases bold saturated red plus ↓; equal values remain neutral. For semantic state changes use explicit text/icon, not color alone; do not classify a decrease as numerically increasing just because it is beneficial. Establish reusable semantic tokens; ensure readable contrast on the void panel. Do not flash colors merely because the value ticks upward over time.
- All data comes from actual domain snapshot/command quote, not hardcoded concepts; compare BigNumber values without lossy conversion and preserve authoritative action checks. Keep the concise reset retain/loss summary, warnings and confirm/cancel actions. Show no Mastery counters before TS10 in the cycle or the first Breakthrough. For narrow viewports wrap and scroll only within the popup's safe content region; retain compact close glyph, 44–48 touch area, accessible labels, focus and outside-tap behavior.
- Apply the standard to existing Ascension/Rebirth details through a separate approved MVP1 UI task; future Dị Điểm, Tịnh Hóa, Phân Thân, Trang Bị, Cổ Vật, Hiến Tế and other features reuse it. Do not alter gameplay/price/save to display a comparison.
- Phân Thân purchase warning says spending current Nguyên Năng decreases Khuếch Đại; show both before/after, price and relevant ownership. Checkbox “Không hiện lại cảnh báo này” default unchecked, suppress only after confirmed successful purchase. Settings key/value “Cảnh báo tiêu hao Nguyên Năng” [Bật/Tắt] can restore it; cancellation/failed purchase changes neither resource nor preference. Toggling changes presentation only, not validation. Body after unlock: omit duplicate title/count, unlocked sentence, “Triệu hồi bằng Nguyên Năng”, redundant footer statements; five fixed cards, Nguyên Năng price if unowned, Bật/Tắt if owned, Tái Sinh reward threshold editable only once owned. Before unlock show the applicable 3/5/7 Đột Phá milestone.

## MVP1 V10 compact controls

Follow the [approved reference manifest](art/mvp1/concepts/v10/README.md). Prioritize gameplay stability, layout, original icon art and frame treatment for roughly 80% qualitative resemblance. The shared nebula can vary slightly from the boards.

- Put the two wallets in equal frames above a single three-segment stats rail. Reserve space for live income and the eligible Rebirth reward. Fit compact scientific values with their units. Keep full values and distinct explanations in the five tappable notes.
- Use the compact header/icon and shared × for notes, settings and the offline report. Put labels on the left and their values on the right. The offline report uses the established offline and Essence icons, elapsed time and the credited amount. Use compact visible button faces with 44–48 logical-pixel touch targets and themed keyboard/controller focus. Clear transient pointer focus after touch.
- Keep ten evenly spaced Runes and the central halo. Direct production trails into the core. A warm gold circlet with four cardinal diamonds identifies the selected Rune. Each sealed Rune or feature icon uses the same silver-violet X-chain overlay and center clasp. Open the overlay immediately on unlock with reduced motion. Use the bright awakening art when the real Rebirth preview permits the core action, including a static bright state with effects off.
- The Rune card places name, level chevrons and Ascension lotus on one line, followed by Power, cycle time, a slim progress track and compact actions. Keep the actual unlock quote and action eligibility. Affordability has no extra status line on open Runes.
- The footer has one frame and four original icon-only destinations. Gate the integrated Resonance and Soul Hall icons on first Rebirth. Place one thin violet line under the active icon.
- Preserve row identity and confirmation geometry while production updates live comparisons. Ascension uses the three-column table with a group separator and semantic delta arrows. Rebirth shows the current and following TS, one live reward when eligible, separated conditions and milestone rows, and a compact reset/keep frame. Both use compact Cancel, confirm and × buttons.
- Soul Hall shows compact separated rows in one scrollable list. The stone-and-amount price target purchases directly. The item row displays the live effect, level and price.
- In Resonance, seal each locked endpoint independently. Use the linked/broken chain action and a visible active flow. New pairs require both endpoints to be open. Previously saved and retained dormant pairs can be disconnected. Show up to two active-effect chips at the upper corners of the orbit, each with its original Rune art and an interactive effect note.
- Settings keep effective language, persisted effects, a motion hint and the actual build version in one shared frame.

Review representative actual Godot screens once after the coherent batch. Correct interaction blockers and material layout, artwork or frame mismatches.

## MVP1 V11 antique seals

Use the [approved V11 source images and asset map](art/mvp1/concepts/v11/README.md). The hourglass shown as Thời Ấn on the board is Tuế Ấn / Age Rune in the game. Nguyệt Ấn / Moon Rune and Nhật Ấn / Sun Rune use the crescent and sun seals. Each Rune's shared transparent texture is used in the Array, detail, seal and selected state, resonance rows, and active effect chips and notes.

The transparent Hồn Điện shrine with the blue crystal is shared between the footer and Hồn Điện header. Use V10's silver-violet X-chain before the first Tái Sinh. Carry forward the V10 layout and frames, with fine section lines and a dark violet backdrop that keeps live text and artwork readable.


## MVP1 V12 shared compact metrics

Reuse the [V10 approved boards](art/mvp1/concepts/v10/README.md) for Header B, Notes A, Rune Detail C, Ascension C and Settings A. Use the [V11 seals and shrine](art/mvp1/concepts/v11/README.md), the silver-violet nine-slice trim, dark violet nebula and fine dividers from the shared theme. Keep the qualitative visual target and portrait safe-area checks above.

| Component | Logical-pixel metrics |
| --- | --- |
| Stat rail | 36 px visible frame around 44 px touch rows. Icons up to 24 px and centered 22 px dividers. All three notes retain separate actions and values. |
| Ấn Đồ | Same 36 px frame and 44 px row. The counter and all four buy modes share a centerline. Mode targets are at least 48 × 44 px with 26 px faces. Active-effect chips occupy 48 × 44 px targets at opposite upper corners of the orbit. |
| Rune detail | 18 px slots for the transparent option C chevrons and lotus. Name and stats share a baseline, then Power and cycle time, an 8 px track, and 44–48 px action targets. |
| Offline | Shared modal frame, 12 px padding, 20 px loading bar and progress from committed simulation steps. The report uses a 41 px icon, 16 px single-line title and 48 px dismiss target. Keep the title, elapsed time and credited amount legible in VI and EN. |
| Settings | Right-aligned 112 × 44 px language dropdown and two 56 × 44 px effects targets. Both rows use 26 px button faces and 44 px interactive heights. |

### V12 Rune Array states

Use the [approved V12 state board](art/mvp1/concepts/v12/README.md). Scale the visible medallion, rim, selection ring and chains to 95% about the existing center. Retain the responsive circular touch bounds (minimum 48 logical px), equal 36° spacing and the four-point gold selection ring.

- A sealed Rune keeps its X-chain and violet clasp. Apply the shared emerald success tint to the chain links only when the current unlock quote permits purchase. Keep the silver-violet chain otherwise. The accessible names distinguish both states.
- The historical V12 orbit lotus is superseded by Ấn Đồ V2; capped Rune rows offer the guarded Ascension action instead.
- Each active Resonance pair gets two color-coded crossed strands between the medallion edges. They use a 9–21 px curve excursion and moving highlights when effects are on. With effects off, the strands and seals remain visible in their static states while decorative processing stops. Retain each Rune’s production trails to the core.


## MVP1 V13 playtest corrections

- Center each main-tab icon and title as one group in a stable 48 px header. Trailing controls have their own slot at the right. The Ấn Đồ counter and purchase modes keep their toolbar alignment.
- Preserve the 36 px toolbar frame and 48 × 44 px buy targets with 26 px faces. Inset the controls 11 px from the sides. The Rune card places the name, original chevrons and lotus next to each other on one fitted line with a compact gap and a stable height.
- The shared close control centers the glyph in a 24 × 24 px themed face inside a 48 × 48 px target. Clear pointer focus while keeping keyboard and controller focus available. The offline report offers **Nhận thưởng / Claim** beneath the credited amount. Claim and × both acknowledge the same committed report.
- Keep the Soul Hall rows compact, with the level following the item name inline, a single effect line and a compact stone and price face inside the purchase target. Each row displays its live quote.
- Keep the original metallic trim and the dark fill inside each nine-slice frame. Preserve transparency outside the trim. Fade local nebula layers into the shared backdrop at their edges.
- Place the first compact effect chip at the upper-left orbit edge and the second at the upper-right on the same baseline, with two Rune icons per chip and 48 × 44 px targets. Keep the pair name and full bonus in the tap note and accessibility text. Each producing Rune sends one soft strand toward the core. Each active pair has two colored multi-turn strands between its medallions. Reduced motion keeps the strands visible and static.

## Shared popup conventions

Apply the [V14 popup and status layout](UI_IMPLEMENTATION_SPEC.md#shared-popup-and-status-layout-v14-reuse-in-mvp2) to MVP2. Use matching live icons, compact titles, clear reset consequences and confirmation for resets. Display direct upgrades and their prices inline. Keep status art and placement aligned with the approved concept.

Use the [V14 page, progress and amount conventions](UI_IMPLEMENTATION_SPEC.md#v14-page-progress-and-amount-conventions) for the nested tab frames, compact rows, footer corners, progress effects and idle notation.

## MVP2 0.2.0 compact subtabs

- Use the approved Dị Điểm launcher avatar for 0.2.0 (Android version code 9). Hồn Điện has three compact subtabs styled like Thức Tỉnh. Cơ bản holds the four original upgrades, Cộng Hưởng the three purchasable pair permissions, and Linh Trận the two purchasable diagrams. Show original item icons, state and quoted prices inline. Use 56 logical px rows and shared diamond dividers. Keep Băng–Lôi available from cycle TS2 and preserve each item’s own gate and legacy rights.
- Secondary navigation uses text captions and the existing selected frame. A locked tab has a muted caption, the shared X-chain seal and a localized accessible gate description. Disable locked tabs and fall back to the first available tab when the current cycle changes. Thức Tỉnh gates Linh Trận at TS3 and Tinh Luyện at TS6. Hồn Điện gates Cộng Hưởng at TS1 and Linh Trận at TS3. Keep the item-level quotes and prices. The Rebirth core opens the common milestone list.
- Apply the established insets to all framed content. Compact surfaces reserve 12 logical px of total content padding, 6 on each opposing edge, with the shared 16 px panel spacing and 11 px horizontal / 6 px vertical compact action margins where those styles apply. Labels, buttons and icons stay inside the rails. Keep 44–48 px targets and 56 px rows where applicable. Fit or wrap VI and EN copy within its own column, and use scrolling as a fallback for short safe areas or larger text. A normal TS6 portrait shows the Tinh Luyện action without scrolling. The gain cell exposes its current-cycle Ascension condition through its tooltip and accessibility description. Below the detail frame, add the centered short “Hiệu lực sau Thăng Hoa” hint using the shared unframed OrnamentalTextSeparator with a rule on each side.

- When the live Rebirth quote meets all current MVP2 requirements, replace the central crystal with the approved B — Tái Sinh Tinh Hoa icon (four violet-white crystalline petals and golden trim). Keep the original core footprint, gentle glow and no added outside ring. Effects off shows the ready icon at steady brightness. Restore the original crystal immediately when any requirement fails or Rebirth commits.


### Post-AS-014 compact UI owner decisions

The approved header A replaces the former side-by-side resource cells: Essence balance/income then three production factors inside one common frame; Soul Stone occupies only the left half of the next row and the right half stays empty until another resource is introduced. Use the post-AS-014 compact metrics in UI_IMPLEMENTATION_SPEC.md. Display resource amounts and income with up to one decimal place, preserving simulation precision. Keep Rune selection distinct from thin state rings and show the Mastery laurel around the lower half of the overview-list portrait, not on the orbit. Sealed formation slots never show a green match frame; eligible neighboring correct slots connect horizontally. Scrollable content supports dragging its passive margins rather than requiring the scrollbar. Dị Điểm uses the shared active/disabled purple action style and no redundant rim around hero art.

### Ấn Đồ V2 approval (after AS-014A)
The Rune page uses a compact orbit above a fixed-heading scroll list of ten Rune summaries. Use the approved silver-violet frames, icon-only column headings and compact mode buttons; show amber Ascension instead of the purchase price at cap. Selection opens a Rune detail popup, with attained Mastery around the lower half of the list portrait, no badge or Ascension-ready overlay on the orbit. Locked subtabs stay the same size as open subtabs with an inset seal and centered captions. GM input placeholders are empty. See the post-AS-014A specification in UI_IMPLEMENTATION_SPEC.md. Dị Điểm polish is deferred.
