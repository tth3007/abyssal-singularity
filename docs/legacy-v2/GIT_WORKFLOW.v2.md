> **LEGACY V2 — PENDING FOR V3.** Historical V2 reference only; not an active V3 requirement. V2 completion statuses below are historical and unchanged. No gameplay, UI scene or workflow is carried into V3 unless separately approved.

# GitHub Workflow — Abyssal Singularity

> **Owner rule (31-12-2026): branch separation.** `release` is the frozen Core V1 baseline (vc13). All Core V2 and later work, including feature/fix/test branches, Codex tasks, CI, APK exports and versionCode changes, uses the latest `origin/release2` as its base and PR destination. Do not merge or push V2 work into `release`. Existing examples below that say `release` describe V1; for Core V2 substitute `release2`. Exact-head CI and separate owner merge approval still apply. Do not alter repository/default-branch settings or signing environment rules without owner approval.


**Core V2 APK version policy (Huy approved).** The first delivered V2 QA APK uses `versionName = 1.2.0`. Each subsequent newly exported APK increments the patch by exactly one (`1.2.1`, `1.2.2`, …) and uses a strictly increasing Android `versionCode`. Only Huy may choose a different minor or major version. Do not bump either field for ordinary PRs, CI checks or a re-download of the same APK. Apply version changes only on the `release2` line under the existing exact-head approval gates for version, merge and export.

## 1. Connection and authorization
- Use the GitHub connector or authenticated Git/Codex workspace. Verify owner/repository, remote `origin`, write access and current branch before modifying anything. If missing, ask the owner for the repository URL and connection; never request tokens in chat or store secrets in source.
- The owner's request to implement a task under this workflow authorizes task-scoped branch creation, commits, pushes and PR creation only. Merge requires separate explicit approval for that PR and its reviewed head commit. Exception: minor PRs under [dual/WORKFLOW.md §4](dual/WORKFLOW.md#4-pr-nào-được-tự-merge). Do not change repository settings, delete branches, force push or publish releases without separate permission.
- If Git, connector, tests or permissions are unavailable, report the blocker and stop at the last safe step. Never claim a remote action succeeded without verification.


## 1A. Publication preflight and rejection handling (token-efficient)
- Before editing, verify the connected account, exact repository owner/name, visibility, origin, branch/base and current head. List the expected code/docs and asset paths. Distinguish existing public repository artwork and owner-approved generated assets from private device screenshots, QA captures, account data, logs and secrets. Keep private evidence in Library; do not commit it to the public repository. Godot captures made with test data for a UI review may go to `dual/resources/` on the `dual` branch.
- When public publication or a binary payload requires additional authorization, prepare one concise request for the exact repository, branch/base, asset names/provenance and PR title/body scope before sending the payload. The owner can approve preparing/publishing that scoped PR separately from merge; approval of one asset or destination does not authorize another. Repository workflow is not an override of platform authorization or safety checks.
- Finish a coherent local implementation and focused verification first; publish the smallest scoped batch once through supported Git/connector operations. Keep a compact manifest of changed paths, hashes and provenance where useful. Avoid dumping large base64 payloads or full successful logs into chat/context. Check the exact head and CI summary, not repeated green logs.
- If a Git/API request fails, preserve local work. A missing blob (404) can mean an object is not present; check the expected object/branch and scope once rather than repeatedly calling it. If an automated review denies an action, stop that action. Read the reason, verify authorization or low risk (e.g. the same already-public asset with only transparent outer-edge alpha changes), obtain specific owner confirmation if required, and retry only when the new evidence addresses the denial. Never evade an automated rejection through another tool, workaround, indirect execution, or repeated identical payloads.
- Report the concrete blocker and last verified local/remote state if still blocked; continue independent authorized work without rerunning successful tests. Keep the exact-head CI and separate explicit merge approval gate intact.

