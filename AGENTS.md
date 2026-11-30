# Repository Guidelines

## Project Structure

Project TOWER is a ten-floor, top-down action roguelite built with Godot 4.7.2 and GDScript. The entry scene is `scenes/main.tscn`. It loads F1–F10 in the order declared by `Main.floors`. The independent title screen is `scenes/ui/title_screen.tscn`.

- `scripts/run_controller.gd` coordinates run phases, floor transitions, and checkpoints. `scripts/floor_manager.gd` runs waves. `scripts/run_save.gd` and `scripts/run_codex.gd` own the separate run and discovery formats.
- `scripts/arena_layout.gd` defines the shared hex boundary, cover, and pathfinding. `data/floor_topology.gd` defines distinct cover formations. `scripts/floor_features.gd` owns pots, arrow plates, and floor landmarks.
- `scripts/game_ui.gd`, `scripts/inventory_panel.gd`, `scripts/settings_panel.gd`, and `scripts/opening_cutscene.gd` (`scenes/ui/opening_cutscene.tscn`) build the HUD, four inventory tabs, menus, and the 18-shot opening cutscene. `localization/game.csv` owns the six-column Simplified Chinese and US English text table. Keep the two imported `.translation` resources with it.
- `assets/edition/` contains the base game art. `assets/upgrade/` contains the animation, tower, and opening cutscene art (`assets/upgrade/opening/`, 21 `640 × 360` frames baked from `tools/art/sources/opening/` via `tools/art/bake_opening.py`) used by the current renderer. `docs/asset-handoff.md` and `docs/opening-cutscene-spec.md` record asset sources, dimensions, attachment points, cutscene specs, and audio cues. `docs/GDD.md`, `docs/architecture.md`, and `docs/worldbuilding.md` document design, technical contracts, and story.

Keep Godot's relevant `.uid` and `.import` files with their source files. Git ignores `.godot/`, `android/`, `builds/`, and the machine-specific `.codex/config.toml`.

## Gameplay and Data Contracts

- Edit the **参数** and **楼层** sheets in `data/design/settings.xlsx` to change workbook-managed combat, item, world, or floor settings. Run `tools/export_settings.py` (which defaults to `data/design/settings.xlsx`) to regenerate `data/edition_settings.gd` and `data/floors/floor_*.tres`. Commit the workbook and generated changes together. Keep entity IDs and parameter units stable.
- F1–F9 each unlock stairs and one blood bead after all waves are cleared. The altar art defines the bead and light anchor. F10 returns control after the defeated lord's dialogue. Interacting with the ready crystal starts the ending.
- Use the same obstacle footprint for drawing, movement, projectile obstruction, placement, and navigation. Use the player foot radius for movement and saved position validation, and the separate hit radius for incoming projectiles.
- Start one-shot camera motion when entering its scene. Keep dialogue replay and movement bindings independent of camera framing. Derive the F1 and F10 cutaway text column from the illustrated panel's bounds.
- Keep the `82.0s` `State.OPENING` cutscene (`scripts/run_cinematics.gd`, `scripts/opening_cutscene.gd`) deterministically time-driven for save/resume (`data.transition`), supporting `next` shot advance, skip, pause, and reduced-motion static fallback (with `S01`, `S02`, and `S18` always static), while keeping `TowerGrounds` hidden until the final dissolve reveal.
- Calculate displayed and actual stats from the same equipment and corruption data. A mid-wave save must restore the wave opening. Free exploration must preserve completed actions. Keep the codex and settings independent of run rollback. See the save contract in `docs/architecture.md`.
- Use stable localization IDs, document matching placeholders in both locales, and return changed text to `draft` for bilingual review. Check both languages when changing UI layout.
- Keep attack timing and collision in gameplay code. Drive art, telegraphs, and sound from the same state or event. Record the resource slot, trigger, specification, and source in the asset handoff when adding assets.

## Development and Verification

Run these commands from the repository root. On macOS use `/Applications/Godot.app/Contents/MacOS/Godot` if `godot` is missing from PATH.

```sh
godot --editor --path .
godot --headless --path . --import
godot --headless --path . --script res://tests/test_mvp.gd -- --candidate
godot --headless --path . --script res://tests/test_settings.gd
python3 tools/export_settings.py --check
python3 tools/import_localization.py --candidate --check
python3 tools/art/bake_opening.py --check
```

`tools/export_settings.py` and `tools/import_localization.py` default to `data/design/settings.xlsx` and `data/design/localization.xlsx`, and also accept an explicit `.xlsx` path or `TOWER_SETTINGS_WORKBOOK` / `TOWER_LOCALIZATION_WORKBOOK` overrides.

Run the relevant suites after changes. Use the main scene to verify affected input, UI, audiovisual feedback, and bilingual flows. Test title and in-game layouts at 1152 × 648 and 960 × 540 when changing interface layout.

For changes to cover or the summit, check approach to the visible obstacle from every side, save and reload beside it, and verify that repeated left input during and after F10 dialogue preserves camera framing. Check both languages at both window sizes for the opening cutscene, the F1 and F10 cutaways, and the F10 ending.

Use the Windows x86_64 and macOS universal presets in `export_presets.cfg` with matching Godot export templates. Record the source commit, package hashes, device checks, and playtest limitations in the local QA record in the sibling `Project-TOWER-Notes` directory and the [team QA workbook](https://docs.qq.com/sheet/DT2piZmt4T3VIbUFZ?tab=fmlbif). Scripted progression and physical-device playtests are separate checks. Use the [team document index](https://docs.qq.com/sheet/DT2t0WEdBd3RGcFFz?tab=BB08J2) for production and delivery materials.

## Coding and Licensing

Use UTF-8 and LF line endings. Indent GDScript with tabs. Use `snake_case` for files, variables, and functions, `PascalCase` for classes, and `UPPER_SNAKE_CASE` for constants. Keep unrelated changes to `addons/godot_ai/` out of project patches.

The root `LICENSE` covers original project material that the contributors can license. Preserve third-party notices, including Noto Sans SC's OFL and the Godot AI addon's own MIT license. Record provenance and any additional license terms for new assets and dependencies.

## Commits and Pull Requests

Use concise imperative commit subjects. Describe behavior changes and checks in pull requests, link related issues, and include images or recordings for visible changes. Call out render and physics setting changes.
