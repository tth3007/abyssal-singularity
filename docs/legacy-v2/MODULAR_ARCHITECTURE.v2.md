> **LEGACY V2 — PENDING FOR V3.** Historical V2 reference only; not an active V3 requirement. V2 completion statuses below are historical and unchanged. No gameplay, UI scene or workflow is carried into V3 unless separately approved.

# Abyssal Singularity — Modular Architecture

## 1. Mục tiêu và phạm vi
Hybrid Feature-based Architecture: code thuộc một tính năng đặt cùng nhau, chỉ dùng layer chung cho runtime, toán học và hạ tầng thực sự dùng chung. Giữ nguyên công thức GDD, JSON/TRES, fixed tick, reset matrix, save schema, MVP và approval gate. MODULAR_ARCHITECTURE.md là quy chuẩn thiết kế cùng ARCHITECTURE.md và CODE_QUALITY.md, không phải bằng chứng code đã triển khai.

## 2. Cây thư mục canonical
```text
project.godot
scenes/
  main/{main.tscn,main.gd}
  shared/                        # shared UI scenes + scripts
scripts/
  core/
    game_bootstrap.gd
    game_manager.gd              # facade + mutation coordinator
    game_runtime.gd              # lifecycle + fixed-step coordinator
    game_clock.gd
    game_state.gd               # aggregate, not business logic
    event_bus.gd
    system_registry.gd          # only if multiple tick systems need it
  shared/
    math/big_number.gd
    contracts/
    utils/
  infrastructure/
    config/                     # ConfigService, JSON reader/schema validation
    persistence/                # SaveService, codec, migrations, backup
    resources/                  # visual resource repository
    logging/
  features/
    rune/                       # rune config/state/production, rune UI
    economy/                    # income aggregation, currency operation
    upgrade/
    ascension/
    rebirth/                    # soul shop and reset policy
    resonance/
    mastery/
    offline/
    settings/
    # later: talent, singularity, generator, automation,
    # challenge, relic, achievement, boss, dimension, genesis
data/                           # JSON gameplay, layout in DATA_DESIGN.md
resources/                      # TRES visuals, theme, audio, layout in DATA_DESIGN.md
assets/
tools/{balancing,simulation,validation,quality}/
tests/{unit,integration,fixtures}/
.github/workflows/              # CI; settings activation needs owner approval
```
Feature UI lives with feature (both .tscn and .gd); shared shell and generic controls under scenes/. No duplicate old scripts/models, scripts/systems, scripts/services root layers. Keep existing paths only if migration approved; do not create empty folders or scaffolding for future features.

## 3. Responsibility map
| Part | Owns | Must not own |
|---|---|---|
| main.gd | Entry point, bootstrap call, shell/router handoff | formulas, save I/O, frame simulation, feature actions |
| GameBootstrap | construction, explicit dependency wiring, composition root | production, reset, UI behavior |
| GameManager | stable command/query API, serializes mutations, validates transaction boundary, delegates to handlers | per-feature formulas, file I/O, screen rendering |
| GameRuntime / GameClock | lifecycle, accumulator, fixed-step order, pause/resume | formula implementation, separate offline economy |
| GameState | composed state fragments, snapshots | god-object with feature algorithms |
| Feature module | bounded use cases, state/config types, calculators, events and UI adapter | access arbitrary global state or other module internals |
| Infrastructure | config I/O and validation, persistence codec/migration, asset lookup | game business rules |
| Shared | BigNumber, stable contracts, genuinely reused pure helpers | miscellaneous feature logic |

One GameManager Autoload is sufficient for MVP (unless existing project requires another approved choice). Bootstrap called once, idempotence/lifecycle explicit; main scene may be recreated without resetting game. Inject constructor/method parameters or explicit init wiring for Nodes; avoid hidden global lookups and service locator. Runtime uses owned module instances; registry is lifecycle-only, not arbitrary access to all modules. Prefer composition over inheritance; use small typed contracts only when needed, RefCounted for pure logic, Node for lifecycle or UI.