## 2. Initial bootstrap (one time)
1. Inspect repository and existing history; do not overwrite existing main or release.
2. Complete and test the initial agreed baseline of the game (scope confirmed by owner).
3. Commit and push baseline to `main` once; create `release` from that exact main commit and push it.
4. Verify both remote refs point to the baseline commit. If release already exists, skip bootstrap and use normal workflow. Never recreate/reset release.
5. Recommend protecting main and release, requiring PR review and passing CI for release; owner must enable/approve settings. Main remains the initial baseline unless owner requests a separate synchronization policy.

## 3. Branch naming
| Task | Branch | Example |
|---|---|---|
| New feature | `features/new-<english-slug>` | `features/new-rune-system` |
| Update | `features/update-<english-slug>` | `features/update-rune-ui` |
| Bug fix | `fixbugs/<game-version>-<english-slug>` | `fixbugs/0.1.0-offline-reward` |
| Test | `test/<game-version>-<english-slug>` | `test/0.1.0-bignumber` |

No leading slash (invalid Git ref). Use lowercase English kebab-case. Read current game version from latest release's project configuration or agreed canonical version file, not the roadmap document version. If missing/conflicting, ask; never guess or bump automatically. Classify by primary intent; tests accompanying a feature stay on its feature branch. Independent test-only tasks use test branches. If a branch exists, verify ownership and task identity before reusing; otherwise ask rather than overwrite.

**Exception: `dual` branch (owner, 01-01-2027).** Collaboration requests (`dual/requests/`, `dual/completed/`, `dual/resources/`) live on the `dual` branch and are committed directly, without a PR. That branch holds no game code and is never merged with `release2`. See [dual/WORKFLOW.md](dual/WORKFLOW.md).

## 4. Standard task workflow
1. Read AGENTS.md, MODEL_ROUTING.md and relevant docs; identify task ID, type, model and branch name.
2. Verify working tree is clean; preserve unrelated changes. Use isolated worktree if supported, otherwise stop and ask when changes conflict.
3. Fetch latest release and create the task branch directly from `origin/release` (not main, another feature, or stale local release).

```bash
git fetch origin --prune
git switch -c features/new-rune-system origin/release
```

4. Implement only task scope; from MVP2 follow AGENTS.md phased QA, Godot import/start and scoped changed-path verification, focused tests for critical changed contracts. Do not rerun the full local MVP checklist for routine AS. Inspect diff, update roadmap status only when applicable acceptance gates pass; distinguish implemented from merged. Existing required CI still applies.
5. Commit scoped changes, e.g. `feat(runes): implement rune production (AS-005)`. Prefixes: feat, fix, test, refactor, docs, chore. Do not commit secrets, generated caches or unrelated changes.
6. Push task branch and create PR with base `release`, never main. Example:

```bash
git push -u origin features/new-rune-system
gh pr create --base release --head features/new-rune-system --title "feat(runes): implement rune production (AS-005)" --body-file pr-body.md
```

Use connector equivalents when available; commands are examples, not a requirement to install gh. PR body may be supplied inline; do not commit temporary PR files.
7. Send owner PR URL, branch/base, commit SHA, task summary, changed modules, tests/results, mandatory scoped comparison of approved concept vs representative actual Godot screenshots for directly changed UI screens/states, known limitations, model used if known, and explicit request for approval. Stop and wait. Failed/unrun required checks block merge; draft PR may be used for review.

### Pure documentation changes (owner direction)
For Markdown-only changes verify diff, links/references, terminology and agreement with the approved contract. Do not run Godot or broad tests locally without a runtime/config/asset/workflow change. Bundle coherent changes before a single validation push; mixed tasks still run relevant runtime checks. Keep GitHub Actions enabled, required checks green and exact-head owner approval. Review only CI summaries and relevant failed steps; no repeated green logs, unnecessary reruns or bypassing required checks.

### Private cloud checkpoint

Before ending a cloud session with unpublished task commits, verify a clean scoped worktree and save three private Library files: the complete patch from the exact base to local HEAD (`git diff --binary --full-index <base> <head>`), the proposed PR title and body, and a manifest. Record the branch, exact base, local HEAD and tree object IDs, changed paths, commit subject, check results and SHA-256 digests of the patch and draft in the manifest; report the three Library IDs after saving. Keep private evidence and identifiers outside the repository.

