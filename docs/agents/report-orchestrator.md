# Report — Orchestrator (integration, tests, game over)

## Integration

- `project.godot`: Mobile renderer, 1280x720 viewport (`canvas_items`), landscape, layer names, `dash` /
  `pause` actions, `emulate_touch_from_mouse`, `RunManager`, `SaveManager`, `QuestManager` and
  `AudioManager` autoloads. Main scene is
  `scenes/main_menu/main_menu.tscn`.
- `scenes/main_menu/main_menu.tscn`: gold balance, best-run level, Play, Upgrades (opens Haven), Heroes
  (character select), Quests (quest overview) and Settings (audio).
- `scenes/game/game.tscn`: environment, light, ground, tree props, and instances of Player, CameraRig
  (`camera_rig.tscn`), EnemySpawner, UpgradeSystem, HUD, PauseMenu, LevelUpScreen, TouchControls,
  GameOverScreen. `scripts/game/game.gd` starts a fresh run, starts quest tracking, applies the selected character
  and purchased Haven upgrades when the scene loads.

## Test suite (created this pass)

| Scene | Script | Checks |
|---|---|---|
| `tests/test_player.tscn` | `test_player.gd` | damage applied, health/dash signals |
| `tests/test_enemies.tscn` | `test_enemies.gd` | spawner produces enemies |
| `tests/test_wave_manager.tscn` | `test_wave_manager.gd` | schedule boundaries, signals, spawner binding |
| `tests/test_weapons.tscn` | `test_weapons.gd` | level-up to 3, multi-bolt hits |
| `tests/test_fireball.tscn` | `test_fireball.gd` | explosion hits + burns multiple targets |
| `tests/test_orbit_blades.tscn` | `test_orbit_blades.gd` | orbiting blade hits with cooldown, level scaling |
| `tests/test_enemy_variety.tscn` | `test_enemy_variety.gd` | 6 types: stats, chase, death, XP drop, weighted pools |
| `tests/test_elites.tscn` | `test_elites.gd` | elite unlock at 04:00, armor, aura, 6-XP drop |
| `tests/test_boss.tscn` | `test_boss.gd` | 10:00 boss spawn, HP bar, telegraphs, rage, victory |
| `tests/test_miniboss.tscn` | `test_miniboss.gd` | 08:00 Skeleton Warlord spawn, HUD, pool exclusion, death |
| `tests/test_pause_menu.tscn` | `test_pause_menu.gd` | HUD button, pause state, buttons, joystick reset, abort |
| `tests/test_ui.tscn` | `test_ui.gd` | 3 queued level-ups handled, tree unpaused |
| `tests/test_game_over.tscn` | `test_game_over.gd` | defeat + victory stats, achievements, buttons, best run |
| `tests/test_save_manager.tscn` | `test_save_manager.gd` | defaults, save/load, best run, migration |
| `tests/test_gold_rewards.tscn` | `test_gold_rewards.gd` | run-gold formula, credit, best run, save/load |
| `tests/test_main_menu.tscn` | `test_main_menu.gd` | start scene, gold/best-level labels, Play, all meta links |
| `tests/test_haven.tscn` | `test_haven.gd` | five upgrades, cost curve, persistence, run-start application |
| `tests/test_heroes.tscn` | `test_heroes.gd` | four characters, unlock rules, selection, Mage run-start stats |
| `tests/test_quests.tscn` | `test_quests.gd` | quest data, Forest chain, crystals, challenges, rewards, persistence, UI |
| `tests/test_settings.tscn` | `test_settings.gd` | audio sliders, mute, live apply, persistence |
| `tests/test_audio.tscn` | `test_audio.gd` | 11 sounds + 2 music tracks, cooldowns, mute, hooks |
| `tests/test_touch_controls.tscn` | `test_touch_controls.gd` | edge clamping, drag normalization, release, left-half gate |
| `tests/game_smoke.tscn` | `game_smoke.gd` | loads the real game scene |

Helpers: `tests/helpers/{dummy_player,dummy_target,dummy_pivot}.gd`.

## Run end screen + restart

