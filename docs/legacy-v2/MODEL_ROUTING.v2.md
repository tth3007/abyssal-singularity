> **LEGACY V2 — PENDING FOR V3.** Historical V2 reference only; not an active V3 requirement. V2 completion statuses below are historical and unchanged. No gameplay, UI scene or workflow is carried into V3 unless separately approved.

# Model routing and token budget — v0.3

> **Core V2 (target, chưa áp dụng runtime vc13):** Xem [CORE_V2_CONTRACT.md](CORE_V2_CONTRACT.md). Khi AS-CORE2-A/B triển khai, contract mới có ưu tiên đối với các công thức, mốc economy, offline và save đã thay đổi; nội dung cũ dưới đây là baseline Core V1/vc13. Core V2 dùng save mới tách biệt real/QA, không migrate hoặc ghi vào save V1. AS-CORE2-C dùng Dot/Markdown-only; AS-CORE2-A Astra High (BigNumber, reset, state, offline, isolation), AS-CORE2-B Sol Medium (UI/QA). Không có migration V1. Tuân approval, local checks và tiết kiệm token hiện hữu.


Goal: lowest cost per accepted task, not lowest model price alone. Model names are preferred families, not guaranteed Codex entitlements. Resolve against runtime-supported models/efforts; never invent model IDs. API pricing and subscription quota are different. No measured savings yet.

## Routing matrix
| Task class | Preferred model | Effort | Escalation |
|---|---|---|---|
| ROUTINE: labels, JSON, docs, simple config | Luna (or cheapest available) | low | Terra/Sol if validation fails |
| VISUAL_REVIEW: screenshot, spacing, colors | Terra | low/medium | Sol for complex layout |
| UI_BUILD: Godot scenes, components, basic shader | Sol | low/medium | Astra for unresolved rendering/performance |
| FEATURE: gameplay, tests, persistence | Sol | medium | Astra for cross-system invariants |
| CRITICAL: BigNumber, reset/offline parity, save migration, architecture | Astra | high | higher effort only with evidence/approval |
| BALANCE: simulation and tuning | Sol for scripts; Astra for difficult analysis | medium/high | require measured playtest |
| IMAGE: new visual asset | Image Generation tool | separate | approve batch/variants first |

Prefer GPT-6 Luna, GPT-6.1 Terra, GPT-6.2 Sol, GPT-6.3 Astra or available equivalents; these are API examples, not guaranteed Codex picker entries. Fallback to current model at lowest supported suitable effort; if effort cannot be changed, report recommendation only.

## Classification algorithm (before editing)
1. Read AGENTS.md, task entry in ROADMAP.md and relevant contract sections. Identify deliverable, affected modules, dependencies, risks and acceptance tests.
2. Score: scope (0 single localized change, 1 one module, 2 cross-module); risk (0 cosmetic/docs, 1 reversible logic, 2 save/currency/reset/numerical invariants); uncertainty (0 explicit, 1 some investigation, 2 unknown root cause). Score 0–1 routine, 2–3 standard, 4–6 complex. Critical invariants override score to CRITICAL. Image output routes to image tool; screenshot review is not image generation.
3. Choose matrix model and lowest suitable effort. Split mixed tasks only if independent and cheaper; avoid delegation for tiny changes or shared-file edits. One coordinator, at most two independent workers by default; never launch parallel agents just to classify a task.
4. If runtime supports model selection/delegation, request the supported model and record actual model only when confirmed. Otherwise continue safe small tasks on current model; for expensive/critical tasks report recommendation and ask user to select it before proceeding. AGENTS.md alone cannot change the active model or create threads.
5. Run focused tests. After two failed targeted attempts, stop, summarize evidence and recommend next tier; escalate earlier for corruption/invariant risks. Do not repeatedly retry expensive tasks. No extra-high effort or large asset batch without user approval.

