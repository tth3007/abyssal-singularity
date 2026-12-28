# AGENTS.md — Abyssal Singularity

## Mission
Build an original offline idle incremental game in Godot 4.x, typed GDScript, Android portrait first. Communicate in Vietnamese unless asked otherwise; code identifiers and comments in English. Do not clone Revolution Idle assets or UI.

## Read before coding
1. `ideal.md` — vision and scope.
2. `GDD.md` — gameplay rules, formulas, reset matrix.
3. `ARCHITECTURE.md` — technical contracts.
4. `ROADMAP.md` — current task and acceptance gates.
5. `GIT_WORKFLOW.md` — mandatory GitHub connection, branch, PR and approval policy.
6. `DATA_DESIGN.md` — mandatory for config, resources, balancing and persistence.
7. `MODULAR_ARCHITECTURE.md` and `CODE_QUALITY.md` — mandatory architecture, extraction and CI rules.
Inspect existing project and tests. GDD takes precedence over concept for gameplay; architecture for technical details. If contracts conflict, report and ask before changing them. Do not invent completed work.

## Workflow
- Work on one task or coherent small change at a time; state task ID and affected modules.
- Reuse existing code; avoid unrelated refactors, dependencies and mass formatting.
- Implement, test, inspect diff, summarize changes and remaining issues. Run relevant tests and report exact results; never claim unrun tests passed.
- Update roadmap checkbox only when acceptance criteria are met. Update docs when approved contract changes.
- Follow GIT_WORKFLOW.md for task-scoped commits, pushes and PR creation authorized by the owner. Never merge without explicit PR-specific approval, publish, delete user files or change credentials without separate authorization. Never overwrite unrelated local changes.

## Engineering rules
- Domain logic independent of UI; GameManager coordinates all mutations through feature-owned handlers; use typed GDScript and explicit return types.
- Use BigNumber for currency, power, large counts; no direct float conversion of large values. Validate arithmetic and config boundaries.
- Fixed tick independent of FPS. No per-cycle loops; use batch calculation. Online/offline must share simulation semantics.
- Data-driven balance; no magic numbers duplicated across systems. Keep stable IDs separate from display labels.
- Explicit reset policies; preview reward and validate before reset. No negative balances, duplicate rewards, or reset loops.
- Save versioning, migration, backup and error handling. Never silently discard corrupted or newer-version saves.
- UI observes snapshots/signals; no game rules in scenes. Use reusable components, portrait safe area, reduced motion, readable typography.
- No network/backend/ads/analytics in MVP. No secrets or personal data in repo. No paid dependency without approval.

## Testing
Add unit tests for formulas and boundary conditions; integration tests for state transitions, reset matrix, persistence, offline parity. Prefer deterministic fake clock and fixtures. If Godot executable or Android device unavailable, report limitation and provide reproducible commands/checklist rather than pretending to verify.

## Scope guard
MVP ends at Rebirth + Soul shop + Resonance + mastery tracking + save/offline + Android UI. Talent, generators, automation, boss, relic, challenges, Genesis are later phases. Do not implement speculative features before their GDD contracts are approved. All v0.1 balance values are provisional; do not silently tune them.

## Completion report
Task ID; changed files; behavior; tests run and results; limitations; next recommended task. Keep concise. For a new project, begin AS-001, then AS-002, not all phases at once.

## UI and model routing (mandatory)
- Read `MODEL_ROUTING.md` before choosing execution strategy; read `UI_DESIGN.md` for UI, screenshots, animation or assets. These documents supplement GDD/architecture, not override gameplay contracts.
- Before work, report one compact line: task ID | class | score | recommended model/effort | actual model if known. Follow routing and escalation rules; never claim automatic switching unless runtime confirms it.
- Prefer existing components and procedural assets; do not generate images for routine UI changes. Do not use premium reasoning for routine tasks by default. Record usage only when exposed.
- UI acceptance requires relevant viewport checks and screenshot review when available; report limitations. Update ROADMAP only after actual acceptance gates pass.

## GitHub delivery (mandatory)
- Bootstrap main once, then create release from the same commit. Subsequent tasks branch from latest origin/release using the naming rules in GIT_WORKFLOW.md.
- Verify repository connection and version; classify branch type before coding. Push only task branch, open PR targeting release, report review evidence and stop at AWAITING_APPROVAL.
- Merge only after explicit owner approval of the reviewed head SHA and passing required checks. Re-request approval after changes. No direct pushes to release after bootstrap.

## Data rules (mandatory)
- JSON is the gameplay configuration source; TRES is the visual/audio source; TSCN is scene structure. Do not duplicate gameplay stats in TRES or hardcode balancing parameters.
- Validate schemas and references, load/cache typed definitions before simulation, never parse JSON in tick. Stable IDs; separate static config from runtime state.
- BigNumber config uses scientific strings; save uses string m/e. Preserve save compatibility, versioned migrations and backup. Never overwrite unsupported newer saves.
- Verify exported JSON and dynamic resource inclusion. Balance changes require focused tests/simulation and owner review. Follow DATA_DESIGN.md and MODEL_ROUTING.md; do not bypass GitHub approval.

## Modular architecture and quality (mandatory V5)
- Before editing identify owner module, affected files/contracts, dependencies and tests. Use feature-based layout; main.gd is entry only, GameBootstrap wires dependencies and GameManager delegates; never build a God Object.
- New responsibility → extract/create cohesive script; same responsibility → extend only if suitable. Prefer composition, explicit DI, typed public contracts and post-commit signals. No cycles, UI state mutation, or reentrant event mutations.
- Follow CODE_QUALITY targets (main <=50 LOC; >250 warning; >400 mandatory architecture review). Do not split mechanically. Cross-module/public contract or unrelated refactor requires owner approval before work.
- Run architecture checks, data validation and focused tests before PR; report findings and required checks honestly. No merge while required checks fail/unverified or without explicit owner approval of reviewed SHA. Keep existing model routing and Git workflow.
