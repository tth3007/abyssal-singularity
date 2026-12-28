# MVP2 art staging — Vực Thẳm Vô Tận

Art & visual references approved for preparing MVP2; **not yet enabled in gameplay**. This directory has `.gdignore` so Godot does not import these files as MVP1 runtime resources or add them to MVP1 APK. Under `assets/` each path is mirrored to its intended project runtime path; when the corresponding MVP2 feature is approved, copy selected files into runtime `res://assets/...`, import and map via TRES under DATA_DESIGN.md. Do not enable new tabs or code only because art is present.

- `assets/abyss/`: Huyết Ngục cover and encounters; four independent transparent enemy sprites, Huyết Tâm icon/showcase, six stage/status icons; future Hàn Vực cover and Băng Đế encounter; Vực Hư Không cover and Hư Không Chi Chủ encounter; first four ordinary relic icon assets (Huyết Phù, Linh Vũ, Kim Ấn, Hắc Tinh).
- `assets/ui/icons/`: Vàng and icon Vực Thẳm. See [detailed asset map](assets/abyss/README.md).
- `concepts/`: compact approved direction for exploration, stage counters, combat, region and store/relic UX. Pictures have illustrative names/amounts and some earlier stage-count examples: **MVP2_DESIGN.md V3 supersedes earlier screenshot numbers, Băng Ma and 5-node map examples.** Never bake labels or numbers into the UI from a screenshot.
- Future art still being prepared separately: ordinary and elite sprites for Hàn Vực + Vực Hư Không and remaining 11 ordinary relic icons. Expected 15 ordinary relics, five unlocked at each map milestone. Separate owner review before integrating new art. Boss scene illustrations already present; other required variants and first-clear relic art may be added after approval.
- No config, save migration, code or gameplay balance here. Use model routing and roadmap gates before enabling any feature.
