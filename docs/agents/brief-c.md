# Brief C — Auto-Attack Weapons (Magic Bolt)

Project: `/Users/miklas.meinhard/Projects/project-survivor` (Godot 4.7.2, GDScript).
Read `CLAUDE.md` and **`docs/CONTRACTS.md` first** — the contract defines the shared API. Touch only your own files.

## Your files

- `scenes/weapons/magic_bolt.tscn`
- `scenes/weapons/weapon_pivot.tscn` (currently a placeholder — replace it)
- `scripts/weapons/magic_bolt.gd`
- `scripts/weapons/weapon_manager.gd` (currently a placeholder — replace it)
- `tests/test_weapons.tscn` (+ optional helper scripts under `tests/`)

## Magic bolt

`Area3D` named `MagicBolt`, collision layer 4, mask 3, `monitoring = true`.
`CollisionShape3D` sphere 0.28; `MeshInstance3D` `SphereMesh` radius 0.22, emissive violet `#b06bff`.

```gdscript
func setup(direction: Vector3, damage: float, target: Node3D = null) -> void
```

- Move in `_physics_process` at `speed := 18.0` along the (normalized) direction, `global_position +=`.
- Slight homing when a target is alive: rotate the direction toward the target with a limited turn rate
  (~4 rad/s) — enough to feel guided, not a guaranteed hit.
- `body_entered` → if `body.is_in_group("enemies")` and `body.has_method("take_damage")`:
  `body.take_damage(damage)`, then `queue_free()`.
- Free after `lifetime := 2.0` s. Also free if it leaves a 60 m radius from the origin.
- Keep it cheap for mobile: no lights, no particles (a short scale-pop tween on spawn is fine).

## Weapon pivot + manager

`weapon_pivot.tscn`: `Node3D` named `WeaponPivot` with `weapon_manager.gd`.

```gdscript
func upgrade_weapon() -> int   # increments level, returns the new level
func get_weapon_level() -> int
```

- Attack loop on a timer, not every frame: base interval `0.9 s`, divided by
  `player.attack_speed_mult` if that property exists (defensive lookup via
  `get_tree().get_first_node_in_group("player")`).
- Acquire the **nearest** node in group `enemies` within `range := 18.0` (skip dead/freed nodes).
- If a target exists: rotate the pivot to face it (`look_at` on the XZ plane, keep Y up), then fire
  `bolt_count` bolts with a small angular spread (e.g. ±7° for 2, ±10° for 3).
- Damage: `base_damage := 12.0` × `(1.0 + 0.15 × (weapon_level - 1))` × `player.damage_mult`.
- Bolt count by weapon level: 1 at lv1–2, 2 at lv3–4, 3 at lv5+ (`clampi(1 + int((lvl - 1) / 2), 1, 3)`).
- Level starts at 1.

## Test scene `tests/test_weapons.tscn`

`Node3D` root with the weapon pivot at origin, a dummy enemy `Node3D` in group `enemies` 6 m away with a
helper script exposing `take_damage(amount) -> void` (count hits, print a line), and a dummy player
`Node3D` in group `player` with `damage_mult` / `attack_speed_mult` properties. The test script calls
`upgrade_weapon()` twice after ~0.5 s and prints the level, so the multi-bolt path is exercised.
300 frames headless, no ERROR lines.

## Verify and report

```bash
godot --headless --path . --import
godot --headless --path . --quit-after 300 res://tests/test_weapons.tscn
```

No ERROR lines. Then write `docs/agents/report-c.md`: files, commands + exit status, warnings, deviations.
Do not commit, do not touch files outside your list.