- `scripts/ui/game_over_screen.gd` + `scenes/ui/game_over_screen.tscn` (CanvasLayer, `PROCESS_MODE_ALWAYS`,
  layer 20, hidden by default).
- Listens to `RunManager.run_ended` and `run_won`, shows `Zeit` / `Kills` / `Level`, the gold reward
  (`Gold: +N`), the new balance (`Bestand: N`) plus the run achievements, grants the reward and records
  the best run through `SaveManager.complete_run`, and offers `Nächster Run` plus `Zur Heimatbasis`
  (aborts the run and opens the Haven).
- Player death calls `RunManager.end_run()`; boss death calls `RunManager.end_run(true)`. Both pause the
  tree and emit the matching signal.
- `Nächster Run` → unpause, `RunManager.start_run()`, `get_tree().reload_current_scene()`. Reloading
  recreates player, spawner, HUD and `UpgradeSystem` with fresh state.
- Added to `game.tscn` as `GameOverScreen`.

## Verification

```bash
godot --headless --path . --import                                   # exit 0
godot --headless --path . --quit-after 300                           # exit 0, no ERROR lines

# Tests need a fixed frame rate so physics-frame waits finish within the 300-frame budget:
for t in test_player test_enemies test_wave_manager test_weapons test_fireball test_orbit_blades test_enemy_variety test_elites test_boss test_miniboss test_pause_menu test_ui test_game_over test_save_manager test_gold_rewards test_main_menu test_haven test_heroes test_quests test_settings test_audio test_touch_controls test_upgrade_effects game_smoke; do
  godot --headless --fixed-fps 60 --path . --quit-after 300 "res://tests/$t.tscn"
done
# all exit 0; every test prints its OK line
```

## Contract alignment (follow-up pass)

All previously documented deviations are now resolved and re-verified:

- Weapon damage scales with weapon level (`report-c.md`).
- Player `pickup_radius_mult` / `move_speed` / `armor` semantics match the contract; the XP crystal uses
  the multiplier and kills are registered by the spawner (`report-a.md`, `report-b.md`).
- `RunManager` exposes `has_pending_level_up()` / `consume_level_up()` and uses the `5 + 5×level` XP curve;
  `quick_feet` / `magnetism` pass fractions (`report-d.md`).
- `game.tscn` instances `camera_rig.tscn`.

Verification after the alignment pass: import exit 0, main scene exit 0, and all six test scenes print
their `TEST_* OK` line with exit 0.

## M1.1 run schedule (new)

- `data/waves/wave_definition.gd` (`class_name WaveDefinition`) + six `data/waves/*.tres` entries:
  00:00 weak, 02:00 stronger, 04:00 elites, 06:00 denser, 08:00 mini-boss, 10:00 boss.
- `scripts/managers/wave_manager.gd` (group `wave_manager`) sorts the schedule, exposes
  `get_wave_for_time` / `get_next_wave` / `time_until_next_wave`, and emits `wave_started(wave, index)`.
- `RunManager`: `RUN_DURATION = 600`, `run_started`, `run_won`, `victory`, `end_run(victory := false)`,
  `time_left()`.
- `enemy_spawner.gd` uses the active wave for interval / max alive / difficulty / optional enemy scene and
  keeps the old lerp as fallback when no wave manager is present. The 08:00 wave spawns the dedicated
  `skeleton_warlord` mini-boss while regular enemies continue; the 10:00 boss clears it.
- HUD gained `WaveLabel` with the next-wave countdown; `game_smoke` asserts it updates.

## M1.2 Fireball weapon (new)

- `data/weapons/weapon_definition.gd` (`class_name WeaponDefinition`) + `data/weapons/fireball.tres`.
- `FireballWeapon` is instanced in `player.tscn` as a locked child; the `fireball` upgrade card unlocks it
  on first pick and raises its level afterwards.
- Projectile explodes on impact, damages all enemies in a horizontal blast radius, applies a 3 s burn via
  the new `enemy.gd::apply_burn`, and shows a placeholder explosion sphere.
- `tests/test_fireball.tscn` verifies one explosion hits and ignites two nearby targets.
- Verified: import exit 0, main scene exit 0/no ERROR, and the full eight-test loop all print `TEST_* OK`.

## M1.3 Orbit Blades weapon (new)

