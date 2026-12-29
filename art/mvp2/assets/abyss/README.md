# Abyssal Singularity — MVP2 art kit: three regions

**Status:** Reviewed and approved standalone art for future MVP2 work; staged only. No game mechanics, balance, save keys, code, or runtime feature is defined by this pack. Do not enable the Abyss tab in MVP1 by shipping art alone.

## Asset map

| File (relative to project root) | Intended visual use |
|---|---|
| `assets/abyss/regions/huyet_nguc/cover.png` | Huyết Vực region cover; can also serve as empty arena background for independent sprites |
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
- Use contextual Thiên Thực subpage (Dị Vực, Trang Bị, Cổ Vật); keep five fixed footer destinations with no extra Vực Thẳm footer. Display enemy HP, stage/farming flags, Vàng reward and manual retry as live Controls. Use actual safe area, readable touch targets and reduced motion.
- Relic icon identifies the same object as the showcase image. Buy/upgrade/hiến tế are UI actions only; values in concept screens are illustrative, not approved balance. Do not hardcode.
- Content names Huyết Vệ Tinh Anh, Huyết Kỵ Sĩ and sprite variant assignments are proposed; adapt localized labels during author review. Hàn Vực and Hư Không Giới have staged art, but remain future runtime regions.
- Validate imports, transparency, responsive display and asset mapping before enabling. No audio, gameplay code or resource configuration is supplied.

## Stage icon kit (MVP2 prototype refinement)

All six PNGs under `assets/abyss/ui/stage_icons/` have transparent 256×256 canvases: `normal.png` (Quái), `elite.png` (Tinh Anh), `mini_boss.png` (Hộ Vệ), `boss.png` (Thủ Lĩnh), `cleared.png` (achievement/defeated shield with check), and `battling.png` (two crossed swords). In the stage tree render one icon per node, keep the numeric stage label. A cleared node uses the cleared badge, the currently active fight/farm node uses the crossed swords (active takes precedence over previously cleared); an unattempted or waiting node uses the corresponding tier icon, with state text/visuals where needed. Do not show tier-name text below the stage node; provide localized accessible name/tooltip including original type and state, and do not rely on color alone. Farm and manual-retry behavior remains as specified in MVP2_DESIGN.md. V4 five nodes: Quái, Tinh Anh, Quái, Hộ Vệ, Thủ Lĩnh (50/10/100/5/1); example older screenshots no longer authoritative. Keep existing sprite filenames/IDs. V4 Cổ Vật rare/gear and remaining concept actions need new approved art.

## Additional staged region and common artifact art
- Hàn Vực `regions/han_vuc/cover.png`, `regions/han_vuc/bang_de_encounter.png` (Băng Đế; approved ice-bow design).
- Hư Không Giới `regions/vuc_hu_khong/cover.png`, `regions/vuc_hu_khong/hu_khong_chi_chu_encounter.png`.
- Hàn Vực sprites: `enemies/han_vuc/bang_ve.png` (Băng Vệ), `enemies/han_vuc/bang_ve_tinh_anh.png` (Băng Vệ Tinh Anh).
- Hư Không Giới sprites: `enemies/vuc_hu_khong/anh_ve_hu_khong.png` (Ảnh Vệ Hư Không), `enemies/vuc_hu_khong/hu_khong_ve_tinh_anh.png` (Hư Không Vệ Tinh Anh).
- All 15 ordinary artifact icons are grouped below. Huyết Tâm, Băng Phách and Hư Vô Chi Nhãn remain separate first-clear rewards. The ordinary artifact names and effects below are proposed content; final IDs, pricing, effects and balancing require the AS-012 contract/initial values with minimal safety checks, then AS-021/024 measured balance review.

| Unlock gate | Ordinary relic icons (under `relics/common/`) |
|---|---|
| Huyết Vực open | `huyet_phu.png` Huyết Phù (DPS), `linh_vu.png` Linh Vũ (speed), `kim_an.png` Kim Ấn (Gold), `hac_tinh.png` Hắc Tinh (Essence/sec), `huyet_chau.png` Huyết Châu (Essence/cycle) |
| First-clear Huyết Vương | `bang_nha.png` Băng Nha (DPS), `han_vu.png` Hàn Vũ (speed), `ngan_chuong.png` Ngân Chương (Gold), `suong_ngoc.png` Sương Ngọc (Essence/sec), `bang_lien.png` Băng Liên (Essence/cycle) |
| First-clear Băng Đế | `hu_khong_phu.png` Hư Không Phù (DPS), `tinh_vu.png` Tinh Vũ (speed), `thien_kim_an.png` Thiên Kim Ấn (Gold), `tu_tinh.png` Tử Tinh (Essence/sec), `hach_hu_vo.png` Hạch Hư Vô (Essence/cycle) |

Opening a group does not grant the items; every ordinary artifact is bought/upgraded using Vàng. No gameplay config or stats are supplied.
- All existing paths in this README indicate intended runtime paths, while the staged deliverables live under `art/mvp2/assets`. Do not introduce gameplay config in this PR.

## Approved supplemental boss art
- `enemies/han_vuc/bang_ky_si.png` Băng Kỵ Sĩ (mini-boss), `enemies/han_vuc/bang_de.png` Băng Đế (boss, holding an ice bow). `regions/han_vuc/bang_de_encounter.png` is revised to match the bow design.
- `enemies/vuc_hu_khong/hu_khong_ky_si.png` Hư Không Kỵ Sĩ (mini-boss), `enemies/vuc_hu_khong/hu_khong_chi_chu.png` Hư Không Chi Chủ (boss).
- `relics/bang_phach.png` Băng Phách (frozen soul crystal, previously named Băng Tinh), unlocked on Băng Đế first-clear; `relics/hu_vo_chi_nhan.png` Hư Vô Chi Nhãn, unlocked on Hư Không Chi Chủ first-clear. Both are unique boss relics, excluded from the 15 common artifact pool.
- All four new sprites are transparent 512×512; both icons are transparent 256×256; the replacement encounter is RGB 768×512. No damage, mechanics, timing or balance constraints are implied by art.
