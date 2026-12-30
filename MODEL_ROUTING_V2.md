# Model routing and token budget — v0.3 (proposal)

**Status:** Proposal derived from `MODEL_ROUTING.md` v0.2. Not approved; v0.2 stays authoritative until the owner approves this file. Only the MVP2 task mapping and the items listed in "Changes from v0.2" differ. No measured savings yet.

Goal: lowest cost per accepted task, not lowest model price alone. Model names are preferred families, not guaranteed Codex entitlements. Resolve against runtime-supported models/efforts; never invent model IDs. API pricing and subscription quota are different.

## Changes from v0.2
1. AS-012: contract gate now splits drafting (Sol Medium) from an Astra High review of modifier order, reset matrix and save/offline contracts.
2. AS-013: Sol Medium implements; Astra High designs the mastery threshold-crossing rule (batch crossing inside one tick, online/offline parity) before implementation.
3. AS-015 and AS-016: reclassified from FEATURE to CRITICAL with the hybrid pattern (Astra High design, Sol Medium implementation), as used for AS-006/007.
4. AS-018A: Sol Medium only when it reuses the AS-017A RNG service; otherwise Astra High.
5. AS-019: Sol Medium with Astra High review, when AS-018/018A already provide the atomic transaction infrastructure.
6. New explicit deliverable: BigNumber `log10`/`sqrt`/threshold helpers (CRITICAL). Contract in AS-012, implementation in AS-014 (owner decision). Dependency risk: see "Dependency risk" below.
7. AS-020: flagged as oversized; split into at most three PRs unless the owner keeps it as one.
8. Removed stale V3 terms ("Cổ Phù", "pity/fragment"). V4 has no pity or fragments and forbids duplicate Cổ Vật.

## Routing matrix
| Task class | Preferred model | Effort | Escalation |
|---|---|---|---|
| ROUTINE: labels, JSON, docs, simple config | Luna (or cheapest available) | low | Terra/Sol if validation fails |
| VISUAL_REVIEW: screenshot, spacing, colors | Terra | low/medium | Sol for complex layout |
| UI_BUILD: Godot scenes, components, basic shader | Sol | low/medium | Astra for unresolved rendering/performance |
| FEATURE: gameplay, tests, persistence | Sol | medium | Astra for cross-system invariants |
| CRITICAL: BigNumber, reset/offline parity, save migration, RNG ledgers, atomic currency, architecture | Astra | high | higher effort only with evidence/approval |
| HYBRID: critical design with routine implementation | Astra high for design and invariant review; Sol medium for implementation | mixed | Astra for any implementation defect touching the invariant |
| BALANCE: simulation and tuning | Sol for scripts; Astra for difficult analysis | medium/high | require measured playtest |
| IMAGE: new visual asset | Image Generation tool | separate | approve batch/variants first |

Prefer GPT-6 Luna, GPT-6.1 Terra, GPT-6.2 Sol, GPT-6.3 Astra or available equivalents; these are API examples, not guaranteed Codex picker entries. Fallback to current model at lowest supported suitable effort; if effort cannot be changed, report recommendation only.

## Classification algorithm (before editing)
1. Read AGENTS.md, task entry in ROADMAP.md and relevant contract sections. Identify deliverable, affected modules, dependencies, risks and acceptance tests.
2. Score: scope (0 single localized change, 1 one module, 2 cross-module); risk (0 cosmetic/docs, 1 reversible logic, 2 save/currency/reset/numerical invariants); uncertainty (0 explicit, 1 some investigation, 2 unknown root cause). Score 0–1 routine, 2–3 standard, 4–6 complex. Critical invariants override score to CRITICAL. Image output routes to image tool; screenshot review is not image generation.
3. Choose matrix model and lowest suitable effort. Split mixed tasks only if independent and cheaper; avoid delegation for tiny changes or shared-file edits. One coordinator, at most two independent workers by default; never launch parallel agents just to classify a task.
4. If runtime supports model selection/delegation, request the supported model and record actual model only when confirmed. Otherwise continue safe small tasks on current model; for expensive/critical tasks report recommendation and ask user to select it before proceeding. AGENTS.md alone cannot change the active model or create threads.
5. Run focused tests. After two failed targeted attempts, stop, summarize evidence and recommend next tier; escalate earlier for corruption/invariant risks. Do not repeatedly retry expensive tasks. No extra-high effort or large asset batch without user approval.