- `data/weapons/orbit_blades.tres`, `scripts/weapons/orbit_blades.gd` and `scenes/weapons/orbit_blades.tscn`.
- `OrbitBlades` is instanced in `player.tscn` as a locked child; the `orbit_blades` upgrade card unlocks it
  on first pick and raises its level afterwards.
- Blades are runtime `Area3D`s orbiting the player, damage every overlapping enemy with a per-target
  cooldown; count/radius/speed scale with weapon level.
- `tests/test_orbit_blades.tscn` verifies repeated contact hits (cooldown) and level scaling to 3 blades.
- Verified: import exit 0, main scene exit 0/no ERROR, and the full nine-test loop all print `TEST_* OK`.

## M1.4 enemy variety (new)

- `data/enemies/enemy_definition.gd` + four `.tres`: Skeleton, Goblin, Zombie, Shadow Bat.
- Enemy scenes `scenes/enemies/{skeleton,goblin,zombie,shadow_bat}.tscn`; each references its definition.
- `enemy.gd` copies definition stats and turns off world collision for `behavior == &\"flyer\"`.
- Spawner loads definitions and picks weighted by `spawn_weight` once `unlock_time` has passed
  (0 / 120 / 240 / 360 s), matching the wave schedule.
- `tests/test_enemy_variety.tscn` verifies definitions, unlock pools, weighted picks, stats, chase,
  death and XP drops.
- Verified: import exit 0, main scene exit 0/no ERROR, and the full ten-test loop all print `TEST_* OK`.

## M1.5 elites (new)

- `EnemyDefinition` gained `is_elite` and `damage_reduction`; `enemy.gd` applies the armor fraction.
- Skeleton Champion spawned from `data/enemies/skeleton_champion.tres` at 04:00 (240 s), 240 HP, 30 %
  armor, 18 contact damage, 6 XP, aura/crown scene. Elite weight is tripled during elite waves.
- HUD gained `CurrentWaveLabel` bound to `wave_started`; it shows `Aktuelle Welle: …` plus a suffix for
  elite/mini-boss/boss waves. `game_smoke` asserts both current and next wave labels.
- `tests/test_elites.tscn` verifies unlock gating, armor, aura, stats and elite XP drop.
- Verified: import exit 0, main scene exit 0/no ERROR, and the full eleven-test loop all print `TEST_* OK`.

## M1.6 Forest King boss (new)

- `scripts/bosses/forest_king.gd` + `scenes/bosses/forest_king.tscn`: 2500 HP, 15 % armor, chase AI and
  a telegraph/charge/recovery state machine. Attacks: spikes, summon (three skeletons), charge, and rage
  below 40 % HP. All markers are unshaded emissive primitives and are cleared before hit effects spawn.
- `data/waves/06_boss.tres` points at the boss scene; the spawner pauses regular spawning, instances the
  boss at 10:00, exposes `get_boss()` and clears it on `boss_died`. Boss death registers its own run kill,
  reports forest-king quest progress, and calls `RunManager.end_run(true)`. Summoned skeleton deaths also
  advance skeleton kill quests.
- HUD `BossBox` shows the boss name and live HP bar, hides when the boss leaves the tree.
- Game-over screen now also listens to `run_won` and shows the title `Sieg!` with the same stats.
- `tests/test_boss.tscn` covers the spawn, HP bar, health/armor, rage, all three attack telegraphs, boss
  death and the `run_won` victory state.
- Verified: import exit 0, main scene exit 0/no ERROR, and the full twelve-test loop all print `TEST_* OK`,
  including `TEST_BOSS OK`.

## M1.7 run end: victory & statistics (new)

- `RunManager` now awards run achievements (Erster Kill, 50/150 Kills, Level 5/10, 5 Minuten überlebt,
  Waldkönig besiegt), exposes `achievement_unlocked`, and includes `achievements` in the run stats.
- The run-end screen shows time, kills, level, gold and the achievement list for both defeat and victory.
  `NextRunButton` ("Nächster Run") restarts; `HomeButton` ("Zur Heimatbasis") now aborts the run and opens
  the Haven (M2.5).
