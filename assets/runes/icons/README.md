# Rune icons — Abyssal Singularity / Vực Thẳm Vô Tận

Original, AI-generated decorative game art created with OpenAI Image Generation on 2026-12-28 for this project. No third-party game art or external source images were used. The four previously approved concept icons were retained; six matching glyphs were generated using that original concept as visual reference. Each PNG was mechanically cropped/resized to 256 × 256, with a near-black opaque backdrop matching the approved concept. No typography is baked into icons.

| Stable ID | EN | VI | Glyph |
|---|---|---|---|
| blood | Blood Rune | Huyết Ấn | Red blood gem |
| flame | Flame Rune | Viêm Ấn | Orange flame |
| light | Light Rune | Quang Ấn | Gold star |
| nature | Nature Rune | Mộc Ấn | Green leaf |
| frost | Frost Rune | Băng Ấn | Cyan crystal |
| storm | Storm Rune | Lôi Ấn | Blue lightning |
| shadow | Shadow Rune | Ảnh Ấn | Violet crescent |
| soul | Soul Rune | Hồn Ấn | Pink spectral wisp |
| time | Time Rune | Thời Ấn | Silver hourglass |
| void | Void Rune | Hư Không Ấn | Violet black hole |

Use `RuneVisualRepository.lookup(rune_id, visual_id).icon` through the existing presentation contract. The Texture2D path is referenced in each `resources/runes/<id>_visual.tres`; JSON, IDs, colors and gameplay formulas are unchanged. AS-009 owns the screen integration (including labels, lock states and accessibility); this asset change does not implement UI.
