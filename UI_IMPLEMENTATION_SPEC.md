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


## Shared popup and status layout (V14, reuse in MVP2)

- Reuse the exact icon texture from the corresponding screen without a separate frame around the icon. Use a short, single-line title with no generic prefix or repeated name. Reserve fixed padding and space for Close, then fit long names within the title width.
- Keep confirmations for consequential reset actions, with the Current/New table and a shared frame for separate Reset and Keep lines where applicable. Ascension names the Rune once in the title.
- Soul Hall shows the level, current and next effect and price inline. The price button purchases directly. Resource and stat notes retain their own popovers.
- An eligible Rebirth brightens and enlarges the central crystal. Use the core as the entry to the same conditions and milestones modal in either readiness state.
- Active Resonance chips use opposite upper corners of the orbit on the same baseline. A single active chip stays at the upper-left.
- Use the shared purchase button styles. An eligible price uses the bright violet face. An unaffordable or ineligible price uses the dark silver face and remains readable on a disabled button. A capped upgrade shows MAX on a disabled button. Feature seals are a separate state. Refresh from the current quote after a purchase or balance change.


### V14 page, progress and amount conventions

- Main tabs use one outer frame and separate nested title and content frames. Center the title icon and name together. At the 360 px reference width, Soul Hall rows are 56 logical px high, with two readable text lines, fine separators and price targets at least 44 px high. Keep the rows top-aligned and allow scrolling when height is limited. The four MVP1 upgrades share a single list.
- The footer uses four equal slots. Use faint separators. The outside corners of an end slot reuse the rail’s ornaments. Highlight the selected slot’s interior corners. Keep the original icons, lock seals and safe area. Settings navigation uses the footer. Resonance shows its capacity at the bottom of the list.
- Rune cycle and offline bars use a shared liquid fill with a static vertical gradient and rounded meniscus. At periods over one second, the Rune bar fills left to right using real phase and snaps on wrap. At periods of one second or less, hold the Rune bar full and keep the countdown and production live. Offline violet reflects actual monotonic catch-up. Use a continuous color-matched tube per producing Rune and two distinct intertwined strands for Resonance. Reduced motion freezes the tube shape and preserves actual progress updates.
- Use shared idle suffixes for BigNumber amounts, from K at 1e3 through Vg at 1e63. From 1e66 use scientific notation. Round the displayed mantissa to at most one decimal, trim zeros and promote a rounded 1000 to the next suffix or to scientific notation. Use the same precision below 1e3, preserving nonzero tiny values in scientific notation; localize the decimal separator. Levels, caps, timers and small ratios keep their own formats.
- Show the exact Rebirth reward once next to the TS transition in the milestone modal. After a successful commit, close the preview and render the new Rune and wallet state. Fade in the restored X seals only on Runes that relock, with immediate seals in reduced motion. Refresh Soul Hall quotes on entry and on committed state changes. Update existing rows and recalculate price width only when the rendered price needs it.


### V15 MVP1 compact surfaces and offline report

The resource header, selected Rune detail and Soul Hall’s nested frames share a slim silver-violet nine-slice texture with beveled corners and a clear outer edge. Use the current shared insets and compact touch geometry, with the post-AS-014 header exception documented below. Use continuous edges without a raised gem on these surfaces. The offline reward report has one action, Claim / Nhận thưởng. Loading reflects real catch-up progress. UI VI writes `7,058 / giây` and `1,3 giây`; EN uses `/ s` and `s`. Check the header and countdown at 320, 360 and 412 logical px.


### V16 Settings and selected Rune cycle

