# Report C — Auto-Attack Weapons (Magic Bolt + Fireball + Orbit Blades)

## Files

- `scripts/weapons/weapon_manager.gd`
- `scenes/weapons/weapon_pivot.tscn`
- `scripts/weapons/magic_bolt.gd`
- `scenes/weapons/magic_bolt.tscn`
- `tests/test_weapons.gd` + `tests/test_weapons.tscn` (created)
- `data/weapons/weapon_definition.gd` + `data/weapons/fireball.tres` (M1.2)
- `scripts/weapons/fireball_weapon.gd` + `scenes/weapons/fireball_weapon.tscn` (M1.2)
- `scripts/weapons/fireball.gd` + `scenes/weapons/fireball.tscn` (M1.2)
- `tests/test_fireball.gd` + `tests/test_fireball.tscn` (M1.2)
- `data/weapons/orbit_blades.tres` (M1.3)
- `scripts/weapons/orbit_blades.gd` + `scenes/weapons/orbit_blades.tscn` (M1.3)
- `tests/test_orbit_blades.gd` + `tests/test_orbit_blades.tscn` (M1.3)

## What was built

- `WeaponPivot` (Node3D) auto-targets the nearest node in group `enemies` within 18 m and fires on a
  cooldown (`0.9 s / attack_speed_mult`).
- Bolt count by level: 1 (lv1–2), 2 (lv3–4), 3 (lv5+), with a small angular spread; `upgrade_weapon()` /
  `get_weapon_level()` implemented.
- `MagicBolt` Area3D, layer 4 / mask 3, travels at 18 m/s with mild homing toward its target, damages the
  first enemy body it enters and frees itself; lifetime 2 s.

## Fireball (M1.2)

- `WeaponDefinition` resource (`data/weapons/weapon_definition.gd`) configures auto-attacking weapons;
  `data/weapons/fireball.tres` holds id, display name, damage (18), interval (2.2 s), range (16 m) and the
  projectile scene.
- `FireballWeapon` sits on the player as a locked child. The first `fireball` upgrade pick unlocks it,
  later picks raise the weapon level. Damage scales `+20 %` per level, blast radius `+0.25 m` per level,
  and projectile count becomes 2 at lv3 and 3 at lv5.
- `Fireball` projectile (Area3D, layer 4 / mask 1|3) flies at 14 m/s with mild homing, explodes on the
  first body contact or after 3 s, damages every enemy inside the horizontal blast radius and applies a
  3 s burn (20 % of hit damage per second, ticked every 0.5 s by `enemy.gd`). A short expanding emissive
  sphere gives placeholder explosion feedback.
- Upgrade card: `data/upgrades/fireball.tres`; `upgrade_system.gd` unlocks or upgrades `FireballWeapon`.

## Orbit Blades (M1.3)

- `OrbitBlades` sits on the player as a locked child. The first `orbit_blades` upgrade pick unlocks it,
  later picks raise the weapon level (max 5).
- Blades are created at runtime as `Area3D`s (layer 4 / mask 3): one blade per weapon level. They orbit at
  y = 1.2 with radius `2.2 + 0.2 × (level−1)` and angular speed `2.4 + 0.25 × (level−1)` rad/s.
- Contact damage is `8 × (1 + 0.15 × (level−1)) × player.damage_mult` with a per-target cooldown of
  `0.5 / attack_speed_mult` seconds. `get_blade_count()` exposes the active blade count for tests.
- Config lives in `data/weapons/orbit_blades.tres`; the upgrade card is `data/upgrades/orbit_blades.tres`.
- Note: runtime blade areas must not set `monitorable = false`, otherwise Godot 4.7 stops reporting
  body overlaps for that area.

## Commands and status

```bash
godot --headless --path . --import                                   # exit 0
godot --headless --fixed-fps 60 --path . --quit-after 300 res://tests/test_weapons.tscn
# TEST_WEAPONS level_before=1 level_after=3 hits=7  TEST_WEAPONS OK  # exit 0
godot --headless --fixed-fps 60 --path . --quit-after 300 res://tests/test_fireball.tscn
# TEST_FIREBALL hits_a=2 hits_b=2 burns_a=2 burns_b=2 level=1  TEST_FIREBALL OK  # exit 0
godot --headless --fixed-fps 60 --path . --quit-after 300 res://tests/test_orbit_blades.tscn
# TEST_ORBIT_BLADES hits=4 level=3 blades=3  TEST_ORBIT_BLADES OK  # exit 0
```

`test_weapons` exercises the multi-bolt path (upgrades to level 3 at ~0.5 s). `test_fireball` places two
targets close together and confirms one explosion hits and ignites both.

## Contract alignment

- Per-level damage scaling is implemented: `_damage()` returns
  `_base_damage * (1.0 + 0.15 * (weapon_level - 1)) * player.damage_mult`, matching the contract.
- The manager reads `damage_mult` / `attack_speed_mult` from its parent node (the pivot is a child of the
  player) rather than `get_first_node_in_group("player")`. Equivalent at runtime; kept as-is.

## Open issues

- None blocking.