## Task mapping (MVP1, unchanged)
AS-001 Sol low; AS-002 Astra high; AS-003 Luna/Terra low (Sol if schema logic complex); AS-004 Sol medium, Astra for numerical invariants; AS-005 Sol medium; AS-006 Astra high for migration/recovery design, Sol for implementation; AS-007 Astra high for parity design, Sol for implementation; AS-008 Sol medium with Astra review for reset invariants; AS-009 Sol medium, Terra for screenshot review, image tool only for approved assets; AS-010 Sol medium; AS-011 Sol medium, Astra only for hard defects. UI-001 Terra/Sol low; UI-002 Sol medium; UI-003 Terra low; UI-004 image tool if approved.

## MVP2 task mapping (V4, planned, not started)
Read ROADMAP.md and MVP2_DESIGN.md V4. Critical path follows approved/merged dependencies and exact-head review. No extra tasks unless approved.
| AS | Classification | Default | Escalation / reason |
|---|---|---|---|
| 012 | CONTRACT | Sol Medium drafts; Astra High reviews modifier order, reset matrix, save/offline/atomic contracts and the BigNumber `log10` contract | Reason: every later AS depends on it; unresolved invariants exist (modifier order across Thiên Phú, Tinh Thông, Cộng Hưởng, Tinh Luyện, Linh Trận, Cổ Vật; numerics above 1e300). No broad simulations |
| 012A | CRITICAL | Astra High | Thức Tỉnh migration, reset, atomic Hồn Thạch/rank transactions. Must not depend on BigNumber `log10`/`sqrt` before AS-014 delivers them; see "Dependency risk" |
| 012B | UI_BUILD | Sol Medium | Thức Tỉnh three-tab integration; concept art is a separately approved asset task |
| 013 | HYBRID | Astra High designs the threshold-crossing rule for mastery batches inside a tick and online/offline parity; Sol Medium implements talents/mastery/reset counters | Astra High if the core tick, reset or save changes |
| 014/014A | CRITICAL | Astra High | atomic lower reset, reward, final Hợp Nhất non-consuming passive, migration. AS-014 also implements the BigNumber `log10`/`sqrt`/threshold helpers specified in the AS-012 contract, as its first commit with boundary tests (values above 1e300, zero/negative input, precision) |
| 015 | HYBRID (CRITICAL design) | Astra High designs the four-tier snapshot tick, BigNumber and parity; Sol Medium implements | Astra High for any parity defect |
| 016 | HYBRID (CRITICAL design) | Astra High designs auto-reset order, overspend and reset-loop guards; Sol Medium implements | Astra High for currency/reset hazards |
| 017 | CRITICAL | Astra High | combat ledger, RNG drop, Vàng/Mật Ấn, first-clear |
| 017A | CRITICAL | Astra High | equipment chest RNG persistence (counter-based RNG), atomic inventory |
| 017B | FEATURE | Sol Medium | Astra High for dismantle/currency/XP/upgrade rollback |
| 018 | FEATURE | Sol Medium | Astra High if ownership or currency transaction design is new |
| 018A | FEATURE | Sol Medium only when reusing the AS-017A RNG service | Astra High if it needs its own RNG/ledger; rare summon, true probability, no duplicate Cổ Vật, transactional cost and ownership (no pity or fragments in V4) |
| 019 | FEATURE | Sol Medium with Astra High review | Astra High when AS-018/018A do not already provide atomic transaction infrastructure; Hiến Tế cap/permanent bonus/atomic reset |
| 020 | UI_BUILD | Sol Medium | oversized scope; split into at most three PRs unless the owner keeps one. ~80% concept resemblance; faithful frames/borders/background/icons; Terra Low scoped screenshot review |
| 021 | BALANCE | Sol Medium | Astra High complex pacing/economy analysis; measured playtest required |
| 022–023 | DATA/FEATURE | Terra/Luna Low | Sol Medium for new mechanic, first-clear unlock chains or resistance/drop tables; run `check_json` before handing to a cheaper model |
| 024 | QA/BALANCE | Sol Medium | Astra High for the critical regression (save v1 migration/backup, reset/counters/parity, RNG) |
Critical boundary checks and exact-head PR owner approval remain required. No premium default for routine. Reuse approved art; no speculative changes.