Verify recovery with a fresh temporary index in the same repository. Set `GIT_INDEX_FILE` to a nonexistent path in a temporary directory, then run `git read-tree <base>`, `git apply --cached --check --binary <patch>`, `git apply --cached --binary <patch>` and `git write-tree` under that index. Compare the result to `git rev-parse <head>^{tree}`; verify artifact digests and record the result before ending. A recovered commit may have a different commit ID; compare its tree. Checkpointing is private preparation. Publication and merge follow their separate authorization gates.

## 5. Approval and merge gate
- Status: IMPLEMENTING → TESTING → PR_OPEN → AWAITING_APPROVAL → APPROVED → MERGED.
- **Exception (owner, 01-01-2027):** the author side may merge its own minor PR when it meets every condition in [dual/WORKFLOW.md §4](dual/WORKFLOW.md#4-pr-nào-được-tự-merge). All other PRs follow the rules below.
- Only explicit owner approval of the specific PR and reviewed head SHA permits merge. A request to implement, push, review, or a passing CI check is not merge approval. Never enable auto-merge or bypass branch protection.
- Before merging, re-fetch and verify PR base is release, head matches approved SHA, required checks pass, review requirements are satisfied and no conflicts exist. If head changes, approval expires. If base advances and integration changes are needed, update task branch safely, retest and request renewed approval. Do not force push.
- If owner rejects or requests changes, fix on the same branch, push and request review again. If conflicts cannot be resolved within task scope, ask owner.
- After authorized merge, verify remote release contains the approved changes and report PR URL, merge commit and status. Do not automatically merge release back to main, delete branches, tag or publish builds.
- Suggested merge strategy: squash merge for one logical task, subject to repository settings and owner preference.

## 6. Review report template
```text
Task ID / type:
Game version:
Branch / base: ... -> release
PR URL:
Head SHA:
Summary / changed modules:
Tests and actual results:
UI screenshots (if applicable):
Known limitations / risks:
Model / effort (if known):
Status: AWAITING_APPROVAL
Please approve this PR before merge.
```

## 7. Parallel work
Each task starts from latest remote release at creation time. Do not stack task branches. If a task depends on another unmerged PR, wait for that PR to be approved and merged before branching. Never modify other agents' branches without authorization.

## 8. Architecture quality gate (MODULAR_ARCHITECTURE.md, CODE_QUALITY.md)
Follow CODE_QUALITY.md and MODULAR_ARCHITECTURE.md. Before PR attach changed modules/dependency summary, size/complexity findings, validation and actual test status. Required failures or unavailable checks block merge; draft PR allowed. Owner-approved exceptions for >400 LOC or cross-module refactor must be documented (not a bypass of required tests). CI checks do not constitute approval. No auto-merge; all original branch naming, base, SHA-specific approval and verification rules remain unchanged. Standalone refactor uses features/update-<english-slug> unless primary task is bug/test.

## UI PR visual approval gate

**Owner rule (01-01-2027):** Claude reviews the actual Godot captures through a `gpt_review-*` request, see [dual/WORKFLOW.md §5](dual/WORKFLOW.md#5-kiểm-duyệt-ui). Do not send captures to the owner for approval. Merge approval is unchanged. This overrides any sentence here or in `UI_DESIGN.md` that asks the owner to review captures.

Apply the approved-concept baseline in `UI_DESIGN.md` and `CODE_QUALITY.md`. Gameplay first; ~80% overall qualitative visual resemblance is sufficient, with faithful layout, frame/border, original icon identity and functional hierarchy. Supply representative actual Godot captures and the concept reference in one scoped comparison pass; fix material deviations, not minor cosmetic differences. Ask the owner to approve the exact head. No CI-only approval or merge of rejected visuals. If the approved reference is unavailable or a core deviation cannot be resolved, keep the PR under review.

For MVP1 V10, fix gameplay and interaction blockers first and complete the coherent UI batch locally before one scoped verification and visual review. Use one push for the validated batch. Inspect the required CI summary and exact head; open only the relevant job step or warning when investigation is needed.