- `tests/test_game_over.tscn` covers both paths with exact values and buttons.
- Verified: import exit 0, main scene exit 0/no ERROR, and the full twelve-test loop all print `TEST_* OK`.

## M2.1 SaveManager (new)

- `scripts/managers/save_manager.gd` is the second autoload and owns `user://save.cfg` (ConfigFile schema 1).
- Stores gold, permanent upgrades, character unlocks, best run and quest progress. Mutations auto-save;
  missing/legacy fields are sanitized with defaults and the version is migrated on load.
- `best_run` uses victory first, then longer time, more kills and higher level. The game-over screen calls
  `complete_run(stats)` for both defeat and victory.
- `tests/test_save_manager.tscn` uses an isolated `user://test_save_manager.cfg`, verifies defaults,
  gold spending, upgrades, unlocks, quests, best-run selection, save/load and legacy migration, then
  restores the real save path. `test_game_over` now also isolates its save and asserts the best run.
- Verified: import exit 0, main scene exit 0/no ERROR, and the full thirteen-test loop all print `TEST_* OK`.

## M2.2 gold & rewards (new)

- `RunManager.calculate_gold_reward(won)` computes `kills * 2 + max(0, level - 1) * 5 + full_minutes * 5`,
  plus `50` on victory. `gold_changed` and the `gold` property expose a live preview during the run;
  `end_run` writes the final reward into `stats.gold`.
- HUD shows `Gold: +N`; the game-over screen shows the reward plus the new total (`Bestand: N`).
- `SaveManager.complete_run(stats)` records a better best run and credits `stats.gold` in one save, and
  returns the new balance. The game-over screen guards against duplicate result signals.
- `tests/test_gold_rewards.tscn` covers formula boundaries, preview refresh, reward credit, best-run
  updates and persistence. `test_game_over` now asserts the reward and total labels.
- Verified: import exit 0, main scene exit 0/no ERROR, and the full fourteen-test loop all print `TEST_* OK`.

## M2.3 main menu (new)

- `scenes/main_menu/main_menu.tscn` + `scripts/ui/main_menu.gd` are the project start scene. It shows the
  saved gold balance and best-run level from `SaveManager`; „Spielen“ changes to `game.tscn`, „Upgrades“
  opens the Haven/Heroes/Quests/Settings screens.
- `scripts/game/game.gd` starts a fresh run in `_ready` and applies purchased Haven upgrades; `RunManager`
  no longer starts a run on boot, so idling in the menu does not advance a hidden run.
- `tests/test_main_menu.tscn` isolates its save, seeds gold and a best run, and checks the start scene,
  labels, all meta button connections and hint. Main scene is now the menu;
  `game_smoke` still loads `game.tscn` explicitly.
- Verified: import exit 0, main scene exit 0/no ERROR, and the full fifteen-test loop all print `TEST_* OK`.

## M2.4 pause menu (new)

- `scenes/ui/pause_menu.tscn` + `scripts/ui/pause_menu.gd` (CanvasLayer, `PROCESS_MODE_ALWAYS`, layer
  15, hidden) is instanced in `game.tscn`. The HUD `PauseButton` („II“) and `Esc`/`pause` toggle it.
- „Fortsetzen“ unpauses; „Neustart“ calls `RunManager.abort_run()` and reloads the scene; „Hauptmenü“
  calls `abort_run()` and switches to the main menu. Opening releases the touch joystick and is refused
  while another overlay (level-up/game-over) already pauses the tree or no run is active.
- `tests/test_pause_menu.tscn` covers the HUD button, paused state, blocked open while paused, button
  labels/connections, joystick reset and `abort_run` cleanup. `game_smoke` asserts the menu starts hidden.
- Verified: import exit 0, main menu exit 0/no ERROR, and the full sixteen-test loop all print `TEST_* OK`.

## M2.5 Haven & permanent upgrades (new)

- `scenes/haven/haven.tscn` + `scripts/ui/haven.gd` group the five permanent upgrades into buildings
  (Schmiede, Trainingsplatz, Portal, Arkane Bibliothek, Abenteurergilde). The main menu's „Upgrades“
  button and the game-over `Zur Heimatbasis` button open it; the latter aborts the finished run first.
