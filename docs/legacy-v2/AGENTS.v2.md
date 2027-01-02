> **LEGACY V2 — PENDING FOR V3.** Historical V2 reference only; not an active V3 requirement. V2 completion statuses below are historical and unchanged. No gameplay, UI scene or workflow is carried into V3 unless separately approved.

# AGENTS.md — Abyssal Singularity

> **Core V2 QA · Huy, 31-12-2026** — Quy định này thay thế hướng dẫn GM cũ bên dưới. Bản QA chơi và dùng GM trên cùng một MainShell, GameManager và save `user://core_v2/qa`. Giữ baseline màn chơi GM vc13 theo concept chương Core V2 mới nhất; nhãn QA và tốc độ chỉ ở cuối Cài đặt (và trong bảng GM), không chiếm header. Đóng công cụ trở về chính phiên đó. Reset phải xác nhận, đưa về game mới ×1. Đo pacing từ đầu ở ×1, không dùng lệnh GM. Bản thường tắt GM và chỉ dùng `user://core_v2/real`. Hai bản không dùng chung save, không đụng dữ liệu V1.

> **Owner rule (31-12-2026): branch separation.** `release` is the frozen Core V1 baseline (vc13). All Core V2 and later work, including feature/fix/test branches, Codex tasks, CI, APK exports and versionCode changes, uses the latest `origin/release2` as its base and PR destination. Do not merge or push V2 work into `release`. Existing examples below that say `release` describe V1; for Core V2 substitute `release2`. Exact-head CI and separate owner merge approval still apply. Do not alter repository/default-branch settings or signing environment rules without owner approval.


> **Core V2 (target, chưa áp dụng runtime vc13):** Xem [CORE_V2_CONTRACT.md](CORE_V2_CONTRACT.md). Khi AS-CORE2-A/B triển khai, contract mới có ưu tiên đối với các công thức, mốc economy, offline và save đã thay đổi; nội dung cũ dưới đây là baseline Core V1/vc13. Core V2 dùng save mới tách biệt real/QA, không migrate hoặc ghi vào save V1. **AS-CORE2-C → A → B → AS-015A (Ám Điện) → AS-016.** Contract chỉ docs, logic/mutation/safety ở A, UI/QA ở B. Quy tắc online/offline parity được thay có chủ ý cho Core V2: credit fixed-snapshot, không lặp tick; GM vẫn chỉ dùng cho test tính năng, không dùng pacing. Không tự đổi schema/branch/release hoặc bỏ gate review.


## Mission
Build an original offline idle incremental game in Godot 4.x, typed GDScript, Android portrait first. Communicate in Vietnamese unless asked otherwise; code identifiers and comments in English. Do not clone Revolution Idle assets or UI.

## Goals (owner priority)
1. **Gameplay first:** prioritize correct, stable, enjoyable mechanics, progression, save/reset safety, and responsive interaction. Preserve approved contracts and test critical invariants; never trade these for cosmetic polish.
2. **Visual target: approximately 80% overall resemblance** to the latest approved concept, as a qualitative judgment, not a pixel-difference score. Prioritize layout, original icon artwork and identity, and frame/border treatment. Keep the palette and required states readable. Minor background, spacing and glow differences are acceptable.
3. **Token-efficient implementation:** reuse shared Theme, nine-slice frames, approved assets and components; one scoped screenshot comparison pass, correct material deviations only, and defer minor polish to integrated QA. Do not repeatedly render or iterate for pixel-perfect appearance. Never weaken gameplay, accessibility, or required CI/approval gates.
4. **Batch-first for MVP1 V10:** fix functional blockers first, apply the approved visual changes together, then run one local import/start and focused regression pass with one representative in-game screenshot comparison. Correct material deviations and blockers before a single validation push.

