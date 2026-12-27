# Brief D — HUD, Level-Up Screen, Upgrade System

Project: `/Users/miklas.meinhard/Projects/project-survivor` (Godot 4.7.2, GDScript).
Read `CLAUDE.md` and **`docs/CONTRACTS.md` first** — the contract defines the shared API. Touch only your own files.

`scripts/managers/run_manager.gd` already exists (autoload `RunManager`) and implements the contract.
Review it against `docs/CONTRACTS.md`; if something is wrong, fix it **without changing the public API** and
note it in your report.

## Your files

- `scripts/managers/run_manager.gd` (review/fix only)
- `scripts/progression/upgrade_system.gd`
- `data/upgrades/upgrade_definition.gd` (`class_name UpgradeDefinition`)
- `data/upgrades/*.tres` (six files, see below)
- `scenes/ui/hud.tscn`, `scripts/ui/hud.gd`
- `scenes/ui/level_up_screen.tscn`, `scripts/ui/level_up_screen.gd`
- `tests/test_ui.tscn` (+ optional helper scripts under `tests/`)

## UpgradeDefinition (Resource)

```gdscript
class_name UpgradeDefinition
extends Resource

@export var id: StringName
@export var display_name: String
@export var category: String      # "Weapon" or "Passive"
@export var description: String
@export var max_level: int = 5
```

Six `.tres` files (script set to `upgrade_definition.gd`, German descriptions):

| file | id | display_name | category | description | max_level |
|---|---|---|---|---|---|
| `magic_bolt.tres` | `magic_bolt` | Magic Bolt | Weapon | "Mehr Projektile und Schaden." | 5 |
| `arcane_power.tres` | `arcane_power` | Arcane Power | Passive | "Erhöht deinen Schaden um 15 %." | 5 |
| `swift_hands.tres` | `swift_hands` | Swift Hands | Passive | "Erhöht deine Angriffsgeschwindigkeit um 12 %." | 5 |
| `vitality.tres` | `vitality` | Vitality | Passive | "Erhöht deine maximalen Lebenspunkte um 20." | 5 |
| `quick_feet.tres` | `quick_feet` | Quick Feet | Passive | "Erhöht deine Bewegungsgeschwindigkeit um 8 %." | 5 |
| `magnetism.tres` | `magnetism` | Magnetism | Passive | "Erhöht den XP-Sammelradius um 25 %." | 5 |

## UpgradeSystem (Node)

- On `_ready`: load every `UpgradeDefinition` from `res://data/upgrades/` (use `DirAccess.get_files_at`,
  skip `.gd`), keep the level per id (starts at 1 for `magic_bolt`, 0 for passives... see note).
  **Note:** treat the weapon level as owned by `WeaponPivot.get_weapon_level()`; the UpgradeSystem only
  tracks the number of times an upgrade was taken, and caps it at `max_level`.
- `func get_offers(count: int = 3) -> Array[UpgradeDefinition]` — random, no duplicates, skip entries whose
  taken count reached `max_level`.
- `func apply(upgrade: UpgradeDefinition) -> void` — increment the count, then:
  - `magic_bolt` → `weapon_pivot.upgrade_weapon()` (find the pivot via the player node / `get_node_or_null`)
  - `arcane_power` → `player.apply_stat_bonus("damage_mult", 0.15)`
  - `swift_hands` → `player.apply_stat_bonus("attack_speed_mult", 0.12)`
  - `vitality` → `player.apply_stat_bonus("max_health", 20.0)`
  - `quick_feet` → `player.apply_stat_bonus("move_speed", 0.08)`
  - `magnetism` → `player.apply_stat_bonus("pickup_radius", 0.25)`
  All lookups defensive (`is_instance_valid`, `has_method`).

## HUD

`CanvasLayer` + `hud.gd`.

- Top-left: `Label "HP"` + `ProgressBar` (~260×22, red/green fill), value from the player's `health`/`max_health`.
- Top-center: `Label` timer `MM:SS` from `RunManager.elapsed`.
- Top-right: `Label "Kills: 0"`.
- Bottom-center: XP `ProgressBar` (~55 % screen width, cyan) + `Label "Lv 1"` and XP numbers.
- Connect `RunManager` signals in `_ready`; find the player via group lookup and connect `health_changed`
  defensively (retry once via `await get_tree().process_frame` if the player is not there yet).
- Use anchors/`set_anchors_preset` + offsets so it works at 1280×720 and on 20:9 phones. No text that
  overlaps the touch controls (bottom-left joystick, bottom-right dash).

## Level-up screen

`CanvasLayer`, `process_mode = PROCESS_MODE_ALWAYS`, hidden initially.

- Full-rect dim `ColorRect` (black, alpha 0.65), centered `PanelContainer` with `VBoxContainer`:
  `Label "Level Up"` (big), `Label "Wähle dein Upgrade!"`, `HBoxContainer` with three offer buttons.
- Each offer button: `custom_minimum_size` ~200×220, `text` with name, category and description
  (autowrap / `Button.text` plus `alignment`), `focus_mode = FOCUS_ALL`; connect `pressed`.
- On `RunManager.leveled_up`: if already visible, return; show, populate with `UpgradeSystem.get_offers(3)`.
  If fewer than 3 offers exist, show what is available (never crash).
- On click: `UpgradeSystem.apply(offer)`, `RunManager.consume_level_up()`, hide, and either show again if
  `RunManager.has_pending_level_up()` or `get_tree().paused = false`.
- Opening/closing must be pause-safe (the tree is paused while it is visible; the CanvasLayer is ALWAYS).

## Test scene `tests/test_ui.tscn`

`Node3D` root with HUD, level-up screen, UpgradeSystem, a dummy player `Node3D` in group `player` with
`apply_stat_bonus`/`health_changed` helper script, a dummy weapon pivot with `upgrade_weapon()`, and a helper
that calls `RunManager.start_run()` then `RunManager.add_xp(50.0)`. 300 frames headless, no ERROR lines,
and at least one `leveled_up` handled (print a line when the screen shows).

## Verify and report

```bash
godot --headless --path . --import
godot --headless --path . --quit-after 300 res://tests/test_ui.tscn
```

No ERROR lines. Then write `docs/agents/report-d.md`: files, commands + exit status, warnings, deviations.
Do not commit, do not touch files outside your list.