- Definitions live in `data/haven/*.tres` (`PermanentUpgradeDefinition`); `PermanentUpgradeCatalog`
  loads them, computes costs as `50 + 25 × current level` (max 10), buys through `SaveManager`
  (`spend_gold` + `set_permanent_upgrade`) and applies purchased levels to the player at every run start.
- Upgrades: Strength +2 % damage, Vitality +5 max HP, Agility +2 % move speed, Fortune +2 % rare-drop and
  Magnetism +5 % pickup radius per level.
- `tests/test_haven.tscn` isolates its save, checks the five buildings/labels, buys Strength twice and each
  other upgrade once (gold 1000→675), verifies the cost curve and save/load, then starts `game.tscn` and
  asserts the applied player stats. `test_main_menu` and `test_game_over` check the Haven entry points.
- Verified: import exit 0, main scene exit 0/no ERROR, and the full seventeen-test loop all print `TEST_* OK`.

## M2.6 Characters & unlocks (new)

- `data/characters/character_definition.gd` (`CharacterDefinition`) + four `.tres` definitions: Mage,
  Knight, Rogue and Druid with start weapon, stat modifiers, unlock rule and UI metadata.
- `scripts/progression/character_catalog.gd` loads/sorts definitions, persists the selection, evaluates
  unlocks from lifetime stats and applies the selected character's stats at run start. Missing, locked or
  non-playable selections fall back to the Mage.
- `SaveManager` schema gained `selected_character`, `total_kills`, `highest_level` and `boss_victories`.
  `complete_run` now accumulates lifetime kills, highest level and boss victories alongside gold/best run;
  old saves seed those values from the best run when the keys are absent.
- The Mage is the only playable character in 0.1: +20 % damage, −10 % max HP. Knight (Mage Lv15), Rogue
  (500 lifetime kills) and Druid (Forest King victory) become unlocked but show „Startwaffe folgt“ until
  their weapons are implemented. `Player` gained `healing_mult` (used by `heal`) and `critical_chance`.
- `scenes/heroes/heroes.tscn` + `scripts/ui/heroes.gd` show one card per character with stats, weapon,
  lock reason/status and a select button. The main menu's „Helden“ button is now enabled. The game-over
  screen refreshes unlocks after `complete_run`.
- `tests/test_heroes.tscn` verifies the four definitions, default locks, unlocking through a simulated
  run, the non-playable weapon state and Mage run-start stats. `test_haven` expectations now include the
  Mage modifiers (95 HP, 1.24 damage after Vitality/Strength). `test_save_manager` covers the new schema
  and lifetime counters; `test_main_menu` expects the Heroes button to be enabled.
- Verified: import exit 0, main scene exit 0/no ERROR, and the full **twenty-one**-test loop all print
  `TEST_* OK`, including `TEST_HEROES OK characters=4 selected=mage unlocks=3`.

## M3 quests (new)

- `data/quests/quest_definition.gd` (`QuestDefinition`) + seven `.tres` definitions implement the
  four-stage Forest main quest and three 0.1 challenges (100 kills, level 10, five minutes).
- `QuestManager` is an autoload after `SaveManager`: it tracks the active main stage, accepts kills,
  crystals, boss defeats, level and survival updates, persists progress in the `SaveManager` `quests`
  dictionary, credits rewards immediately and emits `crystals_requested` when the crystal stage begins.
  Progress writes are batched and flushed on completion/run end/abort.
- `RunManager.abort_run()` emits the new `run_aborted` signal; `SaveManager.set_quest_progress` gained an
  optional `save` flag for batching.
- `CursedCrystal` pickups and `CursedCrystalSpawner` place three purple crystals around the player.
  `EnemySpawner` reports enemy and boss ids to `QuestManager`; the Forest King completes the main quest
  and unlocks the Forgotten Mine.
- `scenes/quests/quests.tscn` shows the main chain and challenges; the main menu's „Quests“ button opens
  it. The HUD gained a `QuestLabel` tracker.
- `tests/test_quests.tscn` covers definitions/order, all stages, rewards, crystal pickup/spawning,
  persistence, UI, HUD, main-menu wiring and abort handling. `test_main_menu` and `game_smoke` were
  updated; `game_smoke` now isolates its save.