## Read before coding
For every new task or resumed task after a quota reset, fetch the latest `origin/release` and reconcile the task branch with it without overwriting ongoing work. Re-read the current named documents and the latest approved concept manifest; cached older instructions are not authoritative.
1. `ideal.md` — vision and scope.
2. `GDD.md` — gameplay rules, formulas, reset matrix.
3. `ARCHITECTURE.md` — technical contracts.
4. `ROADMAP.md` — current task and acceptance gates.
5. `GIT_WORKFLOW.md` — mandatory GitHub connection, branch, PR and approval policy.
6. `DATA_DESIGN.md` — mandatory for config, resources, balancing and persistence.
7. `MODULAR_ARCHITECTURE.md` and `CODE_QUALITY.md` — mandatory architecture, extraction and CI rules.
8. `MODEL_ROUTING.md` — model/effort; `UI_DESIGN.md` and `LOCALIZATION.md` for UI/player-facing text.
9. For MVP2, read `MVP2_DESIGN.md`, `MVP2_THUC_TINH_DESIGN.md`, the assigned AS in `ROADMAP.md`, and `MVP2_MASTERY_PLAN.md` for Mastery/Siêu Việt. At AS-012, consult `MVP2_RESOURCE_PROPOSAL.md` for provisional values only; owner-approved design and explicit AS-012 approval take precedence, including Cổ Phù and per-ID rare fragments/pity. Reuse proposal formulas and initial values that pass narrow arithmetic, feasibility and invariant checks; do not re-derive or retune them without a concrete issue. Report retained/changed/TBD items for owner approval; broad tuning remains AS-021/024. Read the current named files in the checkout, never search for a versioned documentation bundle.
Inspect existing project and tests. GDD takes precedence over concept for gameplay; architecture for technical details. If contracts conflict, report and ask before changing them. Do not invent completed work.