## Context and usage rules
- Read only relevant source files/contract sections after initial project orientation; use task ID, targeted search and diffs; do not paste whole repo, large logs or generated assets into prompts.
- Reuse stable docs, summarize handoff in <= 200 words, keep one task per session when practical. Do not duplicate tests or reread unchanged files unnecessarily. From MVP2, AGENTS.md phased QA scopes local checks to Godot import/start, changed entry path and minimal critical invariant tests; let required CI run instead of repeatedly running the full local checklist. Run the full checklist at the integrated MVP gate, not every routine AS. AS-012 is a contract gate with initial approved values and only minimum feasibility/safety checks; defer broad balance simulation and iterative tuning to AS-021 and AS-024.
- Log task ID, class, score, recommended/actual model (unknown if unavailable), effort, attempts, input/output/reasoning tokens and elapsed time if exposed, result and test status. Do not fabricate usage. Compare cost per successful task over at least 10 representative tasks; API usage does not imply Codex quota.
- For HYBRID tasks, log the design pass and the implementation pass separately, so the cost of the hybrid pattern can be compared with Astra-only routing.
- Example: `AS-009 | UI_BUILD | 3 | Sol/unknown | medium | 1 | usage unavailable | tests pending`.

## Runtime integration
Manual Codex: agent outputs recommended model/effort; user selects if needed. Supported subagent runtimes: configure actual models using documented runtime configuration; verify capabilities first. Agents API supports requesting per-subagent models via instructions but the coordinator may choose differently; this is not an enforced allowlist. Do not assume API configuration applies to Codex UI. No API calls, paid automation or credential setup without approval.

References (checked 2026-12-28, carried over from v0.2; not rechecked for this proposal):
- https://developers.openai.com/api/docs/guides/deployment-checklist
- https://developers.openai.com/api/docs/guides/agents-api/multi-agent
- https://developers.openai.com/api/docs/guides/agents-api/observability

## Data tasks (DATA_DESIGN.md)
JSON content edits and simple TRES token changes: cheapest suitable model, low. Typed loader/validator, Resource classes, simulator implementation: Sol or equivalent low/medium. Save migration, BigNumber serialization, cross-system economy invariants: critical routing; stronger model when justified. Follow DATA_DESIGN.md. Measure actual usage if exposed; no promised savings.

## Modular refactoring (MODULAR_ARCHITECTURE.md, CODE_QUALITY.md)
Classify localized script extraction/rename as routine or standard by risk; simple unchanged-behavior cleanup cheapest suitable model low, feature extraction Sol or equivalent medium, cross-module dependency/invariant/save refactor critical (stronger model as justified, owner approval first). Read affected feature, public contracts and tests only; no whole-repository refactor for LOC. Quality checks and deterministic regression evidence required. Runtime model availability and escalation rules remain unchanged.

## Thức Tỉnh documentation and visual references
The docs-only contract, templates, reset matrix, shared UI implementation guidance and approved reference images are routine documentation/data artifacts: route to Luna Low where available. Do not claim actual model selection unless the runtime exposes it. Domain implementation remains gated on MVP1 acceptance and AS-012; escalate only for unresolved save/reset/currency invariants per the existing routing table. Broad balance simulation belongs to AS-021/024, not this documentation update.

## Dependency risk: BigNumber `log10` before AS-014
AS-012A precedes AS-014, but the approved MVP2 Rebirth reward draft (`MVP2_THUC_TINH_DESIGN.md` section 6) uses `log10(E) - log10(T_i)`. AS-012A therefore cannot switch Rebirth to that formula using helpers that only AS-014 delivers. AS-012 must resolve this in the contract. Options, to be chosen at AS-012:
- (a) AS-012A keeps the MVP1 Rebirth reward formula; the switch to the MVP2 formula moves to AS-014, after the helpers land. Lowest risk, but changes the AS-012A scope in ROADMAP.md.
- (b) The helper is delivered as a small separate CRITICAL PR before AS-012A. Contradicts the owner's assignment to AS-014, so it needs explicit approval.
Default until AS-012 decides: option (a).

## Decisions and open items
1. Decided (owner): hybrid pattern for AS-013, AS-015 and AS-016.
2. Decided (owner): AS-012 owns the `log10`/`sqrt` contract; AS-014 implements it. Open: pick option (a) or (b) above.
3. Open: AS-020 stays one PR or splits.
4. Open: replace MODEL_ROUTING.md with this file only after approval; until then v0.2 applies.