## Task mapping
AS-001 Sol low; AS-002 Astra high; AS-003 Luna/Terra low (Sol if schema logic complex); AS-004 Sol medium, Astra for numerical invariants; AS-005 Sol medium; AS-006 Astra high for migration/recovery design, Sol for implementation; AS-007 Astra high for parity design, Sol for implementation; AS-008 Sol medium with Astra review for reset invariants; AS-009 Sol medium, Terra for screenshot review, image tool only for approved assets; AS-010 Sol medium; AS-011 Sol medium, Astra only for hard defects. UI-001 Terra/Sol low; UI-002 Sol medium; UI-003 Terra low; UI-004 image tool if approved.

## MVP2 task mapping (V4, planned, not started)
Read ROADMAP.md and MVP2_DESIGN.md V4. Critical path follows approved/merged dependencies and exact-head review. No extra tasks unless approved.
| AS | Classification | Default | Escalation reason |
|---|---|---|---|
| 012 | CONTRACT | Sol Medium | Reuse sound proposal formulas and candidate data after narrow checks. Astra High only for targeted unresolved modifier, reset, save or BigNumber invariants. No code, mandatory second full review or broad simulation. |
| 012A | CRITICAL | Astra High | Thức Tỉnh migration, reset and atomic Hồn Thạch/rank transactions. If the Rebirth reward needs a missing BigNumber log10 helper, implement it first in this PR with boundary tests. |
| 012B | UI_BUILD | Sol Medium | Thức Tỉnh three-tab integration; concept art is a separately approved asset task |
| 013 | FEATURE / HYBRID | Sol Medium | Astra High designs unresolved mastery crossing, parity or reset invariants, then Sol Medium implements. With a clear contract, start in Sol and verify invariants directly. |
| 014/014A | CRITICAL | Astra High | Atomic lower reset, reward, final Hợp Nhất passive and migration. AS-014 reuses the log10 helper and adds sqrt only if required by the approved contract. |
| 015 | FEATURE / HYBRID | Sol Medium | Astra High designs unresolved snapshot tick, BigNumber or parity invariants, then Sol Medium implements. Escalate implementation on evidence. |
| 016 | FEATURE / HYBRID | Sol Medium | Astra High designs unresolved currency, ordering or reset guards, then Sol Medium implements. Escalate implementation on evidence. |
| 017 | CRITICAL | Astra High | combat ledger, RNG drop, Vàng/Mật Ấn/Cổ Phù, first-clear |
| 017A | CRITICAL | Astra High | equipment chest RNG persistence and atomic inventory |
| 017B | FEATURE | Sol Medium | Astra High dismantle/currency/XP/upgrade rollback |
| 018/018A | FEATURE / CRITICAL | Sol Medium if AS-018A reuses AS-017/017A RNG and transaction infrastructure | Otherwise Astra High for AS-018A. Preserve Cổ Phù, per-ID fragments on duplicates, ten-draw pity, one owned instance per ID and atomic persistence. |
| 019 | FEATURE / CRITICAL | Sol Medium with clear contract and shared atomic transactions | Use targeted Astra High review or implementation where invariants require it. Verify cap, currency, ledger and reset. |
| 020 | UI_BUILD | Sol Medium | Split into 2–3 PRs only if scope proves too large and Huy approves. Preserve faithful frames, backgrounds and icons and make one scoped visual comparison. |
| 021 | BALANCE | Sol Medium | Astra High complex pacing/economy analysis |
| 022–023 | DATA/FEATURE | Luna/Terra Low for data-only | Sol when logic is needed. |
| 024 | QA/BALANCE | Sol Medium | Astra High critical regression |
AS-012 confirms available BigNumber log10, sqrt and threshold helpers and records required boundaries. It implements no helpers. AS-012A handles its log10 dependency in the same PR before the reward formula, with zero, threshold and large-exponent tests as applicable.

Critical boundary checks and exact-head PR owner approval remain required. No premium default for routine. Reuse approved art; no speculative changes.