## 4. Feature layout (example, grow only when justified)
```text
features/rune/
  rune_module.gd                # optional local factory/wiring
  models/{rune_config,rune_state}.gd
  systems/rune_production_system.gd
  calculators/{rune_power_calculator,rune_speed_calculator}.gd
  repositories/rune_repository.gd  # typed lookup via injected config
  events/                       # optional typed feature event payloads
  ui/{rune_screen,rune_card,rune_ring}.{gd,tscn}
```
For small feature start with its state/config and one handler/system. Split calculator if reusable, complex or independently testable; split controller if view interaction warrants it. No mandatory interface/service/repository for every feature. Domain Rune has no knowledge of RuneCard. Upgrade module owns purchase validation/debit and level changes via coordinator, not duplicated in Rune UI. Economy owns spend/add invariant and Income aggregation; Rune owns speed/gain/cycles/power formulas. Rebirth coordinates explicit reset policy over fragments, not duplicated reset logic per UI.

## 5. Dependency direction and ownership
- UI → GameManager commands + snapshots/query contracts; no direct mutable state access.
- Bootstrap → concrete dependencies; feature handlers → injected typed contracts, own models and shared math. Feature domain must not import other features' internal UI, infrastructure, main or concrete GameManager.
- Infrastructure implements access contracts and codecs; app layer injects dependencies. Feature-owned typed models/serialization mapping may be used via explicit public contract, not arbitrary mutations.
- Shared must not import core, infrastructure or features. Domain cross-feature dependencies use narrow public contracts, e.g. Economy reads Rune production view, never changes Rune state directly. Dependency graph acyclic; no reciprocal imports. Orchestrator assembles cross-feature calls.
- GameManager remains sole mutation coordinator; handlers may mutate owned aggregates only during a coordinator-authorized synchronous command/tick. One operation validates all costs/reward eligibility and applies changes once, without await. Stage changes or ensure no fallible step after debit; on failure no partial mutation, no success signal. UI snapshots do not expose mutable nested references.
- State fragments own schema fields; aggregate and SaveService compose the existing save envelope in ARCHITECTURE.md and DATA_DESIGN.md, no new schema/version solely due to directory changes.

## 6. Deterministic runtime and Event Bus
Tick order is a contract, not registration order:
1. GameClock consumes fixed step from config (0.25s default).
2. Runtime captures start-of-tick inputs and bonuses, calculates Essence income from initial Power and Speed; credits Essence exactly once.
3. Rune production advances phases and cycles in batches, updates Power and Mastery.
4. Update derived stats and evaluate milestones in fixed order; publish coalesced snapshot/events after successful commit. Bonus changes apply next tick per GDD.
Offline uses same step function/order, same remainder and validated config; no automation or auto reset offline in MVP; chunk catch-up and lock commands per ARCHITECTURE.md and GDD.md. Only tick-driven systems register; upgrade/rebirth/save are commands or lifecycle-triggered. Future systems require explicit ordering and online/offline parity review before implementation.

Signals/typed domain events are notifications after successful state transition (e.g. rune_upgraded, rune_ascended, rebirth_completed, milestone_reached, state_changed). Rebirth/reset orchestration and currency changes use explicit synchronous commands, not chained events. Subscribers may refresh UI/record stats or schedule a future command; no reentrant mutation, no reliance on listener order, no per-cycle signal storm. Disconnect subscribers on teardown and avoid duplicate connections. Save from a consistent committed snapshot; failure is reported, not hidden.

## 7. Automatic script extraction workflow
Before editing, agent reports task ID, owner module, expected changed files, dependencies and tests. Check actual class responsibility and existing contracts:
1. Same responsibility and low complexity → extend existing script.
2. New responsibility → extract/create feature-owned script or module; use dependency injection and testable interface only if valuable.
3. Mixed logic (UI, I/O, formulas, coordination) → separate before adding further code within task scope.
4. Size/complexity exceeds CODE_QUALITY thresholds → review and explain extraction plan or justified exception. Preserve behavior and public API; add characterization tests first for existing code.
5. Cross-module/public contract changes, save schema changes, or unrelated large refactor require owner approval before implementation. Do not opportunistically reorganize whole repository.
6. Run dependency, architecture and regression checks, include evidence in PR. If runtime cannot check something, report limitation and block merge for required checks.

Example: new Resonance feature adds features/resonance state, config, handler, UI; bootstrap wires it; GameManager delegates set_resonance; Economy reads bonus via narrow contract. main.gd should not grow for this feature. No direct push to release; follow GIT_WORKFLOW.

## 8. Acceptance
AS-001 establishes directory contract/shell and quality checker skeleton. AS-004 proves thin facade, tick ordering and snapshot isolation. Each later feature tests its own handlers and cross-feature invariants. Tests mirror ownership (tests/unit/features/rune, tests/integration for command/tick/save). MODULE design verified by review plus automated checks; LOC alone is not proof of SOLID.
