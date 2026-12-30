# UI implementation spec

**Purpose:** shared implementation rules for Codex UI work. Read this file together with `UI_DESIGN.md`, `MODEL_ROUTING.md`, the approved concept manifest, and the task’s feature contract. Gameplay state and localized text are authoritative; screenshots are visual references only.

## Source of truth

Use the latest merged `release` Theme and `UI_DESIGN.md` as the final source of truth. PR #36 was still unmerged at the time this snapshot was recorded. Its V12 documents are read-only comparison inputs, not a reason to change `UI_DESIGN.md` here. Reconcile this table when PR #36 merges.

Use Godot `Theme` resources (`.tres`) as shared design tokens, analogous to CSS variables. Reuse the shared StyleBox/StyleBoxTexture classes and components. Nine-slice frames preserve corners; use the configured texture margins instead of stretching the full frame. Reuse the exact approved static orbit nebula source `assets/ui/backgrounds/rune_orbit_nebula.png` through its existing TRES `assets/ui/backgrounds/rune_nebula_cover.tres`; do not substitute a different board crop or regenerate it. Reuse original approved transparent PNG/icon art directly, identified by stable asset IDs in the concept manifest. Never bake a full mockup screenshot into a live screen.

## Verified V12 reference tokens (logical px)

These values were read from PR #36 head `01e993f4f92935af7b9aba74dca49f8df347a2bb` (`UI_DESIGN.md` and `resources/themes/dark_fantasy.tres`), which remained unmerged at this snapshot.

| Token | Verified value |
|---|---|
| Reference viewport | 360 × 800; use responsive containers and safe areas |
| Minimum interactive target | 48 × 48 |
| Spacing scale | 4 / 8 / 12 / 16 / 24 |
| Radius scale | 6 / 10 / 14 |
| Palette | bg #0B0B12; panel #15131C; border #39303F; primary #B68AE8; gold #E2CA96; text #F1EAF8; muted #B1A6BF; success #79BB9D; danger #EF777F |
| Typography | Noto Serif Regular in Theme; body 14–16, labels 12–14, currency 28–32; preserve Vietnamese glyph support |
| Theme defaults | 16; title 20; ResourceValue 30 |
| Shared spacing/margins | VBox separation 12; panel margins 16; compact and action texture margins 8; compact action content left/right 11, top/bottom 6 |
| Stat rail | 36 visible frame; 44 row touch height; icons up to 24; dividers 22 |
| Ấn Đồ | 36 visible frame; 44 row; mode target ≥48×44 with 26 face; effect chip 48×44 |
| Rune detail | 18 icon slot; 8 progress track; action target 44–48 |
| Offline modal | 12 padding; 20 loading bar; 41 icon; 16 title; 48 dismiss target |
| Settings | dropdown 112×44; two effect targets 56×44; 26 button face; 44 interactive height |

The reference source did not give fixed header, footer, body-card, or general card dimensions. Do not invent them or lock layouts to these example-viewport measurements. Use the verified tokens and responsive containers.

## Implementation and review

Reuse real components, shared tokens and approved frames/icons. Drive labels through localization and render actual current state, selected/available/currency values and conditions. Keep touch targets, safe areas, readable contrast and non-color state cues. For owner-approved concepts, aim for roughly 80% overall resemblance: prioritize layout, icon artwork, frame identity, palette and readability, while preserving responsive behavior.

Batch related UI work, then make one representative side-by-side screenshot pass. Fix material layout, icon, frame, palette, readability or state differences; leave minor aesthetic variance for integrated QA. Do not repeatedly render for pixel-perfect matching. See `art/mvp2/concepts/thuc_tinh/README.md` for the five approved Thức Tỉnh references and their state-data caveats.
