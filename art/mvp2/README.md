# MVP2 art staging — Vực Thẳm Vô Tận

Art & visual references approved for preparing MVP2; **not yet enabled in gameplay**. This directory has `.gdignore` so Godot does not import these files as MVP1 runtime resources or add them to MVP1 APK. Under `assets/` each path is mirrored to its intended project runtime path; when the corresponding MVP2 feature is approved, copy selected files into runtime `res://assets/...`, import and map via TRES under DATA_DESIGN.md. Do not enable new tabs or code only because art is present.

- `assets/abyss/`: Huyết Ngục cover and encounters; four independent transparent enemy sprites, Huyết Tâm icon/showcase, six stage/status icons; future Hàn Vực cover and Băng Đế encounter; Vực Hư Không cover and Hư Không Chi Chủ encounter; four additional independent ordinary/elite enemy sprites across the two later regions; all 15 ordinary relic icons.
- `assets/ui/icons/`: Vàng and icon Vực Thẳm. See [detailed asset map](assets/abyss/README.md).
- `concepts/`: compact approved direction for exploration, stage counters, combat, region and store/relic UX. Pictures have illustrative names/amounts and some earlier stage-count examples: **MVP2_DESIGN.md V3 supersedes earlier screenshot numbers, Băng Ma and 5-node map examples.** Never bake labels or numbers into the UI from a screenshot.
- All 15 ordinary relic icons and the additional four ordinary/elite enemy sprites are approved and staged. Five ordinary relics unlock at each map milestone, with purchase/upgrade using Vàng. Boss scene illustrations are already present; other needed variants and first-clear relic art may be added after separate approval.
- No config, save migration, code or gameplay balance here. Use model routing and roadmap gates before enabling any feature.
