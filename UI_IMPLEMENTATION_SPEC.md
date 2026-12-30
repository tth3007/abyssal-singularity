# UI implementation spec

**Purpose:** shared implementation rules for Codex UI work. Read this file together with `UI_DESIGN.md`, `MODEL_ROUTING.md`, the approved concept manifest, and the task’s feature contract. Gameplay state and localized text are authoritative; screenshots are visual references only.

## Source of truth

Use the merged V12 baseline at release commit `433507b`, the shared Theme and `UI_DESIGN.md`. The V13 refinements below supersede the corresponding V12 metrics.

Use Godot `Theme` resources (`.tres`) as shared design tokens, analogous to CSS variables. Reuse the shared StyleBox/StyleBoxTexture classes and components. Nine-slice frames preserve corners; use the configured texture margins instead of stretching the full frame. Reuse the exact approved static orbit nebula source `assets/ui/backgrounds/rune_orbit_nebula.png` through its existing TRES `assets/ui/backgrounds/rune_nebula_cover.tres`; do not substitute a different board crop or regenerate it. Reuse original approved transparent PNG/icon art directly, identified by stable asset IDs in the concept manifest. Never bake a full mockup screenshot into a live screen.

## Shared metrics (logical px)

V12 baseline values come from the merged Theme and V12 docs. Use the V13 component metrics for these refinements.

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
| Ấn Đồ | 36 visible frame; 44 row; 11 px horizontal insets; 48 × 44 mode target with a 26 px face; 48 × 44 two-icon chip target |
| Rune detail | 18 icon slots beside the name; 8 px progress track; 44–48 px action targets |
| Offline modal | 12 px padding; 20 px loading bar; 41 px icon; fitted 15 px title; 44 px Claim target |
| Settings | dropdown 112×44; two effect targets 56×44; 26 button face; 44 interactive height |
| Main tabs | 48 px heading with one centered icon and title group; trailing controls independent; the Ấn Đồ toolbar is separate |
| Close | 24 × 24 visible face; 48 × 48 interactive target; themed keyboard/controller focus |
| Soul Hall price | 16 px icon and compact 30 px face within a 72 × 48 px purchase target |

Keep other page and card dimensions responsive. Draw nine-slice frames with transparent exterior pixels and dark interior fill. Preserve the approved art and feather local nebula layers at their boundaries.

Android defaults to immersive full-screen at launch and resume. Use the reported safe rectangle for cutouts and for system bars when Android reports their insets. When the safe rectangle spans the surface, only the normal shell padding applies. Keep Android’s reveal gesture and Back behavior. Desktop stays windowed.

## Implementation and review

Reuse real components, shared tokens and approved frames/icons. Drive labels through localization and render actual current state, selected/available/currency values and conditions. Keep touch targets, safe areas, readable contrast and non-color state cues. For owner-approved concepts, aim for roughly 80% overall resemblance: prioritize layout, icon artwork, frame identity, palette and readability, while preserving responsive behavior.

Batch related UI work, then make one representative side-by-side screenshot pass. Fix material layout, icon, frame, palette, readability or state differences; leave minor aesthetic variance for integrated QA. Do not repeatedly render for pixel-perfect matching. See `art/mvp2/concepts/thuc_tinh/README.md` for the five approved Thức Tỉnh references and their state-data caveats.
