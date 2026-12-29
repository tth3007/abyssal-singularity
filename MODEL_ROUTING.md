# Model routing and token budget — v0.2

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

## MVP2 task mapping (AS-012–024, planned, not started)
Use ROADMAP.md acceptance gates and MVP2_DESIGN.md. Prefer sequential critical path; scope a task from the latest merged release. Choose runtime-supported equivalents, record actual usage.

| AS | Classification | Default route | Escalation / reason |
|---|---|---|---|
| 012 | CONTRACT / focused safety review | Sol medium for contract and minimal deterministic checks | Astra high only for unresolved save/reset/economy invariants; no broad balance sweeps or repeated tuning |
| 013 | FEATURE | Sol medium | Astra high only if persistent/reset or cross-system invariants |
| 014 | CRITICAL | Astra high | Singularity reset, BigNumber reward, migration/atomicity |
| 015 | FEATURE with numeric risks | Sol medium | Astra high for Tinh Hạch production parity/overflow or Energy economy invariants |
| 016 | FEATURE / currency and reset safety | Sol medium for fixed Phân Thân skills and UI | Astra high for Energy spend/ownership/save/reset invariants, never unrestricted automation |
| 017 | CRITICAL | Astra high | Combat state/kill reward Gold/first-clear/retry/save; Sol for reviewable UI plumbing |
| 018 | FEATURE | Sol medium | Astra high if Gold transaction, migration or modifier invariants require it |
| 019 | CRITICAL | Astra high | Sacrifice reset/atomic persistent permanent bonus and modifier ordering |
| 020 | UI_BUILD | Sol medium | Terra low/medium for screenshots; image tool for separately approved art |
| 021 | BALANCE | Sol medium | Huyết Ngục measured vertical-slice tuning; Astra high for hard economy analysis |
| 022–023 | ROUTINE / FEATURE | Luna or Terra low for data-only content and mapping | Sol medium if loaders/new mechanics/complex tests; Image Generation for approved sprites/relic visual batch |
| 024 | FEATURE / QA / BALANCE | Sol medium | integrated MVP2 pacing/balance, regression and device evidence; Astra high for critical regressions |

A model tier is not approval to ship. Critical tasks need evidence and the same exact-head owner review. Reuse staged art, do not regenerate approved assets. Keep private drafts and source-scope art separate from production exports until activated in the approved task.

## Context and usage rules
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
