# Approved MVP1 UI art — Vực Thẳm Vô Tận

Original AI-generated concept by OpenAI Image Generation, 2026-12-28, created for Abyssal Singularity using the project's own approved Rune icon reference. No outside game assets were reused. The approved concept was mechanically cropped into the separate PNG files below, with near-black opaque backgrounds. These are presentation assets for AS-009, not gameplay configuration or a finished UI. All labels, amounts, progress and actions must remain live Godot Controls and localized text.

## Icons

MVP1 icon PNGs are 256 × 256. The AS-012B Thiên Nhãn icon is 512 × 512 with alpha. Use scalable TextureRect/Texture2D alongside the live control text (keep aspect ratio and provide an accessible name; do not encode state using color alone).

| File under assets/ui/icons/ | English | Vietnamese | Use |
|---|---|---|---|
| essence.png | Essence | Tinh Hoa | Resource header |
| soul_shards.png | Soul Stones | Hồn Thạch | Resource header, Soul Hall and Rebirth preview |
| ascension.png | Ascend | Thăng Hoa | Ascension action and preview |
| rebirth.png | Rebirth | Tái Sinh | Rebirth action and confirmation |
| nav_soul_hall.png | Soul Hall | Hồn Điện | Shared navigation and shop header, sourced from the approved V11 shrine |
| nav_awakening.png | Awakening | Thức Tỉnh | AS-012B footer and main Awakening heading. Uses the approved 512 × 512 Thiên Nhãn PNG |
| nav_resonance.png | Resonance | Cộng Hưởng | Two-Rune link artwork for Resonance and pair-related surfaces |
| formation_scroll.png | Formation scroll | Cổ thư Trận Đồ | AS-012B selection row; owner-approved concept A, original OpenAI Image Generation 2026-12-30, transparent 256 × 256 PNG, shown at 28 logical px |
| formation_tu_linh.png | Gathering Array | Tụ Linh Trận | Unframed original 256 × 256 PNG, elemental essence convergence |
| formation_luan_chuyen.png | Circulation Array | Luân Chuyển Trận | Unframed original 256 × 256 PNG, revolving cyan/violet currents |
| formation_ngung_hon.png | Soul Array | Ngưng Hồn Trận | Unframed original 256 × 256 PNG, convergent blue soul crystals |

RuneVisualRepository maps the approved [V11 Rune art](../runes/icons/README.md) to the live UI.

## Decorative frames

