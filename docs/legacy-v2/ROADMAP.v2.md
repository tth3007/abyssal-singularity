> **LEGACY V2 — PENDING FOR V3.** Historical V2 reference only; not an active V3 requirement. V2 completion statuses below are historical and unchanged. No gameplay, UI scene or workflow is carried into V3 unless separately approved.

# Abyssal Singularity — Roadmap

> **AS-CORE2-A** triển khai logic và save schema 7 trong namespace Core V2. Huy đã duyệt `versionName = 1.2.0` cho APK V2 đầu tiên. Giữ version nội bộ và versionCode hiện tại ở A. Chỉ đổi cấu hình build và xuất APK trong đợt QA/export được duyệt. UI giữ nguyên asset, khung, layout và padding, chỉ cập nhật số liệu và nhãn cần thiết.

> **Owner rule (31-12-2026): branch separation.** `release` is the frozen Core V1 baseline (vc13). All Core V2 and later work, including feature/fix/test branches, Codex tasks, CI, APK exports and versionCode changes, uses the latest `origin/release2` as its base and PR destination. Do not merge or push V2 work into `release`. Existing examples below that say `release` describe V1; for Core V2 substitute `release2`. Exact-head CI and separate owner merge approval still apply. Do not alter repository/default-branch settings or signing environment rules without owner approval.


> **Core V2 (target, chưa áp dụng runtime vc13):** Xem [CORE_V2_CONTRACT.md](CORE_V2_CONTRACT.md). Khi AS-CORE2-A/B triển khai, contract mới có ưu tiên đối với các công thức, mốc economy, offline và save đã thay đổi; nội dung cũ dưới đây là baseline Core V1/vc13. Core V2 dùng save mới tách biệt real/QA, không migrate hoặc ghi vào save V1. **Trước AS-016:** AS-CORE2-C (tài liệu Dot), AS-CORE2-A (logic + save isolation, Astra High), AS-CORE2-B (UI + QA, Sol Medium). Chỉ đánh dấu done khi qua acceptance/CI và merge riêng. AS-016 và các task Thiên Thực kế tiếp chờ Core V2 đạt QA; AS-021/024 đo/tune đầy đủ.


Draft v0.1. Solo developer + AI. Thời gian là ước lượng, không phải deadline. Ưu tiên vertical slice trước nội dung dài hạn.

| Phase | Dự kiến | Deliverables | Exit gate |
|---|---|---|---|
| 0 | 1–2 ngày | Godot project, docs, test runner | Project mở và chạy scene trống |
| 1 | Tuần 1–2 | BigNumber, config, state, fixed tick, 1 Rune, save/offline | Tests số lớn, save roundtrip, online/offline parity |
| 2 | Tuần 3–4 | 10 Rune, bulk buy, Ascension, Rebirth, Soul Hall, UI | Chơi từ start đến Rebirth, reset đúng matrix |
| 3 | Tuần 5–6 | Resonance, mastery tracking, polish, Android MVP | Playtest, không blocker, save recovery, Android smoke test |
| 4 | Tuần 7–9 | Talent, Singularity, Tinh Hạch | GDD bổ sung công thức và reset, test progression |
| 5 | Tuần 10–11 | Phân Thân (3 kỹ năng) | Không infinite reset, điều kiện hợp lệ, mua atomic |
| 6 | Tuần 12–15 | Eclipse, boss, relic, challenge | Challenge snapshot/restore, reward không trùng |
| 7 | Tuần 16+ | Balance, QA, release preparation | Regression pass, Android release checklist |
| Future | TBD | Genesis, cosmetic, localization, monetization | Thiết kế và playtest riêng |