## Context and usage rules
- Pure Markdown-only tasks follow the AGENTS.md/GIT_WORKFLOW.md documentation verification rule: ROUTINE / low effort, inspect diff and links/contract references, no local Godot or simulation. AS-012 reuses sound proposal formulas/values after narrow invariant and feasibility checks rather than re-deriving or retuning them; record concrete exceptions for review. Do not bypass required CI; one validation batch where possible, read only summaries and failed steps.
- Read only relevant source files/contract sections after initial project orientation; use task ID, targeted search and diffs; do not paste whole repo, large logs or generated assets into prompts.
- Reuse stable docs, summarize handoff in <= 200 words, keep one task per session when practical. Do not duplicate tests or reread unchanged files unnecessarily. From MVP2, AGENTS.md phased QA scopes local checks to Godot import/start, changed entry path and minimal critical invariant tests; let required CI run instead of repeatedly running the full local checklist. Run the full checklist at the integrated MVP gate, not every routine AS. AS-012 is a contract gate with initial approved values and only minimum feasibility/safety checks; defer broad balance simulation and iterative tuning to AS-021 and AS-024.
- Log task ID, class, score, recommended/actual model (unknown if unavailable), effort, attempts, input/output/reasoning tokens and elapsed time if exposed, result and test status. Do not fabricate usage. Compare cost per successful task over at least 10 representative tasks; API usage does not imply Codex quota.
- Example: `AS-009 | UI_BUILD | 3 | Sol/unknown | medium | 1 | usage unavailable | tests pending`.

## Runtime integration
Manual Codex: agent outputs recommended model/effort; user selects if needed. Supported subagent runtimes: configure actual models using documented runtime configuration; verify capabilities first. Agents API supports requesting per-subagent models via instructions but the coordinator may choose differently; this is not an enforced allowlist. Do not assume API configuration applies to Codex UI. No API calls, paid automation or credential setup without approval.

References (checked 2026-12-28):
- https://developers.openai.com/api/docs/guides/deployment-checklist
- https://developers.openai.com/api/docs/guides/agents-api/multi-agent
- https://developers.openai.com/api/docs/guides/agents-api/observability

## Data tasks (DATA_DESIGN.md)
JSON content edits and simple TRES token changes: cheapest suitable model, low. Typed loader/validator, Resource classes, simulator implementation: Sol or equivalent low/medium. Save migration, BigNumber serialization, cross-system economy invariants: critical routing; stronger model when justified. Follow DATA_DESIGN.md. Measure actual usage if exposed; no promised savings.

## Modular refactoring (MODULAR_ARCHITECTURE.md, CODE_QUALITY.md)
Classify localized script extraction/rename as routine or standard by risk; simple unchanged-behavior cleanup cheapest suitable model low, feature extraction Sol or equivalent medium, cross-module dependency/invariant/save refactor critical (stronger model as justified, owner approval first). Read affected feature, public contracts and tests only; no whole-repository refactor for LOC. Quality checks and deterministic regression evidence required. Runtime model availability and escalation rules remain unchanged.


## Thức Tỉnh documentation and visual references
The docs-only contract, templates, reset matrix, shared UI implementation guidance and approved reference images are routine documentation/data artifacts: route to Luna Low where available. Do not claim actual model selection unless the runtime exposes it. Domain implementation remains gated on MVP1 acceptance and AS-012; escalate only for unresolved save/reset/currency invariants per the existing routing table. Broad balance simulation belongs to AS-021/024, not this documentation update.


### AS-015A — Ám Điện (owner-approved addendum)
CRITICAL when changing integer wallet, save, rounding or offline snapshot; use Astra High / Opus high if delegated. UI_BUILD/FEATURE with approved contract uses Sol Medium / Sonnet medium. Dot implements this approved task directly; no Codex quota consumed. Exact-head CI, owner review and V2 save compatibility are mandatory.