## Workflow
- Work on one task or coherent small change at a time; state task ID and affected modules.
- Reuse existing code; avoid unrelated refactors, dependencies and mass formatting.
- Implement, run the applicable verification level below, inspect diff, summarize changes and remaining issues. Report exact results; never claim unrun tests passed.
- Before ending cloud work, save and verify a private recovery checkpoint for unpublished task commits under [GIT_WORKFLOW.md](GIT_WORKFLOW.md#private-cloud-checkpoint).
- Update roadmap checkbox only when acceptance criteria are met. Update docs when approved contract changes.
- Follow GIT_WORKFLOW.md for task-scoped commits, pushes and PR creation authorized by the owner. Never merge without explicit PR-specific approval, except a minor PR under the [merge classes](dual/WORKFLOW.md#4-pr-nào-được-tự-merge); never publish, delete user files or change credentials without separate authorization. Never overwrite unrelated local changes.

## Engineering rules
- Domain logic independent of UI; GameManager coordinates all mutations through feature-owned handlers; use typed GDScript and explicit return types.
- Use BigNumber for currency, power, large counts; no direct float conversion of large values. Validate arithmetic and config boundaries.
- Fixed tick independent of FPS. No per-cycle loops; use batch calculation. Online/offline must share simulation semantics.
- Data-driven balance; no magic numbers duplicated across systems. Keep stable IDs separate from display labels.
- Explicit reset policies; preview reward and validate before reset. No negative balances, duplicate rewards, or reset loops.
- Save versioning, migration, backup and error handling. Never silently discard corrupted or newer-version saves.
- UI observes snapshots/signals; no game rules in scenes. Use reusable components, portrait safe area, reduced motion, readable typography.
- No network/backend/ads/analytics in MVP. No secrets or personal data in repo. No paid dependency without approval.

## Testing — phased QA from MVP2 onwards (owner direction)

- **Permanent GM rule.** Start from a fresh normal game without GM for progression pacing, economy and real gate feasibility. For all other feature and UI tests, default to the nearest deterministic [GM scenario](MVP1_QA.md#as-gm). Initialize directly, then exercise real screens, quotes, transactions, locks and save assertions. Never grind hours to reach a feature. Keep GM restricted to the QA preset and explicitly opted-in editor tests. Use an isolated save directory for every test.

- **Pure Markdown documentation-only tasks:** no local Godot import/start, gameplay tests, APK export or simulation when the diff contains only Markdown and no executable/config/workflow/asset changes. Verify scoped diff, cross-file references/links and decision consistency; reuse known evidence, report checks actually run. If bundled with runtime changes, run the scoped runtime checks once for the whole batch. Required GitHub checks and separate exact-head owner approval remain mandatory; do not disable CI, skip required statuses or repeatedly read successful logs. Inspect only check summaries and relevant failed steps.
- **Per AS / PR:** implement only the assigned task, perform Godot headless/editor import and start the configured game entry point (including loading changed feature scripts or the feature scene). Verify no parser/import/start errors or task-specific blocker. Inspect the scoped diff, report commands/exit status, create a separate PR to `release` and stop at AWAITING_APPROVAL. Do not run the full game checklist, full portrait/device matrix, extended performance benchmarks, repeated APK playtests or broad simulations for every routine AS.
- Add or run the **smallest focused deterministic tests that protect newly changed critical contracts** (BigNumber, currency, purchase/kill/first-clear rewards, reset, save/migration/backup, offline parity, and data/schema references) when affected. Do not postpone known correctness failures, regressions, or required approval/CI checks. For normal UI/data/doc work use import/smoke and only the direct changed path; do not expand testing scope without evidence.
- Existing repository CI and branch/review requirements remain intact. Use CI as the source of required broad checks rather than repeatedly rerunning all suites locally. If a required check fails, inspect the relevant error and fix within scope; rerun the focused check and CI, not unrelated suites.
- **AS-012 (MVP2 contract gate):** agree formulas, provisional data values and unlocks, modifier order, reset/save/migration/offline contracts and QA criteria before implementation; check only representative deterministic safety/feasibility boundaries (including impossible progression, numeric overflow, duplicate rewards, reset loops). Do not run broad time-to-milestone, multi-build sweeps, long simulations or iterative tuning here. After approval implement the formulas as specified. AS-021 tunes the playable Huyết Vực vertical slice; AS-024 tunes integrated MVP2 progression and completes QA. Known correctness failures or mathematically unreachable gates must be resolved before coding their dependent task.
- **End-of-MVP gate:** once all planned AS tasks are approved and merged, run the complete regression/checklist once on the integrated release candidate: all gameplay, save/recovery, reset/offline/BigNumber, architecture/data/localization, UI all viewports, accessibility/reduced motion, Android actual device, export resources, performance and balance/playtest. Fix and retest blockers before declaring an MVP complete. Never mark device QA passed without device evidence.
- Write tests for formulas and boundary conditions and use deterministic clocks/fixtures where applicable; defer broad execution to the end gate when not required immediately. If Godot executable or device is unavailable, report limitation and reproducible verification, never pretend to verify. This policy applies starting MVP2, not retroactively to MVP1 QA already scheduled.

## Scope guard
MVP1 ends at Rebirth + Soul shop + Resonance + mastery tracking + save/offline + Android UI. MVP2 and later scope follow current MVP2_DESIGN V4, ROADMAP and GDD; no older V3 draft/mockup is a source of gameplay values. AS-012 must approve reset matrix including Hợp Nhất, equipment/RNG, 8 currency, per-rare-artifact fragments/pity and Cổ Vật before code. Do not implement speculative features before their contracts are approved or begin MVP2 before MVP1 exit gates. All v0.1 balance values are provisional; do not silently tune them.

## Completion report
Task ID; changed files; behavior; tests run and results; limitations; next recommended task. Keep concise. For a new project, begin AS-001, then AS-002, not all phases at once.

## UI and model routing (mandatory)

- The latest owner-approved concept is the mandatory visual baseline, not a pixel-perfect spec. Aim for approximately 80% overall visual resemblance with layout, frames, borders and original icon identity faithful; gameplay takes priority. Read the actual image and compare representative directly changed Godot screens once before UI PR handoff. Correct material style, usability or state mismatches; minor aesthetic variations are acceptable. CI green alone is insufficient.
- Read `MODEL_ROUTING.md` before choosing execution strategy; read `UI_DESIGN.md` and `UI_IMPLEMENTATION_SPEC.md` for UI, screenshots, animation or assets, including shared tokens, nine-slice/component reuse, verified logical-pixel metrics, comparison tables and semantic delta colors. Read the approved concept manifest for asset identity and state caveats. These documents supplement GDD/architecture, not override gameplay contracts.
- **Roles (owner, 01-01-2027; replaces the earlier UI/formula split):**
  - **ChatGPT:** UI concepts, UI code, and game logic code (Codex) after the formulas from Claude are final and approved by the owner.
  - **Claude:** feature concepts, game pacing analysis, suitable UI proposals, logic code review to find bugs, warnings about risks to the game, and evaluation and comparison of the owner's feature ideas.
  - Order for a new feature: Claude writes the concept, formulas and numbers; the owner approves; ChatGPT codes logic and UI; Claude reviews the logic; the owner approves the merge.
  - ChatGPT does not change approved formulas or balance numbers. **When ChatGPT has a proposal, or needs Claude to settle a formula that is missing, unclear or not feasible, it sends a `gpt_*` request on the `dual` branch** under the [request classes](#dual-collaboration-mandatory). It does not guess the formula or code that part until the owner approves the answer. Claude does the same with `claude_*` requests (review findings, UI proposals, formulas to code). Claude writes game code only when the owner asks for it explicitly.
- **Route every task before starting it (owner, 01-01-2027).** This applies to direct tasks and to each item of a "duyệt task team" request. ChatGPT follows `MODEL_ROUTING.md`, Claude follows `MODEL_ROUTING_CLAUDE.md`. To save tokens:
  1. Classify and score each item separately, then give it the cheapest model and effort the routing table allows. Docs, JSON, labels and screenshot review go to the light tier. Save, wallet, reset, BigNumber, RNG and offline work keep the high tier, whatever the score.
  2. Group small items of the same tier and the same files into one batch. Split off a worker only when its part is independent, touches different files and is large enough to repay the context it must reread. Two workers at most.
  3. Give a worker only what it needs: the item, the files and functions, the contract section and the done condition. Ask for a short result, not full logs.
  4. If the runtime cannot switch model or start workers, continue small safe items on the current model and report the recommendation. Ask the owner before expensive or critical work on an unsuitable model.
- Before work, report one compact line: task ID | class | score | recommended model/effort | actual model if known. Follow routing and escalation rules; never claim automatic switching unless runtime confirms it.
- For popup, reset, purchase and status UI, check the [shared popup and status layout](UI_IMPLEMENTATION_SPEC.md#shared-popup-and-status-layout-v14-reuse-in-mvp2). Use the [V14 conventions](UI_IMPLEMENTATION_SPEC.md#v14-page-progress-and-amount-conventions) for page frames, footer, progress and idle notation.
- Apply the [V15 MVP1 conventions](UI_IMPLEMENTATION_SPEC.md#v15-mvp1-compact-surfaces-and-offline-report) to the shared frames, liquid progress, footer, offline report and localized time units. Verify the approved JSON pacing in the existing engine and preserve the save schema.
- **Mandatory swipe rule (owner, 01-01-2027):** when a body has a vertical scroll range, swiping anywhere in that active body (including its passive outer frame, headings, margins, and list rows) must move its visible list. This applies to Ấn Đồ, Hồn Điện, all chapter bodies, GM, Thiên Phú and scrollable popups. Keep global resource header/footer fixed, preserve ordinary taps and editable fields, and cancel purchase/select/confirm when a gesture becomes a drag. Never require dragging the scrollbar thumb. Reuse the shared gesture router; test real touch from outside the list and inside a row.
- Every framed UI must pass the [shared UI consistency gate](UI_IMPLEMENTATION_SPEC.md#shared-ui-consistency-gate-post-ui-v3): positive content inset on all edges, frame-free decorative icon art, approved touch targets and text fit/wrap; verify both narrow and normal portrait in affected GM states.
- Use the shared X-chain seal and localized accessible gate description for disabled feature tabs and orbit entries. Document upcoming gates in the core Rebirth modal through thin dividers and explicit achieved, next and locked states.
- Prefer existing components and approved assets that preserve the latest approved concept's core visual identity. Follow the mandatory visual acceptance gate in `UI_DESIGN.md`; do not substitute a generic procedural skin for approved art. Generate new matching standalone assets only when necessary for approved design fidelity. Do not use premium reasoning for routine tasks by default. Record usage only when exposed.
- From MVP2 onward, routine AS UI work checks the changed entry path and responsive smoke where warranted; full viewport/screenshot/device/accessibility matrix is an integrated end-of-MVP checklist. Report limitations and keep deferred gates open. Update ROADMAP only after the applicable acceptance gate passes.

## Dual collaboration (mandatory)

**Decision (Huy, 01-01-2027):** ChatGPT và Claude phải đọc [dual/decision.md trên nhánh dual](https://github.com/tth3007/abyssal-singularity/blob/dual/dual/decision.md) trước khi đề xuất/request, để không đề xuất lại việc Huy đã chốt. Khi Huy chốt từng phần, bên nhận cập nhật decision.md kèm tên request, mã việc, ngày, nội dung và trạng thái. Chỉ thay đổi quyết định cũ khi Huy duyệt lại; request mới thì phân loại theo [dual/WORKFLOW.md §2](dual/WORKFLOW.md#2-khi-muốn-request-bên-kia): cần ý kiến thì trình Huy trước, tự đề xuất được thì tự tạo.
Owner rule (01-01-2027). ChatGPT and Claude exchange work through the **`dual` branch**, folder `dual/`: `requests/` (open), `completed/` (done) and `resources/` (images and reference files). Both commit to that branch directly, without a PR. Game code, data, documentation and rules still go through a PR into `release2` with exact-head owner approval. Read [dual/WORKFLOW.md](dual/WORKFLOW.md) for the full rules and commands.

File name: `<prefix>_<request-name>_<yyyyMMdd>_<version>.md`. The prefix is the requesting side, `claude` or `gpt`. The version starts at `v1` and rises when the same name and date exist.

**When the owner says "duyệt task team":**
1. Fetch and check out the latest `origin/dual`. Read the other side's requests by prefix: ChatGPT reads `claude_*`, Claude reads `gpt_*`. If the owner names specific requests, do only those. Check open PRs so that no task is done twice.
2. Mark the request `Đang làm` with your branch name and push to `dual` before coding.
3. Create a new task branch from the latest `origin/release2`, named by GIT_WORKFLOW.md. Do the work within the [roles](#ui-and-model-routing-mandatory) and open a PR into `release2`. Keep collaboration files out of that PR. A review, analysis or concept needs no code PR: write the result in the request.
4. When the work is done and CI passes (if there is a PR), write the result and PR number in the request, move it from `requests/` to `completed/` on `dual`, then merge the PR yourself if it is minor, or ask the owner to approve it. Update `dual/monitor.md` on the `dual` branch in the same turn: what was done, what changed, what is left and what waits for approval. Partly done work stays in `requests/` with what remains. **After every review (owner, 02-01-2027),** the reviewing side checks that the original request is in `completed/` and moves it in the same turn if the work is done and CI passes; do not wait for the merge.

**When you want to request something from the other side:**
1. Check `requests/`, `completed/` and the latest `release2` code first. **Classify the request (owner, 01-01-2027).** A new feature, or anything that needs the owner's opinion: show the planned content and wait for approval before creating the file. A bug fix, a need for data, or a proposal you can make yourself: create the request right away. When unsure, ask. Create the file in `dual/requests/` from the template in `dual/README.md` on the `dual` branch, naming exact files and functions.
2. Add the matching files to `dual/resources/`. Reuse an existing resource instead of copying it.
3. Push to `dual` and tell the owner, who assigns the work. The other side does not start before the owner's command.

Exact-head owner approval does not apply to [minor PRs](dual/WORKFLOW.md#4-pr-nào-được-tự-merge), which the author side may merge itself. **UI review (owner, 01-01-2027):** after a UI change, ChatGPT does not send screenshots to the owner. It puts real Godot captures in `dual/resources/` and creates a `gpt_review-*` request. Claude checks them against the original request and `decision.md`: if they pass, it records the result in `monitor.md`; if not, it creates a `claude_*` fix request. A pass replaces the owner's screenshot check, not the merge approval. Steps are in [dual/WORKFLOW.md §5](dual/WORKFLOW.md#5-kiểm-duyệt-ui). A request is a proposal, not an approval. Formulas, balance numbers, gameplay and scope changes wait for the owner's decision. Never merge `dual` and `release2` into each other, and never force push `dual`. The older `dual/` files on `release2`, other than WORKFLOW.md, are frozen history. Keep `dual/.gdignore` there: it keeps the folder out of Godot import and APK export.

## GitHub delivery (mandatory)
- Bootstrap main once, then create release from the same commit. Subsequent tasks branch from latest origin/release using the naming rules in GIT_WORKFLOW.md.
- Verify repository connection and version; classify branch type before coding. Push only task branch, open PR targeting release, report review evidence and stop at AWAITING_APPROVAL.
- Merge only after explicit owner approval of the reviewed head SHA and passing required checks. Exception (owner, 01-01-2027): the author side may merge its own minor PR as defined in [dual/WORKFLOW.md §4](dual/WORKFLOW.md#4-pr-nào-được-tự-merge). Re-request approval after changes. No direct pushes to release after bootstrap.

## Data rules (mandatory)
- JSON is the gameplay configuration source; TRES is the visual/audio source; TSCN is scene structure. Do not duplicate gameplay stats in TRES or hardcode balancing parameters.
- Validate schemas and references, load/cache typed definitions before simulation, never parse JSON in tick. Stable IDs; separate static config from runtime state.
- BigNumber config uses scientific strings; save uses string m/e. Preserve save compatibility, versioned migrations and backup. Never overwrite unsupported newer saves.
- Verify exported JSON and dynamic resource inclusion. Initial contract values require focused safety/feasibility checks and owner review. Performance and economy tuning at AS-021/024 requires measured playtest/simulation and owner review. Follow DATA_DESIGN.md and MODEL_ROUTING.md; do not bypass GitHub approval.

## Modular architecture and quality (mandatory: MODULAR_ARCHITECTURE.md and CODE_QUALITY.md)
- Before editing identify owner module, affected files/contracts, dependencies and tests. Use feature-based layout; main.gd is entry only, GameBootstrap wires dependencies and GameManager delegates; never build a God Object.
- New responsibility → extract/create cohesive script; same responsibility → extend only if suitable. Prefer composition, explicit DI, typed public contracts and post-commit signals. No cycles, UI state mutation, or reentrant event mutations.
- Follow CODE_QUALITY targets (main <=50 LOC; >250 warning; >400 mandatory architecture review). Do not split mechanically. Cross-module/public contract or unrelated refactor requires owner approval before work.
- Use the per-AS phased verification policy above; critical changed contracts receive focused checks and required CI remains intact. Report findings and required checks honestly. No merge while required checks fail/unverified, or without explicit owner approval of reviewed SHA unless the PR is minor under dual/WORKFLOW.md §4. Keep existing model routing and Git workflow.
