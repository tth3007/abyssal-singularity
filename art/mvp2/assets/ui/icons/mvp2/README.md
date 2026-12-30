# MVP2 progression UI — reviewed art staging

All 15 independent PNGs are 256×256 RGBA. These are approved **visuals**, not finalized game contracts. Mirror to runtime `res://assets/ui/icons/mvp2/` only in the relevant approved AS. Use stable feature IDs and runtime localized labels, no data or stats in artwork. Art is ignored by MVP1 Godot import.

| File | Proposed display label / purpose | Task |
|---|---|---|
| transcendence.png | Siêu Việt / Transcendence | AS-013 |
| talent_destruction.png | Phá Diệt / Destruction (gain branch) | AS-013 |
| talent_chronomancer.png | Thời Không / Chronomancer (speed branch) | AS-013 |
| talent_necromancer.png | Hồn Sư / Necromancer (soul branch) | AS-013 |
| talent_architect.png | Sáng Thế / Architect (resonance/exponent) | AS-013 |
| talent_point.png | Điểm Thiên Phú / Talent Points | AS-013 |
| singularity.png | Dị Điểm / Singularity; dedicated footer icon immediately before Settings | AS-014 |
| dark_matter.png | Dị Chất / Singular Matter | AS-014 |
| energy.png | Nguyên Năng / Primal Energy | AS-015 |
| abyss_core_1.png | Tinh Thể I / Crystal I | AS-015 |
| abyss_core_2.png | Tinh Cầu II / Star Orb II | AS-015 |
| abyss_core_3.png | Tinh Vân III / Nebula III | AS-015 |
| abyss_core_4.png | Tinh Giới IV / Star Realm IV | AS-015 |
| automation.png | Phân Thân / Echo (existing icon candidate; skill icons reuse Essence, Ascension, Rebirth) | AS-016 |
| eclipse.png | Thiên Thực / Eclipse | AS-017 |

AS-012 must review labels, unlock gates, actual effects/coefficients and prices before implementation. Existing Tịnh Hóa icons deliberately omit Roman numerals; draw tier I–IV as localized text in Godot. The existing IV→III→II→I→Nguyên Năng chain is unchanged; the icons do not define production quantities. Match established dark fantasy icon-only nav and resource style, use tooltips/accessibility labels and reduced motion. Keep the fixed five footer destinations in UI_DESIGN.md; Singularity uses this icon with lock before 10 Rebirths. Tịnh Hóa/Nguyên Năng icons use dedicated Singularity header/body once implemented. Existing filenames and stable runtime IDs remain unchanged; display names follow LOCALIZATION.md. No extra footer tabs.

V4: existing old icons remain archival candidates, replace with approved separate, distinct silhouette Tinh Giới/Tinh Vân/Tinh Cầu/Tinh Thể sprite art when accepted. Additional approved concept assets for Dị Điểm Đồ, Hợp Nhất, Hồn Điện and Thiên Phú Echo, Mật Ấn, Linh Năng, Cổ Phù, per-artifact fragment, chest and equipment are pending. Do not enable new gameplay merely by staging art.
