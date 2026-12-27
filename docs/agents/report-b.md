# Report B — Enemies, Spawner, XP Crystals

## Files

- `scripts/enemies/enemy.gd`
- `scenes/enemies/skeleton.tscn`
- `scripts/progression/xp_crystal.gd`
- `scenes/enemies/xp_crystal.tscn`
- `scripts/managers/enemy_spawner.gd`
- `scenes/enemies/enemy_spawner.tscn` (created)
- `tests/test_enemies.gd` + `tests/test_enemies.tscn` (created)
- `data/enemies/enemy_definition.gd` + `skeleton/goblin/zombie/shadow_bat.tres` (M1.4)
- `scenes/enemies/{goblin,zombie,shadow_bat}.tscn` (M1.4)
- `tests/test_enemy_variety.gd` + `tests/test_enemy_variety.tscn` (M1.4)
- `data/enemies/skeleton_champion.tres` + `scenes/enemies/skeleton_champion.tscn` (M1.5)
- `tests/test_elites.gd` + `tests/test_elites.tscn` (M1.5)
- `scripts/bosses/forest_king.gd` + `scenes/bosses/forest_king.tscn` (M1.6)
- `data/waves/06_boss.tres` (M1.6 boss scene binding)
- `tests/test_boss.gd` + `tests/test_boss.tscn` (M1.6)
- `data/enemies/skeleton_warlord.tres` + `scenes/enemies/skeleton_warlord.tscn` (M1.7)
- `tests/test_miniboss.gd` + `tests/test_miniboss.tscn` (M1.7)

## What was built

- `Skeleton` CharacterBody3D, group `enemies`, layer 3 / mask 1|2. Chase AI toward group `player`,
  neighbour separation refreshed every 0.2 s, contact damage 8 every 0.8 s within 1.1 m.
- `take_damage` with a brief mesh flash; on death emits `died`, drops an XP crystal, frees itself.
- `setup(difficulty)` scales max health.
- XP crystal Area3D, layer 5 / mask 2, bobs/spins, magnets toward the player inside a radius, awards XP
  and frees itself (also frees after 60 s).
- Spawner: ring 16–24 m, max 60 alive, only while `RunManager.run_active`, emits `wave_changed`.

## M1.4 enemy variety (new)

- `EnemyDefinition` resource holds `max_health`, `move_speed`, `contact_damage`, `contact_interval`,
  `xp_value`, `behavior`, `unlock_time`, `spawn_weight` and a `scene_path` string.
- Four definitions: Skeleton (baseline), Goblin (fast/low HP at 2:00), Zombie (slow/tanky at 4:00),
  Shadow Bat (flying at 6:00). `enemy.gd` copies the definition into the exported stats on `_ready`.
- Flyer behaviour removes collision layer 1 at runtime, so the bat ignores trees and ground.
- Spawner loads `data/enemies/*.tres`, filters by `unlock_time <= RunManager.elapsed` and picks weighted
  by `spawn_weight`. Exposes `get_definitions()` / `get_available_definitions()` /
  `pick_definition_for_time()` for tests.
- `tests/test_enemy_variety.tscn` checks the 4 definitions, unlock boundaries, weighted variety, and for
  each type: stats copied, chase movement, death, and an XP crystal with the right value.

## M1.5 elites (new)

- `EnemyDefinition` gained `is_elite` and `damage_reduction` (0..0.9 fraction). `enemy.gd` copies the
  armor value and applies it in `take_damage`: `health -= amount * (1 - damage_reduction)`.
- First elite `Skeleton Champion`: 240 HP, speed 2.8, contact damage 18 every 1.1 s, 30 % armor, 6 XP,
  unlocked at 240 s with spawn weight 0.25. Scene has a larger body, gold crown, aura ring and wider bar.
- Spawner weights elite definitions by `spawn_weight * elite_wave_weight_multiplier` (default 3.0) while
  the active wave is `elite`; exposes `get_spawn_weight(definition)` for tests.
- `tests/test_elites.tscn` verifies the unlock boundary, weighted appearance, stats, aura node, 30 % damage
  reduction and a 6-XP crystal drop. `test_enemy_variety` and `test_elites` now expect six definitions.

## M1.6 Forest King boss (new)