`scenes/shared/ornamental_text_separator.gd` pairs the scalable `frames/ornamental_rule.svg` line with `frames/trim_gem.svg` around centered localized text. The same component supports compact framed counts and unframed hints. Selected footer trim reuses the four native nine-slice corners from `NavigationRail`, with the outside patches aligned to the rail perimeter on the first and last tabs. See [UI design](../../UI_DESIGN.md#shared-selected-footer-trim-and-centered-text-ornaments).


Textures are cropped from the approved concept, not pre-sliced nine-patch textures. Keep art proportional and preserve decorative corners and central gems. Use Control containers, Theme/StyleBoxFlat or tested StyleBoxTexture/nine-slice for scalable states; where fixed-aspect artwork cannot fit without distorting a glyph, use a matching scalable frame and retain the texture as design reference. No baked labels/numbers and no hardcoded clickable coordinates.

| File under assets/ui/frames/ | Native size | Intended use |
|---|---:|---|
| rune_card.png | 706×194 | Rune card with left inset for Rune icon; rest for live data |
| resource_bar.png | 728×101 | Resource header / compact stat banner |
| buy_button.png | 364×116 | Purple active purchase/upgrade visuals |
| max_button.png | 337×116 | Gold maximum-level/ready state, with live label |
| dialog.png | 730×506 | Rebirth/offline confirmation or reward modal |

Maintain near-black background, silver antique metal, violet accents; use gold selectively. Test normal, pressed, disabled, locked, maxed, focus and reduced-motion states. Keep text contrast and touch targets at least 48×48 logical units. Use UI_DESIGN.md and LOCALIZATION.md for the AS-009 contracts; verify at 320×568, 360×800, 412×915 and actual Android later. No Vàng/Vật Chất Tối, combat, Di Vật or other MVP2 assets in this batch.


## AS-009/011 compact Rune orbit

The approved V2 transparent center image is `icons/rune_orbit_center.png` (256×256, original asset supplied with the Xiaomi UX review). The Rune screen uses it for presentation. `icons/rune_level.svg` is an original interface glyph for the level label.

`frames/rune_void_trim.svg` is a handcrafted nine-slice frame based on the approved kit’s angular corners and silver-violet metal. The Rune controls use it at compact sizes with live labels.

The V9 footer uses borderless alpha-masked derivatives of the existing rune, chest and gear artwork, with the originals retained. The Resonance footer uses the approved A artwork, resized with alpha preserved. The common Phong Ấn overlay draws overlapping metallic rim links and an arcane seal independently of the source art. A cropped canvas treatment reveals the Essence and Soul Stones silhouettes without their baked square frames. The original artwork stays available for other placements. The chamfered trim and standalone gem provide a scalable frame for wallets, navigation and dialogs. Future features reuse the overlay and provide localized sealed and ready-to-open states. The offline reward uses a separate crescent and hourglass SVG.

## Approved MVP1 V7 additions

`icons/stat_multiplier.png`, `icons/stat_exponent.png` and `icons/stat_speed.png` are the approved transparent 256 × 256 stat icons. Use the purple branching crystal for Khuếch Đại, gold rising crystal for Lũy Thừa and cyan hourglass for Tốc Độ. Keep values and explanations as live, localized text. `backgrounds/rune_orbit_nebula.png` is the approved 512 × 512 RGBA nebula, used by the centered [cover atlas](backgrounds/rune_nebula_cover.tres). The orbit and shell cover their full drawable rectangles with an aspect-preserving crop of the interior clouds. The source artwork carries no UI labels or state.

Use `frames/rune_void_trim.svg` and `res://resources/themes/dark_fantasy.tres` for the shared silver-violet chamfer and corner etching. Preserve the NinePatch corners and stretch the center field. The dark indigo/navy backdrop, understated glow and icon family carry through to future panels, buttons and confirmations. See the [V7 visual direction](../../UI_DESIGN.md#approved-v7-visual-direction) for portrait sizing, safe areas and accessible states.

V8 adds `icons/abyss_core_awakening.png`, the approved transparent Abyss-Core-Awakening art rendered at 256 × 256 for the orbit. The normal crystal remains in use until the authoritative Rebirth preview is ready.


### V9 concept-derived MVP1 artwork

The concept textures isolate lettering-free artwork from the approved V9 Array, Soul Hall / Resonance, and header/dialog references. This includes ten Rune interiors, a bare orbiting crystal, wallet and stat silhouettes, navigation art, nebula fragments, an hourglass, and metallic trim edges. Godot nine-slice styleboxes use isolated bevels and tintable fill surfaces. The Soul Hall foil is a violet treatment of its separate chest icon. The approved transparent Resonance A icon remains in use. Seals are drawn independently of each portrait.

Noto Serif is bundled under the SIL Open Font License 1.1. The font and notice are in [assets/fonts](../fonts). The UI scene renders localized content, current values, focus and interaction independently of these art textures.


## MVP2 AS-013 — Thiên Phú

Godot imports the six approved 256 × 256 icons from `assets/ui/icons/mvp2/`. These PNGs are byte-identical copies of the corresponding originals in `art/mvp2/assets/ui/icons/mvp2/`, which the editor excludes with `.gdignore`. Thiên Phú uses the approved Siêu Việt icon at the orbit entry and in the page heading. The three approved Nguyệt quế PNGs sit in the same folder for the 100, 10K and 1M Tinh Thông tiers. The V4 concept images remain design references. The approved Cổ Ấn colonnade uses a runtime 1024×1024 transparent atlas (talent_co_an_atlas.png), 4×4 cells of 256 px mapped by stable node IDs. The first column is destruction, then chronomancer, necromancer, architect. Draw selection and prerequisite states separately; keep the original six icons for other existing entry/respec uses.
