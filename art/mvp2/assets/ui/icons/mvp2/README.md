# MVP2 progression UI — reviewed art staging

All 15 independent PNGs are 256×256 RGBA. These are approved **visuals**, not finalized game contracts. Mirror to runtime `res://assets/ui/icons/mvp2/` only in the relevant approved AS. Use stable feature IDs and runtime localized labels, no data or stats in artwork. Art is ignored by MVP1 Godot import.

| File | Proposed display label / purpose | Task |
|---|---|---|
| transcendence.png | Siêu Việt / Transcendence | AS-013 |
| talent_destruction.png | Hủy Diệt / Destruction (gain branch) | AS-013 |
| talent_chronomancer.png | Thời Không / Chronomancer (speed branch) | AS-013 |
| talent_necromancer.png | Linh Hồn / Necromancer (soul branch) | AS-013 |
| talent_architect.png | Kiến Tạo / Architect (resonance/exponent) | AS-013 |
| talent_point.png | Điểm Thiên Phú / Talent Points | AS-013 |
| singularity.png | Dị Điểm / Singularity; dedicated footer icon immediately before Settings | AS-014 |
| dark_matter.png | Vật Chất Tối / Dark Matter | AS-014 |
| energy.png | Năng Lượng / Energy | AS-015 |
| abyss_core_1.png | Lõi Vực Thẳm I / Abyssal Core I | AS-015 |
| abyss_core_2.png | Lõi Vực Thẳm II / Abyssal Core II | AS-015 |
| abyss_core_3.png | Lõi Vực Thẳm III / Abyssal Core III | AS-015 |
| abyss_core_4.png | Lõi Vực Thẳm IV / Abyssal Core IV | AS-015 |
| automation.png | Tự Động Hóa / Automation | AS-016 |
| eclipse.png | Thiên Thực / Eclipse | AS-017 |

AS-012 must review labels, unlock gates, actual effects/coefficients and prices before implementation. Lõi icons deliberately omit Roman numerals; draw tier I–IV as localized text in Godot. The existing IV→III→II→I→Energy chain is unchanged; the icons do not define production quantities. Match established dark fantasy icon-only nav and resource style, use tooltips/accessibility labels and reduced motion. Keep the fixed five footer destinations in UI_DESIGN.md; Singularity uses this icon with lock before 10 Rebirths. Core/Energy icons use dedicated Singularity header/body once implemented. No extra footer tabs.