For MVP2, retain the four-slot V16 footer through AS-013. Thức Tỉnh replaces Cộng Hưởng in its existing slot. AS-014 adds Dị Điểm before Settings as the fifth slot. Reuse the existing frame and icon kit and 56 logical px rows for comparable lists at the 360 px reference width. The [AS-012 contract](MVP2_AS012_CONTRACT.md#8-giao-dịch-save-offline-và-ui) governs gameplay values and quote behavior.

Keep the shared Settings title and content frames inside the outer frame. Use 12 logical px of total content padding and 56 px rows at the 360 px reference width. Each row starts with an unframed icon. Language, Effects and the read-only version share a centered value column. Keep the effects hint immediately below its controls with room to wrap at narrow widths. Verify VI and EN at 320, 360 and 412 logical px.

For the selected Rune, read the simulation remainder after fixed-step commits and project its liquid fill from the last committed phase. The countdown shows the time to the next committed cycle in tenths of a second, rounded up. Refresh the clock sample on selection, upgrades and resets. Hold the fill full at effective periods of one second or less. Reduced motion uses committed fill updates and keeps the readable countdown. Stop frame updates when the panel is hidden or simulation is unavailable. Offline progress continues to reflect committed catch-up steps.

### 0.2.0 shared subtabs, requirements and frame insets

Use the Thức Tỉnh subtab control for Hồn Điện. Cơ bản shows the four original upgrades, Cộng Hưởng shows the three paid pairs, and Linh Trận shows the two paid diagrams. Keep the existing item-quote model, icons, 56 logical px rows, diamond separators and compact 44 px price targets. An eligible price applies its existing guarded transaction directly. Each pair uses its own cycle/ownership quote, including Băng–Lôi at TS2 and retained legacy permissions. The two paid diagrams retain individual gates and prices.

Resolve the Linh Trận and Tinh Luyện subtab gates from the free diagram and refinement catalog records against current-cycle TS. Recompute on page entry and committed state change. Use centered text captions. Locked tabs use the shared X-chain seal, muted caption, disabled hit target state and accessible cycle requirement. Fall back to the first tab if a selected subtab relocks. Dismiss an open formation chooser if its gate closes.

Use shared insets on framed content. Preserve 16 logical px panel spacing and existing 11 px horizontal / 6 px vertical compact action content margins where applicable. Compact content follows the shared UI consistency gate below, with existing frame margins counted toward the inset. Keep a 12 px gap between Tinh Luyện comparison columns and full padding between text, icons, controls and frame rails. Retain the current-cycle Ascension condition as gain-cell tooltip and accessibility text. Outside and below the detail frame, show the localized short Ascension hint via the existing unframed `OrnamentalTextSeparator`; keep both rule segments and the caption centered. Fit VI and EN on narrow screens. Use the existing scroll fallback for short safe areas or larger text. At 360 × 800 and regular Android portrait, TS6 Tinh Luyện fits with its 44 px purchase target visible and no scrollbar.

Drive the 0.2.0 Rebirth core texture from the same live quote as the confirmation entry. Use the approved B — Tái Sinh Tinh Hoa ready texture (transparent square, four violet-white petals with gold trim) without stretching, inside the original core footprint. Use a gentle pulse and the static ready icon under reduced motion. Restore the original crystal texture on the first presentation update after loss of eligibility or a committed reset.


### AS-013 Thiên Phú và Tinh Thông

Nút Thiên Phú dùng icon Siêu Việt duyệt sẵn, ở góc trái dưới của Ấn Đồ. Góc phải dưới dành cho icon GM trong bản QA. Giữ vùng chạm tách khỏi các Ấn và lõi Tái Sinh. Phong Ấn tới TS10 vòng hoặc Đột Phá lần đầu, giữ mở sau Đột Phá và cung cấp mô tả mở khóa cho công cụ hỗ trợ. Hồn Điện giữ đúng ba subtab Cơ bản, Cộng Hưởng và Linh Trận.

Khi đủ cổng, mở trang Thiên Phú toàn màn hình trong safe area. Giữ nút X ở đầu trang và điểm Thiên Phú dạng chữ, không icon; Đặt lại dùng nút compact. Thay bốn tab bằng bốn khung Cổ Ấn song song Phá Diệt, Thời Không, Hồn Sư, Sáng Thế. Tiêu đề bốn nhánh có cùng cỡ chữ tự thu nhỏ để không xuống dòng, căn giữa và không tràn viền. Mỗi cột có bốn node biểu tượng riêng căn giữa, vùng chạm 54 × 54 logical px, một mạch dọc theo màu nhánh đỏ/xanh lam/xanh ngọc/tím, không nối chéo. Node đã sở hữu có dấu ✓, node chưa đủ tiên quyết tối và ổ khóa xám, node được chọn viền vàng; chạm node khóa chỉ xem thông tin, không được mua. Một khung chi tiết chung dưới cả bốn cột hiển thị icon, tên, hiệu ứng, cột Hiện tại/Mới và nút mua. 360 × 800 hiển thị đủ 16 node và nút mua. Safe area ngắn dùng cuộn phần nội dung, giữ X trong tầm chạm. X và Back quay về đúng Ấn đang chọn và bốn nút footer.

Tinh Thông dùng vòng nguyệt quế đồng, bạc hoặc vàng cho mốc đang hiệu lực trên Ấn đã mở. Huy hiệu nhỏ ở phía trên chân dung, giữ viền chọn và vùng chạm. Lặp huy hiệu nhỏ cạnh cấp/Thăng Hoa trong chi tiết, dùng ký hiệu trung tính khi đã mở Tinh Thông nhưng dưới mốc Tinh Thông đầu tiên. Sau TS10 vòng hoặc Đột Phá lần đầu, chạm ký hiệu để xem popup gọn ở giữa với X, nút Đóng, bonus cao nhất đang áp dụng, chu kỳ, thanh tiến độ và ba hàng huy hiệu/mốc/thưởng/trạng thái. Đã đạt xanh, kế tiếp vàng, còn khóa dùng màu chữ giảm sắc độ. Kiểm tra nhãn và vùng chạm ở 360 × 800 và safe area ngắn bằng VI/EN.

### Tái Sinh và GM sau AS-GM

Modal Tái Sinh dùng icon bốn cánh B Tái Sinh Tinh Hoa và nút X. Hiển thị TS hiện tại → TS kế tiếp, thưởng từ quote, Điều kiện với tiến độ, và Mốc mở khóa với đường trang trí hai bên. Phân cách các hàng bằng đường mảnh. Mốc đã qua dùng dấu ✓ xanh, mốc mở tính năng gần nhất dùng chữ Kế tiếp màu vàng và các mốc còn lại dùng ổ khóa xám. Danh sách gồm TS1–8 và TS10. Các mốc xác định thời điểm đủ điều kiện, còn giá và quyền mua theo từng mục. Summary giữ hai dòng trong khung. Khi thiếu chiều cao, chỉ cuộn nội dung và giữ Hủy, Tái Sinh, X trong vùng an toàn.

GM dùng shortcut chỉ có icon và tên truy cập. Tab Tài nguyên dùng ô nhập khung chủ đề gọn với vùng chạm 44 px và focus cho IME. Tab Ấn & thời gian dùng viền vuông vàng cho Ấn được chọn.


### Post-AS-014 compact resource and content conventions

- Header concept A: one full-width Essence frame with two rows. The top row has a small crystal and balance on the left, green income on the right; the lower row shares the same frame and contains the three separated production factors. Display the multiplier with ×. Soul Stone is a separate half-width left-aligned frame below; reserve the other half as empty background (no border or placeholder) until the first successful Đột Phá. Thereafter display Dị Chất in that half, using the same frame, width, height and approved icon. Only after Hợp Nhất show the existing passive rate alongside the balance; tap to open its read-only localized wallet explanation. Use the same resource header and footer in Dị Điểm as in Ấn Đồ; put the shared framed page title, two subtabs and scrolling content in the body. Eliminate the duplicate inner wallet; retain the existing reward preview in the body. Use compact row heights 30/26/30 logical px, 26/24/26 on short viewports, icons 24 px (20 short) and amount type 15 px (14 short). Keep all explanatory tap targets separate, fit numbers without clipping and do not change the simulation.
- Wallet resources and gain in compact header, wallet info and comparable resource amounts use up to one decimal place with the existing K…Vg notation, then scientific notation. Format display strings only; preserve exact saved BigNumber and critical small factor precision. Full exponent remains available in the wallet explanation.
- The orbit's native artwork supplies the medallion rim; use only a thin state stroke and the original gold selected indicator. No Mastery laurel on orbit art. The earned tier wreath is shown over the lower half of the portrait in the overview row. Detail badge is unchanged.
- Linh Trận: unopened slots use the neutral frame and X-chain seal even if positioned correctly. Join horizontally adjacent open, correctly positioned slots with small mint links, only within each five-slot row. Slot selections retain gold; matching order count and activation contracts remain unchanged.
- Standard scrolling (owner, 01-01-2027): swiping anywhere in the active body containing a scrollable list, including outside the list, passive margins, headings and rows, scrolls the visible list. Reuse the shared gesture router for every screen, including modal body and GM; fixed global header/footer stay fixed, taps and editable fields keep their actions, and a drag cannot trigger a purchase or selection. Use deterministic touch tests starting outside the list and over a row.
- Dị Điểm uses the existing approved core asset's inner image blended into the nebula (no duplicate square rim), compact resource wallet, and shared violet RuneDetailAction button with distinct disabled state. Keep unimplemented AS-014A/015 capabilities out of this batch.

### Post-AS-014A Ấn Đồ V2 (approved compact overview)
- Keep the approved header and five-slot footer fixed. Place the compact circular ten-Rune diagram immediately below the header, with no separate buy-mode strip above it. Reserve the lower framed area for an independently scrolling list of all ten Runes, one row per Rune. The list heading contains smaller Ấn Đồ count and four compact equal-height x1/x10/x100/MAX selectors; the title has 8 px additional left inset and the column heading leaves the name and action cells blank; level, Ascension and Essence rate use centered icons. The rate column uses the existing winged hourglass artwork, with an accessible income-per-second label. Rows use 48 logical px touch height, compact 44 px action targets and faint diamond separators; an inset 2 px color-matched cycle meter sits just above each open Rune row separator, no countdown or glow. Reuse committed timing, reduced-motion handling and full-fill limit for periods ≤1 second; do not draw a meter for locked Runes; retain the general 56 px standard for other item lists.
- Each row displays Rune portrait/name, level/cap, Ascension count, attributed Essence per second and live quote. At cap, replace the price button with an amber Thăng Hoa action opening the existing confirmation. Locked Runes show the X seal, dashes for inactive stats, and only the guarded unlock action. The per-Rune display attributes the actual multiplicative total to unlocked Runes by their effective speed shares; it is not a separate income formula. No gameplay, save, or balance change.
- Touch the orbit portrait or list name/icon to open a shared closeable Rune detail modal with existing live countdown, power, actions and Mastery popup. The global buy mode persists. Remove the Ascension-ready lotus overlay from the orbit; place attained Mastery badges around the lower half of the overview-list portraits only, keeping the orbit clean.
- Locked tabs use the same button geometry, baseline and compact frame as unlocked tabs; overlay the shared seal inside the existing frame, without enlarging it. GM resource and Rune/time input fields have no numeric placeholders; never interpret an empty field as zero. Keep the isolated test save and validation. Defer Dị Điểm visual changes to the separate approved batch.


### Shared UI consistency gate (post UI V3)
- Every visible framed content region must use the shared inset, counting the StyleBox margin once. Default compact content has at least 8 logical px left/right and 6 top/bottom; dense 4-column talent nodes retain the approved 6 px inset. Text-heavy Dị Điểm/Hợp Nhất requirement, reward, unlock and milestone cards use 10 px horizontal and 8 px vertical. Apply actual content padding (not only a larger texture border), including nested frames, progress rails, titles, values and actions. No text/icon/button may touch or cross the ornamental rails; use responsive wrap, fit or body scrolling rather than clip or shrink away meaningful text.
- Icons inside header, page heading, footer, item row and popup reuse the same unframed original artwork as the main UI. Do not add a decorative square around a small icon or stack a second frame inside an existing UI frame. For legacy emblems with baked square rims, render only the inner artwork (shared atlas/cutout presentation); preserve source art and identity. Keep meaningful selection, lock, laurel, node/rune rim, footer highlight and tap-target states. Reuse the common Tinh Hoa/Hồn Thạch and Tái Sinh icon assets across GM, reward and milestone UI.
- Check both VI/EN and compact portrait using GM: standard title/header/footer, equal row and button metrics, labels and progress inset, icon identity and frame state, and scroll reachability. Audit all implemented screens and popups against the latest main UI and approved concepts once per consistency batch; repair concrete violations, preserve gameplay, save, unlocks and approved layout. Unimplemented content remains out of scope.

### Core V2 chapter navigation (owner approved 31-12)
- The fixed rail contains exactly five icon-only Ấn Đồ / Tái Sinh / Dị Điểm / Thiên Thực / Vĩnh Hằng destinations. Reuse the shared X-chain overlay and four selected corner accents; reduce normal rail height to 52 logical px. Unimplemented Thiên Thực and Vĩnh Hằng remain sealed, not routable. New standalone violet maw and golden eternity hourglass assets identify the two approved future locked entries; existing implemented chapter icons and all logic are unchanged.
- Tái Sinh wraps existing Hồn Điện, Cộng Hưởng, Linh Trận, Tinh Luyện panes in a four-icon tab strip with centered localized caption flanked by short lines. Preserve existing gates and transactions. Hồn Điện is one scrollable list of original upgrades and paid pair/form unlocks; each row retains equal height and price target, and locked quotes remain disabled. No link toggle or arrangement actions in the shop.
- Header lower row reserves three equal resource cells for Hồn Thạch, Dị Chất and future Vàng; unavailable cells have no visible frame, fabricated balance or hit target. Display the Soul Stone balance (full Rebirth reward is in wallet information), and compact Dark Matter balance/rate; maintain full exact details in the wallet information.
- Rune orbit is enlarged at normal portrait size; title and mode selectors center on separate lines above the independent five-row-target list (44 logical px rows, three-pixel shared diamond separators with distinct 44px action and detail hit areas), with short-screen scroll fallback. Talent, QA GM and Settings entries are compact 44px targets. Settings gear below orbit on right; GM immediately left (vertically stacked on short viewports). QA label is centered below the settings rows, not the header. Public QA marker and GM remain absent.
- All scroll bars share the thin dark rail and beveled violet-silver thumb defined in the common theme. Keep the established nine-slice frames, inner spacing and scroll input rules.

### Core V2 Rebirth and Dị Điểm panels (owner approved 01-01-2027)
- Rebirth confirmation retains individual requirement rows and live reward quote in a compact centered reward card; remove the redundant aggregate count and progress bar. Move milestone rows directly below the conditions. Show the milestone number alone (no TS prefix), thin dividers, status/check/lock; left-align Reset (danger) and Keep (gold). Preserve confirm gating, actual reset semantics and localization.
- Dị Điểm has four icon subtabs with the common chapter tab size, caption rules, frame and seals: Đột Phá, Dị Điểm Đồ, Tịnh Hóa, Phân Thân. The first two remain as before, and Tịnh Hóa opens after the first successful Đột Phá. The unimplemented Phân Thân tab is non-routable even if a future automation milestone was earned. Preserve Hợp Nhất state.
- Dị Điểm Đồ uses a single padded list, aligned stages, art and milestone details, separated by shared diamond rules; keep permanent rewards, live achieved/next/locked states and vertical scroll.
- Tịnh Hóa uses a centered energy summary, four contiguous tier rows with frame-free art and the names Tinh Giới, Tinh Vân, Tinh Cầu, Tinh Thể (no Roman numerals). Show live owned amount and **incoming production of that same resource** per second, current amplification and quoted Dị Chất cost using common price controls; actual purchase is the existing GameManager atomic action. No duplicated economy formulas or speculative Phân Thân functionality.
- Reference: [four concept screens](art/mvp2/concepts/core_v2/README.md#1-january-2027--four-additional-approved-screens). Reuse fixed header/footer, shared scrollbar, and positive inner insets; no mock balances.

### Core V2 — Đột Phá milestone / Ám Điện preview (owner approved 2027-01-01)

Reorder the existing Dị Điểm subtabs to Đột Phá | Tịnh Hóa | Ám Điện | Phân Thân. Reuse the shared icon tabs, chrome, locks and insets. Keep the existing Tịnh Hóa gate. Ám Điện and Phân Thân remain permanently sealed in the 1.2.0 QA package: no purchase, modifier, unlock change or save-schema change. The owner will finalize prices, milestones and effects after playtesting.
Move the existing seven Dị Điểm Đồ milestones to the Đột Phá modal; provide a separate always-readable Dị Điểm Đồ button using the same rows, including before reset eligibility and after Hợp Nhất. Read-only previews do not expose confirm. The page displays the required TS/Essence and reset/keep summary; confirmation shows only the current transition, reward, and a matching milestone when one is earned. Final Hợp Nhất explicitly preserves the build and displays the one-time Mật Ấn gift. Do not derive or retune gameplay values in UI.

### Core V2 — shared number formatting (1.2.0 QA follow-up)

**QA 1.2.2 (Huy, 02-01-2027):** All resource balances, prices, power, income and speed/cycles-per-second use the shared one-decimal localized idle notation (K…Vg, then scientific). Trim unnecessary zeros; tiny nonzero rates retain scientific notation. Ordinary coefficients (including Khuếch Đại) use one decimal; Lũy Thừa and other tiny meaningful coefficient changes retain up to four fractional digits where needed (e.g. exponent +0.005). Timers keep their existing one-decimal countdown and whole level/count/cap or editable GM input remains exact. Header, stat/wallet popup, comparisons, item lists and offline reports use the same formatter; the full exponent remains available in wallet details. Never use formatted text for any calculation, quote or save. Popup values and explanations remain inside the padded frame with a scroll fallback for constrained portrait screens.

### Core V2 — Offline reward grid and terminology (01-01-2027)

Offline reward uses the centered duration without a time prefix, with the shared ornamental lines on both sides. Below it use one shared framed two-column grid. Each actual reward shows its unframed resource icon and green +amount; order Essence, Origin Energy, Dị Chất, future Gold. Omit unavailable/non-earned resources; append future real rewards as new cells and rows without extra panels. Separate the two populated cells in each row with a thin vertical shared-color rule centered in the column gap; no divider beside a lone reward. Keep only Nhận thưởng, and never change settled amounts or claim semantics. All visible labels for Cộng Hưởng become Tổ Hợp (EN Combination); stable keys and domain remain unchanged.

Settings uses one compact 44 px Close action centered below its content frame, returning to Ấn Đồ. Preserve the QA badge at the bottom of the settings content. The Thiên Phú shortcut uses the same OrbitEffectChip frame, 44×44 touch target and icon inset as Settings; keep the X-chain inside the icon while locked.

### Core V2 — compact Đột Phá (2027-01-01)

Remove the illustrated hero, repeated title and progress bar from Đột Phá. Keep the common chapter header and tabs; center the live completed/final count between ornamental lines. Use the Rebirth-style framed reward, two icon-and-value conditions with status indicators, and left-aligned Reset/Keep summary on the page. Match both actions using the 44 px CompactAction face and same 14 px label. Reuse the existing standalone violet array emblem for the Đột Phá tab, distinct from the black hole chapter icon. Keep confirmation short: transition, actual reward, just the matching unlock (if any), and final gift; show the full list only in the Dị Điểm Đồ read-only modal. The existing milestone button and modal read Dị Điểm Đồ / Singularity Array. Hợp Nhất preserves the entire build, shows the existing gift only for an eligible final quote and passive production after completion. No gameplay, gate or save changes.


### Core V2 — Ám Điện (AS-015A, owner approved 2027-01-01)

Keep the four existing tabs and shared resource header/footer. Ám Điện opens at DP2; Phân Thân is still sealed. Use Hồn Điện-style vertical list with four rows, existing unframed artwork, standard padded list frame and diamond separators, matching 44 px ShopPrice buttons and localized rank/current-next effects. At DP10 Hợp Nhất upgrade becomes purchasable; before gate show the requirement and disabled action, not a fake quote. At cap show MAX, no purchase. GameManager revalidates the exact quote and preserves state on failure. Show the new unlock in the real DP2 confirmation, and keep full Dị Điểm Đồ read-only. GM DP2/Hợp Nhất fixtures use the current QA game/save; no pacing inference from them. No version or new art change in this task.

### Core V2 — Phân Thân (AS-016)

Tab Phân Thân mở ĐP3 với 5 thẻ theo concept, icon rời, chung header/footer, frame và padding. Luyện Ấn dùng icon ấn phù riêng (không trùng Tinh Hoa), icon tiêu đề popup triệu hồi đồng nhất với từng Phân Thân. Hiện số Nguyên Năng và sản lượng/giây; mỗi thẻ hiển thị tên, trạng thái, giá hoặc bật/tắt. Giữ phong ấn cho Hồn Điện trước ĐP5 và Thiên Phú trước ĐP7. Dùng cùng chế độ x1/x10/x100/MAX với Ấn Đồ, ưu tiên nhóm Hồn Điện/nhánh Thiên Phú và ngưỡng Hồn Thạch Tái Sinh. Mua dùng popup so sánh Hiện tại/Mới cho Nguyên Năng và Khuếch Đại, cột trái chỉ hiển thị icon gốc căn giữa (tên chỉ số giữ cho accessibility/tooltip), cảnh báo giảm Nguyên Năng, checkbox Không hiện lại mặc định bỏ chọn; Settings có thể bật lại cảnh báo. Số liệu dùng formatter chung, ngưỡng nhập là số nguyên chính xác, không làm tròn dữ liệu. Giữ thanh cuộn chung và thao tác kéo trong phạm vi body. GM fixture ĐP3/7 dùng cùng game/save QA, không chạy automation offline.


### Cân bằng 1.0 — đồng bộ hiển thị (CORE_V2_CONTRACT.md §11)

Ấn hiện bậc/giới hạn Thăng Hoa từ rune_actions; nếu đã đạt cả giới hạn bậc và cấp, nút Tối đa không tương tác, tooltip mốc Đột Phá tiếp theo hoặc đạt giới hạn cuối. Giá trị legacy vượt cap vẫn hiển thị. Tái Sinh hiện thưởng gốc, hệ số chờ khi đủ điều kiện, tổng từ quote và mốc chờ kế tiếp từ bands; Siêu Việt được đánh dấu đạt theo access.talent, không dời mốc TS kế tiếp. Giữ bố cục scroll safe-area. Đột Phá hiển thị Đặt lại/Giữ trong popup, cảnh báo danh sách tài năng sẽ mất theo quote, chú thích mốc và thưởng tăng; không tự tính hệ số khi catalog UI chưa cung cấp. Thiên Phú khi hết điểm giải thích nguồn điểm; tổng lấy từ budget. Mọi công thức và dữ liệu cân bằng giữ nguyên.


### Compact reset/keep summaries (Balance 1.0, owner-approved two-column revision)
Use one padded shared frame with **two equal-width columns** for all reset confirmations and the Đột Phá page. Center the caption and dedicated 19px icon in each header: coral broken-arrow spiral (Đặt lại), mint crystal shield (Giữ lại). Use a thin muted violet vertical line between columns and thin horizontal rules below headings and between successive rows. Within each column use a consistent compact height, 15px original unframed icon + short label left-aligned, with full meanings accessible by tapping the column (44px minimum target); tap again to collapse. Retain the original positive frame insets; do not crowd the border or add square frames around icons. On narrow screens fit/wrap labels and retain shared body scrolling and visible confirm/cancel. Preserve milestone list, quote and all reset/keep information; never replace meaning with bare icon strips.
For Đột Phá, place every actually returned node from quote.talents_lost in the Đặt lại column using the original Thiên Phú icon and localized node name in coral (e.g. Thời Lưu), not a redundant warning below. Keep Thiên Phú còn lại in the keep column; never claim the entire tree resets. Hợp Nhất retains its no-reset/all-kept state unless the quote lists a returned node; one-time gift and passive production remain explicit. Display gate growth from quote.gate_growth (no hardcoded number). No quote, reset, game logic or save changes. Reuse this component for future reset layers.

### Device-width and live quote UI regression (Dual 01-01-2027)
- Device layout uses project base 320×568 with canvas-items/expand. Resize the physical window only; at 720×1600 the logic canvas is 320×711, at 720×1280 it is 320×568. Test both VI/EN and physical touch transformation. Keep 44px purchase targets and five visible Ấn rows at the 9:20 reference where safe area permits, without overlapping orbit targets.
- Rebirth, Breakthrough, Breakthrough Array and Talent respec previews refresh quotes on live state changes while open. Confirm only the current displayed quote; do not relax core revision validation. Re-layout the first locked Rune detail on content minimum-size change; distinguish prerequisite Rune, insufficient Essence and ready state. When rank is capped show the localized next-stage reason visibly inside the Rune detail.
- Each header wallet fits independently. After Convergence, the Dark Matter wallet uses the unused gold slot until a real gold resource is introduced; fit the entire amount and suffix, and show a full passive rate only if it fits. Wallet popup always keeps both full values. Price captions use shared PriceDisplay, genuine border/icon width, fewer decimal digits as needed without cutting a unit; retain the full formatted quote for tooltip/accessibility. At 999.99 near a unit boundary, preserve the actual unit when compacting.
- Phantom owned-state uses the same Bật/Tắt selected controls as Settings; invalid thresholds display inside the activated card, focus the threshold input, clear stale errors on tab changes, and show a precondition hint if unset. Locked chapters remain non-interactive: Convergence qualifies the unreleased Eclipse/Thiên Thực with Sắp ra mắt, not an opened empty screen.

### Dual priority B — Quote, compact layout and messages
- Đột Phá: compare Hiện tại → Sau Đột Phá using the public quote only; hide the next threshold at Hợp Nhất. A higher cost/gate is adverse, not green. Keep Ám Điện and Phân Thân in the keep summary. Show refinement dormant note only when dormant; integer percentage has no trailing .0.
- Use short localized captions, retain full descriptions for accessibility/tooltips; prefer compact text before reducing font, minimum 10 for shared text fit. Fixed rows with exceptionally long labels use explicit ellipsis rather than silent clipping; variable body descriptions may wrap. Verify 320-wide VI/EN. Stat popup includes source labels, not invented individual multipliers.
- On low-height screens merge the page heading (original chapter icon at 20px and text centered together) with tab strip, preserve 44px action targets and dock Tinh Luyện and Thiên Phú primary buttons outside scrolling content but inside their respective body frames; no exterior dock or extra border. Compact Ấn Đồ heading and buy controls on one row.
- Insufficient Tinh Hoa never creates a notification: disable unaffordable buy/unlock buttons and silently refresh a stale failed purchase. Other ordinary action failures use a compact centered nonblocking pastel-red notice for 3 seconds, anchored in the body below the resource header, never covering header values; do not shift layout. Preserve save failure until a verified successful save; background autosave recovery needs a public success signal (dual/report.md).

### Narrow-screen extreme-value audit (N9g)
- On the real 320-wide logical canvas, verify VI and EN at 720×1280 and 720×1600. Use detached display snapshots with 999.99QaDc for rune income/price and purification owned/production, and genuine GM progression quotes; no test-time balance changes.
- Fit the full Ấn name and formation slot caption, keep positive insets, shorten redundant localized requirement words without changing threshold values, and fit the Nguyên Năng title. Test visible labels on Ấn Đồ, the chapter tabs, stat header and representative reset/Ấn/Talent/milestone dialogs. Preserve full suffixes and readable labels; do not change calculations.

### Owner-approved P6–P8 (decision.md on dual)
- P4/P5: locked tabs remain sealed and disabled; footer remains icon-only. P6 uses a tiny static gold corner dot only on available buttons when the real Rebirth/Breakthrough quote is ready or the Talent view has points; no interaction/geometry changes.
- P7: Android Back on Tái Sinh, Dị Điểm or Settings returns to Ấn Đồ; an open modal or stat popover closes first. Preserve auto-quit at root, not on subpages. Test on actual Android next QA export.
- P8: preserve approved header geometry and touch area of every native button. Route passive frame gutters to the nearest eligible native control, at most 6px and without overlapping another native hitbox. On compact headers do not force 44px when that would enlarge approved artwork or overlap adjacent controls.

- QA 1.2.2: Settings Phantom purchase warning reuses the same two 58×44 logical-pixel exclusive On/Off buttons as Rune effects. Purification total bar: energy icon, compact white balance and green rate on one line; centered shared multiplier icon and numeric factor below the divider. Tier rows keep existing icons, uniform compact typography and aligned green rates. QA 1.2.3 (Huy, 02-01-2027): the green rate is the increase of the named tier, not its downstream production. Tinh Giới has no passive input; Tinh Vân reads Tinh Giới output, Tinh Cầu reads Tinh Vân, Tinh Thể reads Tinh Cầu; energy summary keeps Tinh Thể output. Shared formatter and economy remain unchanged. No layout changes to other pages.

- QA122-PRECISION-2 (Huy 02-01-2027 06:06): display rounding is decimal half-up, using normalized digit text consistently at all magnitudes (8.25 → 8.3, 8250 → 8.3K). Fixed Dị Điểm Đồ milestone coefficients and Thiên Phú factor comparison (not exponent) retain at most two decimal places; speed below 1/s retains at most two decimals, and below 0.01/s uses scientific notation with one decimal mantissa. Speed >= 1/s and other ordinary amounts, rates, income factors and prices retain one decimal; exponent/small precise effects keep their approved meaningful precision. No change to game computations.
