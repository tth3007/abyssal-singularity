> **LEGACY V2 — PENDING FOR V3.** Historical V2 reference only; not an active V3 requirement. V2 completion statuses below are historical and unchanged. No gameplay, UI scene or workflow is carried into V3 unless separately approved.

# Abyssal Singularity — Code Quality & CI

## 1. Policy
Typed GDScript, explicit responsibilities, small cohesive scripts, SOLID/Composition, no circular dependencies. Follow MODULAR_ARCHITECTURE.md, DATA_DESIGN.md and GDD.md. Quality gates do not replace owner approval. No arbitrary refactor, generated code inflation or moving the God Object to a different file.

## 2. Size and complexity thresholds
| Script type | Target physical LOC (including comments/blanks) |
|---|---:|
| main.gd | <=50 |
| bootstrap/module registration | <=100 |
| model/DTO | <=150 |
| UI component/controller | <=200 |
| service/system/handler | <=250 |
| specialized engine (e.g. BigNumber) | <=400 |

For handwritten .gd files: above type target → review; >250 LOC → warning; >400 LOC → architecture review mandatory and recorded in PR. Function target <=30 LOC; parameters <=5; public methods/class <=10; nesting <=3; cyclomatic complexity <=10 (estimate with documented method if automated parser not available). These are review triggers, not hard language limits. Justified cohesive engine may exceed target; >400 LOC needs owner-approved exception or extraction before merge. Existing oversize scripts: baseline/report on touch, do not block unrelated changes solely because pre-existing debt exists unless it introduces critical violation. Never mechanically split classes into forwarding wrappers or remove comments to satisfy metric.

## 3. Naming and maintainability
- File names, functions, variables, signals: snake_case; class_name PascalCase; constants UPPER_SNAKE_CASE. Stable data IDs snake_case; branch slugs kebab-case per Git workflow.
- Name script by responsibility (`rune_speed_calculator.gd`, not `helper2.gd`); no giant Utils, Manager or catch-all event bus with hidden orchestration.
- Prefer typed inputs/outputs, explicit dependency initialization, no direct singleton lookup from domain. Keep error handling explicit (Result codes and messages).
- No gameplay formula in main, UI or TRES; no balancing values duplicated/hardcoded; no file parsing in tick. Small pure calculators for complicated math; tests for numerical boundaries.
- Avoid per-frame expensive label updates, per-cycle loops, unbounded event storms. Avoid speculative layers; shared helpers need actual common purpose.

## 4. Quality tools planned (not implemented by this document)
```text
tools/quality/
  check_architecture.py
  check_script_size.py
  check_dependencies.py
  check_naming.py
.github/workflows/
  architecture-check.yml
  unit-tests.yml
  data-validation.yml
```
AS-001 establishes dependency-free checker or small approved tools and fixture tests (pass/fail cases); progressively add rules as modules exist. Pin supported Godot 4.x version and runner/tool versions in setup/CI once decided. From MVP2 onwards follow AGENTS.md phased QA: local per-AS Godot import/start and changed-path smoke; add focused checks for changed critical contracts. Use existing CI for required broad checks, rather than duplicating the full local checklist. Run integrated full regression and device QA at the MVP gate. AS-012 uses only minimal focused contract/safety/feasibility checks, not broad balance simulation; AS-021 balances the Huyết Ngục vertical slice, AS-024 handles integrated tuning and QA per ROADMAP.md. Scripts accept repo root and explicit changed paths/base as appropriate, produce file/line/rule/severity, deterministic nonzero exit for blocking violations. Exclude generated/import cache, third-party vendor and build output; test scripts checked for appropriate naming/syntax, size reported separately. Do not treat regex-only guesses as definitive semantic violations.

## 5. Validation matrix
| Gate | Enforcement |
|---|---|
| Godot project parse/import and GDScript syntax | Block confirmed failure; headless import/start plus load scripts/test scenes, not only main scene |
| Unit/integration tests | Block failed or missing required checks; deterministic clock/fixtures |
| JSON schema, IDs, refs, save migration fixtures | Block invalid data/regression |
| Dependency direction and cycles | Block confirmed forbidden dependency or cycle; static preload/load/inheritance graph + review of dynamic/DI references |
| Naming convention | Block verified violations on new/changed code; avoid false positives in external code |
| Main/UI gameplay logic or hidden state mutation | Block confirmed review violation; heuristic scans produce findings for review |
| LOC, function sizes, nesting, complexity | Warning/review; >400 LOC requires documented owner-approved exception or extraction |
| Hardcoded balancing and feature isolation | Review flagged code; block confirmed contract violation |
| Online/offline parity, reset currency invariants | Required when touched; block mismatch |
| Exported JSON/TRES and Android smoke | Required for release/MVP gate or changes affecting packaging; report device availability |

Static dependency analysis must cover detectable script paths, class references and scene script/resource references; dynamic resolution cannot be proven by static checker. Use manual review for uncovered edges. Syntax/test result claims require actual command/exit status; no fake pass. CI config and scripts are themselves reviewed/tested. Security: minimal CI permissions, no secrets on untrusted PRs, no auto-approval/auto-merge or branch protection bypass.

## 6. Before PR / before merge
- Inspect changed modules and dependency graph; check size report and responsibility, tests and diff; report actual commands, result counts, warnings and exceptions. From MVP2 use the AGENTS.md staged QA scope; required CI is unchanged and full integrated checklist is deferred until the MVP gate.
- PR to release may be draft if required checks pending/failed. Owner receives task summary, architecture changes, public contracts, compatibility risks, tests, check status, and exact head SHA.
- Wait for explicit approval of that SHA. Merge only when applicable required gates pass, architecture exceptions approved and GitHub review requirements satisfied; revalidate on changed head or relevant base integration. Never change branch protection or install paid tooling without owner authorization. CI unavailable is not a pass; stop before merge.
- Refactoring only within requested scope; use update branch naming for standalone refactor, fix branch if primary objective is bug fix. Preserve public API, scene references and save schema; compare golden state before/after. Do not reset save or add gameplay to make test pass.

## Mandatory visual quality gate (UI changes)

Apply `UI_DESIGN.md`: gameplay correctness is first; use the latest owner-approved concept as the visual baseline. Target approximately 80% qualitative resemblance, not pixel matching. Layout, frame/border, original icon identity, overall palette and meaningful states must remain faithful. Attach representative directly affected Godot screenshots in one scoped comparison pass. Correct material style or usability mismatches; minor spacing/ornament/glow differences need no additional iteration. The full device/viewport matrix remains the integrated end-of-MVP gate; CI and explicit approval remain mandatory.

V10 checks run in one local batch after functional fixes and UI work. Include the real entry point, split touch-down and release across a production tick on both reset dialogs, focused checks for changed progression paths, and one representative capture comparison. Prioritize layout, original icons and frames. Minor background differences are acceptable.