## Backlog theo thứ tự phụ thuộc
- [x] AS-001 Bootstrap Godot project, portrait layout, modular skeleton, test runner and quality checker/CI foundation.
- [x] AS-002 BigNumber API + unit tests.
- [x] AS-003 Config loader + schema validation + typed JSON models + TRES visual mapping (DATA_DESIGN.md).
- [x] AS-004 Composed GameState, thin GameManager, GameRuntime fixed tick, Blood Rune.
- [x] AS-005 Upgrade cost, unlock, bulk buy, 10 Rune.
- [x] AS-006 Save/load, version, backup, migration.
- [x] AS-007 Offline simulation, lifecycle, fake clock tests.
- [x] AS-008 Ascension, Rebirth, Soul Hall, reset tests.
- [x] AS-009 Main UI, Rune orbit, buy modes, reset preview (implementation merged in PR #15).
- [x] AS-009 Android playtest hotfix (merged in #16): visible, dismissible dialogs with old-save/offline recovery, compact header, selectable orbit and single detail, and icon-only footer.
- [x] AS-010 Resonance, mastery, tooltip, reduced motion (implementation verified in PR #17).
- [ ] AS-011 Android export, device QA, balance playtest. Hotfix UX V2 đã được duyệt phạm vi sau lượt chơi thử Xiaomi 14T. Cần kiểm tra APK mới trên thiết bị sau khi duyệt và merge PR, gồm Rune không cuộn và vùng an toàn cho cả hai chế độ điều hướng Android. PR #18 đã bổ sung export CI; PR #19 đã merge cấu hình cân bằng A. Xem [kết quả đo và checklist QA](MVP1_QA.md). Kiểm thử trên Android thật vẫn chờ.


## MVP2 — backlog V4 (AS-012 đến AS-015 đã merge vào `release2`; AS-016 trở đi chưa triển khai)
**Trạng thái merge trên `release2` (đối chiếu lịch sử git, chỉ ghi nhận PR đã merge):**

| Task | PR đã merge | Ghi chú |
|---|---|---|
| AS-012 | #43 | Contract MVP2 V4 (docs) |
| AS-012A / AS-012B | #44 / #45 | Thức Tỉnh domain, save v2 và UI; polish #46 |
| AS-013 | #47 | Siêu Việt, Thiên Phú, Tinh Thông; polish #49, #50 |
| AS-GM | #48 | Game Master QA và kịch bản xác định |
| AS-014 / AS-014A | #51 / #53 | Đột Phá, Dị Chất, Dị Điểm Đồ, Hợp Nhất; polish #52 |
| AS-015 | #57 | Tịnh Hóa và Nguyên Năng; UI consistency #54–#56 |
| AS-CORE2-C / A | #58 / #59 | Contract Core V2 (docs); logic cộng sản lượng và save V2 |
| AS-CORE2-B (UI) | #60, #61, #62, #63 | Chương/điều hướng, Tái Sinh và Singularity, preview Đột Phá, định dạng số; chưa có APK QA và đo trên thiết bị ghi nhận ở đây |

"Đã merge" không đồng nghĩa nghiệm thu: AS-011 và UI-003 (QA Android thật) vẫn mở, và nghiệm thu pacing/QA tích hợp thuộc AS-021/024. Bảng dưới đây giữ nguyên acceptance; chưa tick hạng mục nào.

Chỉ bắt đầu AS-012 sau MVP1 hoàn tất AS-011 + UI-003 và nghiệm thu baseline V16. V4 thay V3: 19 task/nhánh/PR, bổ sung AS-012A/012B cho Thức Tỉnh, AS-014A, AS-017A, AS-017B, AS-018A để không gom core/rương/triệu hồi vào task quá lớn; giữ ID task đã lập. AS-012 chốt contract/provisional data và feasibility hẹp, không production code/mô phỏng rộng. Tham khảo [MVP2_RESOURCE_PROPOSAL.md](MVP2_RESOURCE_PROPOSAL.md) (ứng viên chưa duyệt); MVP2_DESIGN/Thức Tỉnh/PR #39 có ưu tiên. Chốt bảng thiếu gồm Cổ Phù drop/pool weights, DPS cap, online/offline, rounding và modifier order. Tái sử dụng nguyên công thức/giá trị hợp lý từ proposal sau kiểm tra hẹp; chỉ thay đổi khi có mâu thuẫn/thiếu dữ liệu/lỗi có bằng chứng, báo bảng giữ nguyên/sửa/TBD cho Huy duyệt, không tính lại từ đầu. AS-012A/012B depend on MVP1 acceptance plus AS-012 review and implement approved Thức Tỉnh mechanics/UI in sequence. Các phụ thuộc là PR đã duyệt và merge. Mỗi UI task đọc concept đã duyệt và gửi một lượt đối chiếu screenshot đại diện (~80% tương đồng tổng thể; giữ chuẩn khung/viền/nền/icon, gameplay trước); import/start + đường chạy vừa sửa + invariant critical bị ảnh hưởng, CI giữ nguyên. Full QA và balance tích hợp AS-024, vertical slice AS-021.
| AS | Ưu tiên và hạng mục | Phụ thuộc | Acceptance scoped | Model routing |
|---|---|---|---|---|
| AS-012 | P0 [Contract MVP2 V4](MVP2_AS012_CONTRACT.md) | MVP1 gate | Chốt reset 1–9 + final exception 10/Hợp Nhất, Thức Tỉnh, Đồ, 5 Phân Thân, Tịnh Hóa, talent/mastery, DPS/log Essence/sec, 5-stage/3 map, Mật Ấn/Cổ Phù/RNG, gear/grade/rương, Linh Năng, Cổ Vật/hiến tế/cap, mảnh theo ID/bảo hiểm, 8 currency, save/offline, data/config/mechanics provisional. Xác nhận helper BigNumber log10/sqrt/threshold hiện có. Fixture biên nhỏ, không broad tuning; owner duyệt trước code. | Sol Medium; Astra High nếu invariant cần review |
| AS-012A | P0 Thức Tỉnh domain/data/reset contracts | AS-012 | Implement pair permissions and active-link limits, Linh Trận template validation, Tinh Luyện rank purchases, save migration and reset/offline invariants from the approved contract; no MVP1 behavior changes. If the Rebirth quote needs a missing log10 helper, implement it first in this same PR with boundary tests. Focused deterministic checks only, no broad balance simulation. | Astra High (save/reset/atomic currency) |
| AS-012B | P0 Thức Tỉnh UI/integration | AS-012A | Replace Cộng Hưởng in the same footer slot with Thức Tỉnh and its three tabs; preserve the four V16 footer items until AS-014 adds Dị Điểm. Reuse V16 frames/icons and 56 logical px rows where applicable. Use the five Huy-approved reference images in art/mvp2/concepts/thuc_tinh/; they remain reference-only and excluded from runtime import. Update EN/VI navigation and feature labels plus affected explanatory strings after the V12 `.po` changes land; no localization files change in this docs PR. Verify changed entry path and scoped UI states. | Sol Medium |
| AS-013 | P0 Siêu Việt/Thiên Phú/Tinh Thông | AS-012B | 10 Tái Sinh vòng hiện tại, 16 nodes, sequential branch prerequisites, build/respec, mastery chỉ active sau unlock, bonus riêng cao nhất, cycle counter reset theo contract; migration. | Sol Medium; Astra High focused design only for unresolved critical contracts |
| AS-014 | P0 Dị Điểm/Đột Phá/Dị Chất | AS-013 | Atomic quote/reward, lower-layer reset 1–9, lifetime vs cycle counters phân biệt, screen persist sau reset, guard Hợp Nhất, backup migration, reuse BigNumber log10 and add sqrt if required. | Astra High |
| AS-014A | P0 Dị Điểm Đồ/Hợp Nhất | AS-014 | Permanent milestone grant once, mốc 10 final breakthrough theo reset matrix, lock future Dị Điểm, unlock Thiên Thực, passive Dị Chất/s theo Essence không tiêu hao/cap, parity, no reward duplicate. | Astra High |
| AS-015 | P0 Tịnh Hóa/Nguyên Năng | AS-014A | Tinh Giới→Tinh Vân→Tinh Cầu→Tinh Thể→Nguyên Năng deterministic snapshot tick, Dị Chất cost and energy multiplier, parity. | Sol Medium; Astra High focused design only for unresolved numeric/parity contracts |
| AS-015A | P0 Ám Điện (Huy duyệt 01-01-2027) | AS-015 | 4 item, DP2/DP10, mua Dị Chất nguyên tử, 3 rank/item, save Core V2 schema 7→8 và offline snapshot, GM/ảnh UI theo [Core V2 contract](CORE_V2_CONTRACT.md#9-as-015a--ám-điện-huy-duyệt-01-01-2027). | CRITICAL; Dot trong lượt này |
| AS-016 | P0 Phân Thân 5 kỹ năng | AS-015A | 3/5/7 permanent gates, purchase Nguyên Năng, warning/setting, Luyện Ấn, Thăng Hoa, Tái Sinh threshold, Hồn Điện priority, Thiên Phú branch; wait on lower gates, no auto Đột Phá/offline reset, atomic cooldown/order. | Sol Medium; Astra High focused design only for unresolved currency/reset contracts |
| AS-017 | P1 Thiên Thực/Dị Vực/combat + Vàng/Mật Ấn/Cổ Phù | AS-016 | 3-rune DPS with bounded Essence/sec modifier, five stages 50–10–100–5–1, Huyết Vực valid kill reward, tier/map drop including Cổ Phù from elite/guard/boss only, initial 10 Mật Ấn gift once, farm/retry/first-clear ledger and migration. | Astra High |
| AS-017A | P1 Rương/Inventory/Trang Bị | AS-017 | Six slots, F–SSS, Mật Ấn chest and deterministic persisted RNG, grade unlocked by config, item comparison, equip swap/inventory, DPS hook, no duplicate rewards/save. | Astra High for RNG/transactions; Sol Medium UI |
| AS-017B | P1 Phân rã/Linh Năng/Nâng Rương | AS-017A | Dismantle unused item once, prevent equipped dismantle, Linh Năng progress/carry, Vàng charge and chest upgrade/odds atomic, save/load. | Sol Medium; Astra High if currency/rollback |
| AS-018 | P1 Cổ Vật thường/siêu cấp | AS-017B | Buy 5 Huyết Vực common with Vàng, first-clear Huyết Tâm once, level/cap/effect, inventory, modifier/migration. | Sol Medium |
| AS-018A | P1 Cổ Vật hiếm triệu hồi | AS-018 | 10 rare across unlocked milestones, Cổ Phù-only summon, true odds and new-item pity (draft 10 draws), first roll grants level 1, duplicate grants per-ID fragments (draft 10), fragment-only upgrades and atomic RNG/currency/ownership/fragment/pity persistence; rollback/idempotency and no real money. | Sol Medium with AS-017/017A RNG and transactions; otherwise Astra High |
| AS-019 | P1 Hiến Tế | AS-018A | At cap only, level→1, cap increases to approved limit and bonus permanent once; rare upgrade via per-ID fragments before sacrifice; preserve ownership/unspent fragments, modifier order and save/reset. | Sol Medium with clear contract and atomic infrastructure; targeted Astra High if needed |
| AS-020 | P1 UI higher layers/vertical slice | AS-019 | Fixed 5 footer icons; Thức Tỉnh occupies the existing Cộng Hưởng slot with 3 internal tabs; concept-driven Siêu Việt, Dị Điểm/Đồ/Tịnh Hóa/Phân Thân/Hợp Nhất, Thiên Thực Dị Vực/Trang Bị/Cổ Vật, map five icons, gear & relic quotes, representative scoped concept comparison (~80% resemblance, faithful frames/background/icons), EN/VI reduced motion. No new sixth footer. Thức Tỉnh concept art is a separate owner-approved asset update. | Sol Medium; split only if oversized and Huy approves |
| AS-021 | P1 Huyết Vực vertical slice QA/balance | AS-020 | Verify 1–10 breakthroughs pacing, passive Dị Chất, DPS, 50–10–100–5–1, Vàng/Mật Ấn/Cổ Phù drop/rương/gear/rarities/Cổ Vật/mảnh/bảo hiểm/hiến tế; Android, parity, tune approved configs. | Sol Medium; Astra if hard economy |
| AS-022 | P2 Hàn Vực | AS-021 | After Huyết Vương, Băng Đế, 5 common + Băng Phách, grade/pool/drop/mob config validated, reuse mechanic and staged art. | Terra/Luna Low data; Sol if logic |
| AS-023 | P2 Hư Không Giới | AS-022 | After Băng Đế, Hư Không Chi Chủ, 5 common + Hư Vô Chi Nhãn; 3 maps/15 common/10 rare/3 supreme; SSS and later region Developing; no duplicate grant. | Terra/Luna Low data; Sol if logic |
| AS-024 | P2 integrated MVP2 QA + Android | AS-023 | Entire regression, save v1 migration/backup, reset/counters/parity, RNG, all 3 maps, 6 gear slots, 28 artifacts, 8 currency, per-artifact fragments and pity, export, real Android, measure/tune balance with owner review and APK publish approval. | Sol Medium; Astra High for critical |
**Sau MVP2:** Cổ Vật Tối Thượng, Thử Thách, Chiều Không Gian, Khai Nguyên, thêm vùng, local Admin editor for configuration, no speculative code.

## Definition of Done
Mỗi task có acceptance criteria, code chạy được, test phù hợp, không regression đã biết, tài liệu cập nhật nếu thay đổi contract. Commit nhỏ theo task. Không đánh dấu done nếu chưa chạy test; ghi rõ test chưa chạy và lý do. MVP gate: chơi được toàn loop, offline không mất tiến trình, không crash khi reset, số lớn hiển thị đúng, UI dùng được trên Android. Chưa cần asset cuối cùng hoặc monetization.

## Risks
BigNumber precision → test boundary trước gameplay. Growth runaway → kiểm feasibility/ranh giới tại AS-012, simulator và playtest nhịp thật tại AS-021/024. Offline lag → benchmark/chunk. Scope creep → khóa MVP. AI context drift → AGENTS.md + docs + task ID. Roadmap có thể điều chỉnh sau mỗi phase.

## UI subtask gates (part of AS-001/009/010/011, not extra phases)
- [x] UI-001 (AS-001): Theme tokens, responsive shell, placeholder wireframe; verify reference viewports.
- [x] UI-002 (AS-009): Rune orbit/list, bulk buy, resource header, Soul Hall, reset and offline dialogs; verify domain integration.
- [ ] UI-003 (AS-010/011): Resonance, mastery, accessibility, reduced motion, screenshot/device QA; footer Ấn/Cộng Hưởng/Hồn Điện/Cài đặt cố định, Cộng Hưởng/Hồn Điện khóa đến Tái Sinh đầu tiên. Hồn Điện/Cộng Hưởng đã merge PR #26. Chuẩn hóa popup Thăng Hoa/Tái Sinh/chi tiết Hồn Điện bằng bảng so sánh 3 cột (UI_DESIGN.md) trong task polish riêng, trước QA MVP1.
- MVP1 V11 cập nhật [bộ Ấn Cổ Đại và Hồn Điện](art/mvp1/concepts/v11/README.md), đồng bộ Nguyệt Ấn, Nhật Ấn và Tuế Ấn trong Ấn Đồ và Cộng Hưởng. Giữ các mốc mở và hiệu ứng MVP1. Bản Android QA dùng versionCode 6.
- [ ] UI-004 (optional, after UI-002): approved original decorative assets; no blocker for MVP.

Use MODEL_ROUTING.md for model/effort selection and UI_DESIGN.md for acceptance. All tasks remain unverified until implementation/tests are performed.

## GitHub delivery gates (all tasks)
- [ ] One-time bootstrap: verify repository access, agree initial baseline scope, push main and create release from the same commit.
- For subsequent tasks, follow GIT_WORKFLOW.md: latest origin/release → correctly named task branch → implementation/tests → push → PR to release → owner approval → merge.
- A task passing acceptance tests is implemented, not delivered until approved and merged. Report PR status separately. Never mark a task merged before remote verification.

## Data subtask gates (DATA_DESIGN.md; within existing tasks)
- [x] DATA-001 (AS-003): JSON schemas, stable IDs, typed loader/cache, invalid config tests.
- [x] DATA-002 (AS-006): BigNumber save roundtrip, versioned migration, backup and recovery fixtures.
- [x] DATA-003 (AS-009): TRES theme/visual resources; gameplay remains independent.
- [x] DATA-004 (AS-011): CI verified JSON/TRES from the Android export and Python/Godot parity. Balance measurements are in [MVP1_QA.md](MVP1_QA.md).
No new phase; use existing task IDs and GitHub review gate.

## Modular/quality gates (MODULAR_ARCHITECTURE.md, CODE_QUALITY.md; within existing tasks)
- [x] MOD-001 (AS-001): canonical feature layout, thin main/bootstrap, naming/LOC/dependency checker fixtures and CI foundation.
- [x] MOD-002 (AS-004): feature handlers + explicit injection, snapshot isolation, deterministic tick order and post-commit events.
- [ ] MOD-003 (AS-005–010): feature ownership, tests, reset/save contracts preserved; no God Object/cycles.
- [x] MOD-004 (AS-011): CI/architecture checks, Android export verification and MVP1 regressions passed.
No additional phase; no task marked complete by this document. Every PR includes check output, warnings/exceptions and owner approval per GIT_WORKFLOW.


### Owner-approved MVP2 Thức Tỉnh / cycle gate refinement
AS-012A is the sequential domain/data/migration/reset contract task after MVP1 acceptance and AS-012; AS-012B is the dependent UI/integration task. AS-012B uses the approved five concept references in `art/mvp2/concepts/thuc_tinh/README.md`; they are reference-only and excluded from Godot imports. The five images are approved and may be used as this baseline. The shared implementation rules are in `UI_IMPLEMENTATION_SPEC.md`. AS-021/024 retain broad balance and integrated QA. No implementation before MVP1 acceptance. Optional Thử Thách Siêu Việt moves to MVP3.
