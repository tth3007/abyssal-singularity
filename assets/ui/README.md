# Approved MVP1 UI art — Vực Thẳm Vô Tận

Original AI-generated concept by OpenAI Image Generation, 2026-12-28, created for Abyssal Singularity using the project's own approved Rune icon reference. No outside game assets were reused. The approved concept was mechanically cropped into the separate PNG files below, with near-black opaque backgrounds. These are presentation assets for AS-009, not gameplay configuration or a finished UI. All labels, amounts, progress and actions must remain live Godot Controls and localized text.

## Icons

Each PNG is 256 × 256. Use scalable TextureRect/Texture2D alongside the live control text (keep aspect ratio and provide an accessible name; do not encode state using color alone).

| File under assets/ui/icons/ | English | Vietnamese | Use |
|---|---|---|---|
| essence.png | Essence | Tinh Hoa | Resource header |
| soul_shards.png | Soul Shards | Mảnh Hồn | Resource header, Soul Shop and Rebirth preview |
| ascension.png | Ascend | Thăng Hoa | Ascension action and preview |
| rebirth.png | Rebirth | Tái Sinh | Rebirth action and confirmation |
| soul_shop.png | Soul Shop | Tiệm Linh Hồn | Navigation and shop header |
| resonance.png | Resonance | Cộng Hưởng | Navigation; interaction per AS-010 |

Rune icons are already mapped through RuneVisualRepository under assets/runes/icons/; do not duplicate or redraw them.

## Decorative frames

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

The footer uses the approved transparent 256×256 `icons/nav_runes_fantasy.png` and `icons/nav_settings_fantasy.png` alongside the existing Soul Shop and Resonance artwork.