- Verified: import exit 0, main scene exit 0/no ERROR, and the full **twenty-one**-test loop all print
  `TEST_* OK`, including `TEST_QUESTS OK quests=7 completed=7 gold=240 mine=true`.

## Skeleton Warlord mini-boss (new)

- The 08:00 wave now spawns the dedicated `skeleton_warlord` (`700` base HP, 25 % armor, 30 XP,
  `spawn_weight = 0.0`) at `player + (0, 0, -10)` while regular enemies continue spawning.
- `enemy.gd` exposes `display_name` and `health_changed(current, maximum)`, so the HUD `BossBox` tracks the
  mini-boss; the spawner clears it when the 10:00 Forest King wave starts.
- `tests/test_miniboss.tscn` covers timing, groups, scaled health, pool exclusion, HUD binding, continued
  regular spawns and death cleanup.

## Persistent achievements (new)

- `SaveManager` now stores a unique `unlocked_achievements` string list with
  `get_unlocked_achievements()`, `is_achievement_unlocked()` and `unlock_achievement()`.
- `complete_run()` merges the run's `achievements` into the persistent list and still saves once, so the
  game-over flow persists defeat and victory achievements without extra writes.
- `test_save_manager` covers defaults, manual unlock, deduplication, schema migration and reload;
  `test_game_over` verifies the defeat/victory achievements survive into the save. The full twenty-three-test
  loop remains the verification command.

## Placeholder audio pass (new)

- `AudioManager` is an autoload after `QuestManager`: 16-player SFX pool, 45 ms per-id cooldown, 11
  placeholder tracks plus looping menu/combat music on a `Music` bus,
  generated WAVs in `assets/audio/sfx/`.
- Hooks cover player damage/dash, enemy hit/death, XP and cursed crystals, level-up, quest completion,
  Skeleton Warlord/Forest King death, victory and defeat. `forest_enter` is intentionally silent.
- `--headless` runs simulate resolution/cooldowns/last-id instead of starting Dummy-audio playback, so
  tests stay deterministic and free of audio leaks.
- `tests/test_audio.tscn` covers the library, cooldown, mute, gameplay hooks, signal hooks and the
  `Master` hard limiter (`-1 dB` ceiling, `0.12 s` release).
- Verified with the full **twenty-three**-test loop (`TEST_AUDIO sounds=11 music=2`), import and main-scene
  smoke.

## Settings screen (new)

- `scenes/settings/settings.tscn` + `scripts/ui/settings.gd` expose master/music/SFX volume sliders, percentage
  labels, mute and autosave; all meta-menu buttons are now enabled.
- `SaveManager` persists `master_volume`, `sfx_volume`, `music_volume` and `audio_muted` and emits
  `audio_settings_changed`; missing keys migrate to `1.0 / 1.0 / 0.7 / false`.
- `AudioManager` uses runtime `SFX`/`Music` buses, applies saved values on startup/load/change, and supports
  `set_master_volume`/`set_music_volume`/`set_sfx_volume`/`apply_saved_settings`.
- `tests/test_settings.tscn` covers defaults, live apply, labels and persistence.

## Mobile polish (new)

- Project stretch aspect is `expand`; anchored UI fills wide phone displays without letterboxing.
- Touch joystick centers are clamped to the visible screen, drags normalize to unit output, and
  right-half touches never steal the joystick.
- `scripts/ui/safe_area.gd` converts Android/iOS safe areas into viewport insets; the HUD shifts its top
  labels/buttons inward and the XP bar/level upward. Desktop/tests get zero insets.
- `tests/test_touch_controls.tscn` covers edge clamping, drag/release and synthetic safe-area math.
- Full suite is now **twenty-three** tests (23), including `TEST_TOUCH_CONTROLS OK`.

## Open issues

- Persistent achievements have no dedicated meta screen yet; data/API are ready for a future UI.
- Placeholder menu/combat music and the technical limiter are in; subjective final mixing, real assets and device playtesting remain.
- Knight, Rogue and Druid can be unlocked but their start weapons are later content (shown as „Startwaffe
  folgt“).
- Nothing is committed yet.
