# Abyssal Singularity — MVP2 art kit: Huyết Ngục

**Status:** Art concept for Huy's review; after approval, integrate these standalone visual assets in the future MVP2 work. No game mechanics, balance, save keys, code, or runtime feature is defined by this pack. Do not enable the Abyss tab in MVP1 by shipping art alone.

## Asset map

| File (relative to project root) | Intended visual use |
|---|---|
| `assets/abyss/regions/huyet_nguc/cover.png` | Huyết Ngục region cover; can also serve as empty arena background for independent sprites |
| `assets/abyss/regions/huyet_nguc/guard_encounter.png` | Approved panoramic ordinary enemy encounter card (character baked into scene; do not add the same sprite over it) |
| `assets/abyss/regions/huyet_nguc/king_encounter.png` | Approved Blood King encounter card (character baked into scene) |
| `assets/abyss/enemies/huyet_nguc/huyet_ve.png` | Huyết Vệ — ordinary enemy, transparent static idle sprite |
| `assets/abyss/enemies/huyet_nguc/huyet_ve_tinh_anh.png` | Huyết Vệ Tinh Anh — elite, transparent static idle sprite |
| `assets/abyss/enemies/huyet_nguc/huyet_ky_si.png` | Huyết Kỵ Sĩ — proposed mini-boss, transparent static idle sprite |
| `assets/abyss/enemies/huyet_nguc/huyet_vuong.png` | Huyết Vương — region boss, transparent static idle sprite |
| `assets/abyss/relics/huyet_tam.png` | Huyết Tâm — transparent relic icon |
| `assets/abyss/relics/huyet_tam_showcase.png` | Larger relic preview/detail illustration, not a second relic |
| `assets/ui/icons/gold.png` | Vàng (Gold) — transparent resource/shop icon |
| `assets/ui/icons/nav_abyss.svg` | Vực Thẳm footer icon, scalable vector (active/disabled styles controlled by theme) |

Scene images are 768×512 RGB PNG. Enemy sprites are 512×512 RGBA PNG with transparent margins and consistent bottom anchoring; resource/relic icons are 256×256 RGBA PNG. No baked text, numbers or HP bars. SVG is standalone and has 96×96 viewBox. Existing rune/soul shop/resonance art stays unchanged.

## Integration guidance (when MVP2 is authorized)

- Use feature-owned visuals/TRES referencing Texture2D; don't embed balances, resource amounts, HP, hitboxes or progression in textures. Keep data IDs and EN/VI labels finalized separately per DATA_DESIGN, LOCALIZATION and MVP2_DESIGN.
- For the vertical slice, use either approved precomposed scene artwork or independent enemy sprites over the region background. Reserve sprite animations, hit flashes and glow for runtime presentation; no spritesheet animation is implied.
- Use icon-only Vực Thẳm footer and compact contextual Vàng chip. Display enemy HP, stage/farming flags, Vàng reward and manual retry as live Controls. Use actual safe area, readable touch targets and reduced motion.
- Relic icon identifies the same object as the showcase image. Buy/upgrade/hiến tế are UI actions only; values in concept screens are illustrative, not approved balance. Do not hardcode.
- Content names Huyết Vệ Tinh Anh, Huyết Kỵ Sĩ and sprite variant assignments are proposed; adapt localized labels during author review. Hàn Vực and Vực Hư Không remain future regions, no new region art or challenge content included.
- Validate imports, transparency, responsive display and asset mapping before enabling. No audio, gameplay code or resource configuration is supplied.

## Stage icon kit (MVP2 prototype refinement)

All six PNGs under `assets/abyss/ui/stage_icons/` have transparent 256×256 canvases: `normal.png` (Quái), `elite.png` (Tinh Anh), `mini_boss.png` (Tiểu Thủ Lĩnh), `boss.png` (Thủ Lĩnh), `cleared.png` (achievement/defeated shield with check), and `battling.png` (two crossed swords). In the stage tree render one icon per node, keep the numeric stage label. A cleared node uses the cleared badge, the currently active fight/farm node uses the crossed swords (active takes precedence over previously cleared); an unattempted or waiting node uses the corresponding tier icon, with state text/visuals where needed. Do not show tier-name text below the stage node; provide localized accessible name/tooltip including original type and state, and do not rely on color alone. Farm and manual-retry behavior remains as specified in MVP2_DESIGN.md. Stage count and reward numbers in previews are examples only.

## Additional staged region and common relic art
- Hàn Vực `regions/han_vuc/cover.png`, `regions/han_vuc/bang_de_encounter.png` (Băng Đế; revised display name).
- Vực Hư Không `regions/vuc_hu_khong/cover.png`, `regions/vuc_hu_khong/hu_khong_chi_chu_encounter.png`.
- Ordinary relic art `relics/common/{huyet_phu,linh_vu,kim_an,hac_tinh}.png` are four of the 15 planned ordinary shop relics. Huyết Tâm remains separate first-clear reward. Hắc Tinh effect proposed Tinh Hoa/second, not the old mockup text. The remaining eleven common icons are pending review.
- All existing paths in this README indicate intended runtime paths, while the staged deliverables live under `art/mvp2/assets`. Do not introduce gameplay config in this PR.
