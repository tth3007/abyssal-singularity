# Abyssal Singularity — Roadmap

Draft v0.1. Solo developer + AI. Thời gian là ước lượng, không phải deadline. Ưu tiên vertical slice trước nội dung dài hạn.

| Phase | Dự kiến | Deliverables | Exit gate |
|---|---|---|---|
| 0 | 1–2 ngày | Godot project, docs, test runner | Project mở và chạy scene trống |
| 1 | Tuần 1–2 | BigNumber, config, state, fixed tick, 1 Rune, save/offline | Tests số lớn, save roundtrip, online/offline parity |
| 2 | Tuần 3–4 | 10 Rune, bulk buy, Ascension, Rebirth, Soul shop, UI | Chơi từ start đến Rebirth, reset đúng matrix |
| 3 | Tuần 5–6 | Resonance, mastery tracking, polish, Android MVP | Playtest, không blocker, save recovery, Android smoke test |
| 4 | Tuần 7–9 | Talent, Singularity, generators | GDD bổ sung công thức và reset, test progression |
| 5 | Tuần 10–11 | Automation rules, presets | Không infinite reset, rule priority đúng |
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
- [x] AS-008 Ascension, Rebirth, Soul shop, reset tests.
- [x] AS-009 Main UI, Rune orbit, buy modes, reset preview (implementation merged in PR #15).
- [x] AS-009 Android playtest hotfix (merged in #16): visible, dismissible dialogs with old-save/offline recovery, compact header, selectable orbit and single detail, and icon-only footer.
- [x] AS-010 Resonance, mastery, tooltip, reduced motion (implementation verified in PR #17).
- [ ] AS-011 Android export, device QA, balance playtest. PR #18 đã bổ sung export CI. Lượt cân bằng kế tiếp cập nhật gain và hệ số giá; xem [kết quả đo và checklist QA](MVP1_QA.md). Kiểm thử trên Android thật vẫn chờ.
- [ ] AS-012+ Post-MVP design review trước khi code.

## Definition of Done
Mỗi task có acceptance criteria, code chạy được, test phù hợp, không regression đã biết, tài liệu cập nhật nếu thay đổi contract. Commit nhỏ theo task. Không đánh dấu done nếu chưa chạy test; ghi rõ test chưa chạy và lý do. MVP gate: chơi được toàn loop, offline không mất tiến trình, không crash khi reset, số lớn hiển thị đúng, UI dùng được trên Android. Chưa cần asset cuối cùng hoặc monetization.

## Risks
BigNumber precision → test boundary trước gameplay. Growth runaway → simulator và playtest theo milestone. Offline lag → benchmark/chunk. Scope creep → khóa MVP. AI context drift → AGENTS.md + docs + task ID. Roadmap có thể điều chỉnh sau mỗi phase.

## UI subtask gates (part of AS-001/009/010/011, not extra phases)
- [x] UI-001 (AS-001): Theme tokens, responsive shell, placeholder wireframe; verify reference viewports.
- [x] UI-002 (AS-009): Rune orbit/list, bulk buy, resource header, Soul Shop, reset and offline dialogs; verify domain integration.
- [ ] UI-003 (AS-010/011): Resonance, mastery, accessibility, reduced motion, screenshot/device QA.
- [ ] UI-004 (optional, after UI-002): approved original decorative assets; no blocker for MVP.

Use MODEL_ROUTING.md for model/effort selection and UI_DESIGN.md for acceptance. All tasks remain unverified until implementation/tests are performed.

## GitHub delivery gates (all tasks)
- [ ] One-time bootstrap: verify repository access, agree initial baseline scope, push main and create release from the same commit.
- For subsequent tasks, follow GIT_WORKFLOW.md: latest origin/release → correctly named task branch → implementation/tests → push → PR to release → owner approval → merge.
- A task passing acceptance tests is implemented, not delivered until approved and merged. Report PR status separately. Never mark a task merged before remote verification.

## Data subtask gates (V4; within existing tasks)
- [x] DATA-001 (AS-003): JSON schemas, stable IDs, typed loader/cache, invalid config tests.
- [x] DATA-002 (AS-006): BigNumber save roundtrip, versioned migration, backup and recovery fixtures.
- [x] DATA-003 (AS-009): TRES theme/visual resources; gameplay remains independent.
- [x] DATA-004 (AS-011): CI verified JSON/TRES from the Android export and Python/Godot parity. Balance measurements are in [MVP1_QA.md](MVP1_QA.md).
No new phase; use existing task IDs and GitHub review gate.

## Modular/quality gates (V5; within existing tasks)
- [x] MOD-001 (AS-001): canonical feature layout, thin main/bootstrap, naming/LOC/dependency checker fixtures and CI foundation.
- [x] MOD-002 (AS-004): feature handlers + explicit injection, snapshot isolation, deterministic tick order and post-commit events.
- [ ] MOD-003 (AS-005–010): feature ownership, tests, reset/save contracts preserved; no God Object/cycles.
- [x] MOD-004 (AS-011): CI/architecture checks, Android export verification and MVP1 regressions passed.
No additional phase; no task marked complete by this document. Every PR includes check output, warnings/exceptions and owner approval per GIT_WORKFLOW.
