# rustDemo — Godot 4 RTS Prototype

**English** | [简体中文](README.zh-CN.md)

A learning-oriented Real-Time Strategy (RTS) prototype built with **Godot 4.5** and **GDScript**.
The project focuses on data-driven units, mod support, pathfinding, combat, building, production
queues, economy, HUD and a strategic enemy AI.

> This project is for personal learning, technical research and discussion only.
> It is **not** intended for commercial use. Third-party game assets remain the property of
> their original authors — see [Assets & Legal Notice](#assets--legal-notice).

## Features

- **Data-driven 64×36 map**: per-cell terrain rendered with `TileMapLayer`; deep water, water,
  shallow water, sand, grass, dirt, stone, cliff, lava, snow and ice.
- **Strict land movement**: ordinary land units cannot enter any water, lava or cliff cell;
  bridges remain passable. Walkable terrain has no speed differences (all 1.0).
- **RTS controls**: click/box selection, viewport same-type double-click selection, right-click
  move/attack, multi-select type preview tiles, shared group-move indicator point.
- **Pathfinding & collision**: `AStarGrid2D`, buildings as hard obstacles, soft unit avoidance,
  occupied-cell-aware path smoothing, chase repathing, stuck recovery and mass-based pushing.
  Buildings are static and cannot be pushed by units.
- **Combat**: turrets, range, fire interval, warm-up, recoil, independent projectiles that only
  detonate at their target point, direct/area damage, armour, shields and energy/ammo usage.
- **Build system**: pre-build placement via click, drag painting or Shift-click queueing;
  resources are only charged when a builder actually starts construction. Builders cooperate,
  repair damaged buildings and show a clean green build beam.
- **Production system**: queues, Shift-click up to 5 rounds, simultaneous orders from multiple
  buildings, `producesUnit` lists, `[canBuild_*]`-derived production and rally points.
- **Economy**: multi-resource ledger (credits plus custom global resources), multi-resource costs
  and generation, HUD resource income display, total income per second.
- **Enemy AI**: independent economy, builds extractors/land factories, produces and stockpiles
  units, attacks in waves, defends its base and tries to rebuild lost structures.
- **INI & MOD system**: each unit/building is one standalone INI; all share a single generic
  `Unit.tscn`. Mod packages can be folders or `.zip` files, enabled/disabled/refreshed in-game.
- **Settings**: master volume, fullscreen and VSync, persisted to `user://settings.cfg`.
- **Detailed HUD**: full attribute list with current values, minimap, action tiles and
  multi-selection type tiles.

## Requirements & Running

1. Install **Godot 4.5** (standard edition is enough; all game logic is GDScript).
2. Place the game art/audio assets in `assets/` (they are excluded from this repository for
   copyright reasons — see [Assets & Legal Notice](#assets--legal-notice)).
3. Open `project.godot` with Godot.
4. Press `F5`; the main scene is `MainMenu.tscn`.

The optional reference mod `未定计划1.0alpha` is also excluded from version control. You can copy it
into `mods/` and enable it in the in-game **MOD** panel.

## Controls

| Input | Action |
| --- | --- |
| Left click | Select a unit/building |
| Left drag | Box-select; if the box contains both buildings and mobile units, only units are selected |
| Double-click a unit | Select all friendly units of the same type inside the current viewport |
| Right click ground | Move selected units; set the rally point when a production building is selected |
| Right click enemy | Attack |
| Right click damaged friendly building | Repair with selected builders |
| Right click incomplete building | Resume construction with selected builders |
| Drag while placing | Paint multiple pre-build positions |
| Hold `Shift` while placing | Keep placement mode after placing |
| Hold `Shift` + production button | Queue up to 5 rounds (limited by resources) |
| Click a type preview in multi-select | Narrow the selection to that unit type |
| Mouse wheel | Zoom camera |
| Right-drag | Pan camera |
| Click/drag minimap | Move camera |
| `Esc` | Cancel placement; otherwise return to lobby |

## Project Structure

```text
.
├── MainMenu.tscn / Lobby.tscn / Settings.tscn / GameMap.tscn
├── ModsPanel.tscn                              # In-game MOD manager
├── HUD.tscn / ActionTile.tscn / SelectionTypeTile.tscn
├── Unit.tscn                                   # Single generic template for all units/buildings
├── Bullet.tscn                                 # Projectile template
├── mods/
│   ├── core/                                   # Required core mod
│   │   ├── mod.ini
│   │   ├── units/                              # One INI per unit/building
│   │   └── resources/credits.ini               # Resource definition
│   └── test_units/                             # Optional example mod
├── scripts/                                    # GDScript source
│   ├── game_map.gd / unit.gd / unit_database.gd
│   ├── mod_manager.gd / settings_manager.gd
│   ├── enemy_commander.gd / enemy_ai.gd
│   ├── hud.gd / action_tile.gd / selection_type_tile.gd
│   ├── mods_panel.gd / settings_menu.gd
│   ├── map_data.gd / pathfinder.gd / terrain_*.gd
│   └── ...
├── tools/generate_mods_md.py                   # Regenerates MODS.md
├── ASSETS.md                                   # Asset inventory and allowed paths
├── MODS.md                                     # INI reference and code table
└── LICENSE
```

## Data-Driven Units & INI System

Every unit and building is defined by a standalone INI file. All of them share the single generic
`Unit.tscn` (just a `CharacterBody2D` + `unit.gd`); sprites, turrets, muzzles, collision shapes,
build beams and projectile visuals are created at runtime from the INI. Adding a new unit only
requires adding an INI file.

Core unit IDs match the original game's IDs (`commandCenter`, `extractor`, `landFactory`,
`builder`, `tank`), plus custom units such as `plasma_tank`.

Supported INI features include:

- `[core]`: display name/description (with `_zh` variants), price as multi-resource lists,
  HP, mass, armour, shield, energy, regeneration, footprint, tags, aliases, builder/production
  fields, `isLocked`, `isUnselectable`, `showOnMinimap`, `builtBy`, etc.
- `[graphics]`: images, scales, frame counts, turret/top textures, muzzle offsets, moving
  animation, build beam and health bar offset; `SHARED:` asset prefix.
- `[movement]`: speed, acceleration, deceleration, turn speed, stop distance.
- `[attack]` / `[turret_1]` / `[projectile_1]`: damage, range, fire interval, warm-up, recoil,
  energy/resource usage per shot, projectile speed, lifetime, direct/area damage, homing, visuals.
- `[action_NAME]`: upgrade/convert actions (`convertTo`, `text`, `text_zh`, `price`,
  `buildSpeed`, `isLocked`, `addResources`, …). Convert actions appear as HUD buttons, take
  time, show a progress bar and replace the unit/building in place while preserving team,
  position, health/shield/energy ratios and selection.
- `overrideAndReplace`: replace existing unit/building IDs at load time (for example a mod's
  base replacing `commandCenter`). Later-loaded enabled mods override earlier ones; core loads
  first.
- `copyFrom`: file-level inheritance in `[core]` and section-level inheritance for
  `[turret_N]` / `[projectile_N]`; `dont_load` skips templates.
- `generation_resources` and `price`: arbitrary `resource=amount` lists; bare numbers default
  to credits.
- `[global_resource]` / `[global_resource_NAME]` definitions with name, short name, colour,
  visibility, rounding and priority conflicts.
- `[canBuild_*]` lists: build options for builders and production options for factories/bases
  without `producesUnit`.

See [MODS.md](MODS.md) for the complete field reference, current unit table and raw INI files.
Regenerate it after editing the Excel code table or mods:

```bash
pip install openpyxl
python tools/generate_mods_md.py
```

The generator expects `代码表1.15超强版(兼容)0830.xlsx` in the project root (excluded from git).

## MOD Packages

A MOD package is either a folder or a `.zip` file inside the game's `mods/` directory:

- Running from the editor/project: `<project>/mods/`
- Exported game: `<directory containing rustDemo.exe>/mods/`

Package layout:

```text
mods/<package_name>/
├── mod.ini              # optional manifest ([mod] name/author/description/default_enabled)
├── units/*.ini          # any number of unit/building definitions
├── resources/*.ini      # resource definitions
└── assets...            # optional mod-local images/audio
```

- `.zip` packages are extracted to `mods/.cache/<package>/`.
- `mods/core` is required and cannot be disabled.
- Open **MOD** from the main menu to view, enable/disable, open the mods folder or refresh packages.
- Enabled states are stored in `user://mods.cfg`; changes reload `UnitDB` immediately.
- `mod.ini` and `mod-info.txt` are both recognized as manifests.

## Exporting

The project includes a Windows Desktop export preset (`export_presets.cfg`, ignored by git).
Example command:

```bash
godot --headless --path . --export-release "Windows Desktop" build/rustDemo/rustDemo.exe
```

Then copy the `mods/` folder next to `rustDemo.exe`. The exported game loads mods from the
`mods/` directory beside the executable (`rustDemo.pck` must stay next to the exe).

## Assets & Legal Notice

- The files under `assets/` (images, audio, fonts) come from the original game and its mod
  authors. Their copyright belongs to their respective owners.
- `代码表1.15超强版(兼容)0830.xlsx` and the reference mod `未定计划1.0alpha` are also
  third-party content.
- These materials are used **only for personal learning, technical research and discussion**,
  not for any commercial purpose. This project claims no rights over them.
- `assets/`, `未定计划1.0alpha/` and the Excel code table are excluded from this repository
  via `.gitignore`. To run the project from source, supply your own legally obtained copies.
- The MIT license in this repository covers **only the source code, scripts and documentation**,
  not the third-party assets or data tables.
- If you are a rights holder and want any material removed, please open an issue and it will be
  removed promptly.

## License

The source code of this project is licensed under the [MIT License](LICENSE).