- `ForestKing` (`CharacterBody3D`, groups `boss` + `enemies`) has a chase/telegraph/charge/recovery state
  machine, 2500 HP, 15 % damage reduction and 20 contact damage every 1 s.
- Four telegraphed attacks: spikes (red discs, first on the player's position), summon (three skeletons),
  charge (red line) and rage below 40 % HP (speed/contact/charge buffs, aura, faster attacks).
- Telegraph markers are created from unshaded emissive primitives under a top-level `Telegraphs` node and
  are cleared before hit effects spawn. `force_attack()` exists for deterministic tests.
- The spawner pauses regular spawning on a `boss` wave, instances `wave.enemy_scene` (fallback:
  `boss_scene`) at `player + (0, 0, -12)`, exposes `get_boss()` and clears it on `boss_died`.
  `data/waves/06_boss.tres` now points at `forest_king.tscn`. Boss death reports `forest_king` kill and
  boss-defeat quest progress, then emits `wave_changed`.
- Boss death registers the run kill from `forest_king.gd` itself, emits `boss_died` and calls
  `RunManager.end_run(true)`; summoned skeleton deaths also advance skeleton kill quest progress.
- `tests/test_boss.tscn` verifies the 10:00 spawn, HP bar binding, spikes/charge/summon telegraphs,
  rage, boss death and the `run_won` victory state.

## M1.7 Skeleton Warlord mini-boss (new)

- `skeleton_warlord` definition: 700 HP, speed 2.6, 24 contact damage every 1 s, 25 % damage reduction,
  30 XP, elite, unlocked at 480 s, `spawn_weight = 0.0` so regular selection never picks it.
- Dedicated scene is a large armored skeleton with axe, purple aura and health bar; groups `boss`,
  `enemies` and `miniboss`; layer 4 / mask 3.
- `enemy.gd` now exposes `display_name` and `health_changed(current, maximum)` so the HUD BossBox tracks
  the mini-boss while it takes damage.
- Spawner spawns it once at `player + (0, 0, -10)` on the 08:00 mini-boss wave, keeps regular spawning
  active, exposes `get_miniboss()`, reports its death to `QuestManager`/`RunManager`, and clears it before
  the 10:00 boss takes over the HUD bar.
- `tests/test_miniboss.tscn` verifies spawn timing, groups, display name, scaled 1960 HP, weighted-pool
  exclusion, HUD binding, continued regular spawns and death cleanup.
- `enemy.gd` also plays the shared `enemy_hit`/`enemy_die`/`boss_die` SFX through `AudioManager`;
  headless tests simulate playback bookkeeping.

## Commands and status

```bash
godot --headless --path . --import                                   # exit 0
godot --headless --fixed-fps 60 --path . --quit-after 300 res://tests/test_enemies.tscn
# TEST_ENEMIES alive=1  TEST_ENEMIES OK                             # exit 0
godot --headless --fixed-fps 60 --path . --quit-after 300 res://tests/test_enemy_variety.tscn
# TEST_ENEMY_VARIETY definitions=6  TEST_ENEMY_VARIETY OK types=6   # exit 0
godot --headless --fixed-fps 60 --path . --quit-after 300 res://tests/test_elites.tscn
# TEST_ELITES definitions=6  TEST_ELITES OK elite_xp=6             # exit 0
godot --headless --fixed-fps 60 --path . --quit-after 300 res://tests/test_boss.tscn
# TEST_BOSS OK                                                     # exit 0
godot --headless --fixed-fps 60 --path . --quit-after 300 res://tests/test_miniboss.tscn
# TEST_MINIBOSS OK                                                 # exit 0
```

## Contract alignment

All previously noted deviations are resolved:

- Kill registration moved to the spawner: `_on_enemy_died()` calls `RunManager.register_kill()` and the
  enemy's `_die()` no longer does. Exactly one kill is counted per death.
- Spawn interval now follows `lerpf(initial_interval, min_interval, clamp(elapsed / 600.0, 0, 1))`.
- The crystal reads `pickup_radius_mult` and uses `3.5 * pickup_radius_mult` as the magnet radius.

## Open issues

- None blocking. Elite, mini-boss and boss visuals are still primitives.
