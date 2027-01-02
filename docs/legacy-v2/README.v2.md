> **LEGACY V2 — PENDING FOR V3.** Historical V2 reference only; not an active V3 requirement. V2 completion statuses below are historical and unchanged. No gameplay, UI scene or workflow is carried into V3 unless separately approved.

# Abyssal Singularity

Baseline AS-001 uses Godot 4.7.2 stable and targets Android in portrait. Open `project.godot` in that editor and run the main scene to see the placeholder shell.

## Project guidance
Read the latest `AGENTS.md`, `ROADMAP.md`, `GDD.md`, `ARCHITECTURE.md`, `DATA_DESIGN.md`, `MODULAR_ARCHITECTURE.md`, `CODE_QUALITY.md`, `MODEL_ROUTING.md` and `GIT_WORKFLOW.md` in this repository. For MVP2 also use `MVP2_DESIGN.md` and the relevant feature plans; at AS-012 consult `MVP2_RESOURCE_PROPOSAL.md` for provisional parameters only (approved designs take precedence); for UI use `UI_DESIGN.md` and `LOCALIZATION.md`. Do not rely on a separate documentation bundle.

## Checks

Run these commands from the repository root with Godot on PATH. CI uses Ubuntu 24.04 and Python 3.13.11. The Python checks use the standard library.

```sh
python -m unittest discover -s tests/unit -v
python tools/quality/check_architecture.py
python tools/validation/check_json.py
godot --headless --path . --editor --import
godot --headless --path . --quit-after 3
godot --headless --path . --script res://tests/run_tests.gd
```

On Windows, use the Godot console executable to see output. The import, launch and test commands should finish without Godot errors. The test runner checks startup, scene reload and portrait layouts at 360×800, 412×915 and 320×568. With a graphical Godot session, run the same test script without `--headless` and pass `-- --capture-dir=<existing directory>` to save all three screenshots.

The architecture checker reports file and line findings for GDScript naming, physical script size, and statically identifiable dependencies. It follows literal Godot resource paths, known GDScript class names and scene resource references. Review dynamic references, function complexity, UI ownership and dependency injection manually. The Python data check validates JSON envelopes under `data/`. The Godot config suite validates feature schemas, cross-references and the Rune visual mappings that the startup loader uses.

To smoke-test packaged data, run `godot --headless --path . --export-pack Android build/as003-config.pck` after creating the `build` directory. Then run `godot --headless --main-pack <absolute-pack-path> --quit-after 3` from an empty working directory.

## Ownership

- `scenes/main` starts the single `GameManager` Autoload through `scripts/core/game_bootstrap.gd`.
- `scenes/shared` owns the portrait shell. Its theme lives under `resources/themes` as a TRES resource.
- Add feature scripts and feature UI under `scripts/features/<feature>/` as each task introduces them. Add shared math and infrastructure under the paths in [MODULAR_ARCHITECTURE.md](MODULAR_ARCHITECTURE.md).

Android APK export and device checks are scheduled for AS-011.
