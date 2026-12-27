# Brief B — Enemies, Spawner, XP Crystals

Project: `/Users/miklas.meinhard/Projects/project-survivor` (Godot 4.7.2, GDScript).
Read `CLAUDE.md` and **`docs/CONTRACTS.md` first** — the contract defines the shared API. Touch only your own files.

## Your files

- `scenes/enemies/skeleton.tscn`
- `scenes/enemies/xp_crystal.tscn`
- `scenes/enemies/enemy_spawner.tscn`
- `scripts/enemies/enemy.gd`
- `scripts/progression/xp_crystal.gd`
- `scripts/managers/enemy_spawner.gd`
- `tests/test_enemies.tscn` (+ optional helper scripts under `tests/`)

## Skeleton scene

`CharacterBody3D` named `Skeleton`, group `enemies`, collision layer 3, mask 1|2.

- `CollisionShape3D` — `CapsuleShape3D` radius 0.4 height 1.5, y 0.75
- `Body` — `CapsuleMesh` radius 0.35 height 1.2, material `#d8d3c2`, y 0.6
- `Skull` — `SphereMesh` radius 0.22, y 1.55, `#efe9d6`
- `HealthBar` — thin `BoxMesh` (0.8 × 0.08 × 0.08) above the head, `billboard` enabled, scaled on X by the
  health fraction; hide it while at full health.

## `enemy.gd`

```gdscript
signal died
var health: float
func take_damage(amount: float) -> void
func setup(difficulty: float) -> void
```

- Exports: `max_health := 30.0`, `move_speed := 3.2`, `contact_damage := 8.0`, `xp_value := 1`.
- Chase the node in group `player` with `move_and_slide()` in XZ (no gravity). Keep a small separation from
  other enemies (refresh the neighbor list ~5×/s via a timer, push away when closer than 0.9 m).
- Contact damage: within 1.1 m of the player, deal `contact_damage` every 0.8 s — call
  `player.take_damage()` only if `player.has_method("take_damage")`.
- `take_damage`: flash the body material briefly (tween or `self_modulate`-style mesh material override),
  emit nothing until death. On death: emit `died`, instantiate `xp_crystal.tscn` at the global position,
  `queue_free()`.
- `setup(difficulty)`: `max_health *= difficulty`, `health = max_health`, slightly scale `contact_damage`.
- Never call `RunManager.register_kill()` here.

## XP crystal

`Area3D` named `XPCrystal`, group `pickups`, layer 5, mask 2, `@export var value := 1`.
`CollisionShape3D` sphere 0.45; `MeshInstance3D` with `PrismMesh` or `SphereMesh` (0.3), emissive cyan
`#35e0d0`, emission energy ~2. Bob up/down + rotate in `_process`.

Magnet: get the player node defensively; radius `3.5` multiplied by `player.pickup_radius_mult` if the
property exists. Inside the radius, accelerate toward the player; within 0.6 m → `RunManager.add_xp(value)`
and `queue_free()`. Free after 60 s.

## Enemy spawner

`enemy_spawner.tscn`: `Node3D` + `enemy_spawner.gd`, `@export var skeleton_scene: PackedScene` preloaded with
`preload("res://scenes/enemies/skeleton.tscn")` as default.

- Spawn ring 16–24 m around the player, random angle.
- Interval shrinks from 2.0 s to 0.55 s over 600 s: `interval = lerp(2.0, 0.55, clamp(elapsed/600, 0, 1))`.
- Max 60 alive enemies; count children in group `enemies`.
- Difficulty passed to `setup()`: `1.0 + RunManager.elapsed / 120.0`.
- Only spawn while `RunManager.run_active`. Emit `wave_changed(alive: int)` when the count changes.
- Because enemies are spawned as children of the spawner, they die with it — fine.
- On enemy `died` signal → `RunManager.register_kill()` (connect once per spawned enemy).

## Test scene `tests/test_enemies.tscn`

`Node3D` root, ground `StaticBody3D` (60×1×60, layer 1), a dummy `Node3D` in group `player` with a helper
script that has `take_damage(amount)` and `pickup_radius_mult` (so the enemy and crystal code paths work),
the spawner, and `RunManager.start_run()` called from a small helper script. Run 300 frames headless — no
errors, and at least one enemy must spawn.

## Verify and report

```bash
godot --headless --path . --import
godot --headless --path . --quit-after 300 res://tests/test_enemies.tscn
```

No ERROR lines. Then write `docs/agents/report-b.md`: files, commands + exit status, warnings, deviations.
Do not commit, do not touch files outside your list (`RunManager` already exists — use it, don't edit it).
