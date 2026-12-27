# Report D — HUD, Level-Up Screen, Upgrade System

## Files

- `scripts/managers/run_manager.gd` (autoload `RunManager`)
- `scripts/managers/save_manager.gd` (autoload `SaveManager`)
- `scripts/progression/upgrade_system.gd`
- `data/upgrades/upgrade_definition.gd` (`class_name UpgradeDefinition`)
- `data/upgrades/{magic_bolt,fireball,orbit_blades,arcane_power,swift_hands,vitality,quick_feet,magnetism}.tres`
- `scripts/ui/main_menu.gd` + `scenes/main_menu/main_menu.tscn` (M2.3)
- `data/haven/permanent_upgrade_definition.gd`, `data/haven/*.tres`, `scripts/progression/permanent_upgrade_catalog.gd`, `scripts/ui/haven.gd` + `scenes/haven/haven.tscn` (M2.5)
- `scripts/ui/hud.gd` + `scenes/ui/hud.tscn`
- `scripts/ui/pause_menu.gd` + `scenes/ui/pause_menu.tscn` (M2.4)
- `scripts/ui/level_up_screen.gd` + `scenes/ui/level_up_screen.tscn`
- `scripts/ui/game_over_screen.gd` + `scenes/ui/game_over_screen.tscn`
- `tests/test_ui.gd` + `tests/test_ui.tscn`
- `tests/test_pause_menu.gd` + `tests/test_pause_menu.tscn` (M2.4)
- `tests/test_game_over.gd` + `tests/test_game_over.tscn`
- `tests/test_save_manager.gd` + `tests/test_save_manager.tscn`
- `tests/test_gold_rewards.gd` + `tests/test_gold_rewards.tscn`
- `tests/test_main_menu.gd` + `tests/test_main_menu.tscn` (M2.3)
- `tests/test_haven.gd` + `tests/test_haven.tscn` (M2.5)
- `tests/test_settings.gd` + `tests/test_settings.tscn`

## What was built

- `RunManager`: XP/level/kills/gold/elapsed state, signals, `start_run`, `end_run`, `add_xp`,
  `register_kill`, `xp_for_level`, queued level-ups that pause the tree, plus per-run achievements.
  Gold is a run reward from `calculate_gold_reward()` (`2 × kills + 5 × (level − 1) + 5 × minutes`,
  `+50` on victory), previewed live via `gold_changed` and finalized in `end_run`.
- `UpgradeSystem`: loads all `.tres` from `data/upgrades/`, tracks taken counts, caps at `max_level`,
  `get_offers(3)` (random, no duplicates, skips maxed), `apply()` routes effects to player/pivot defensively.
  The `fireball` entry unlocks `FireballWeapon` on the first pick and upgrades it afterwards (M1.2);
  `orbit_blades` does the same for `OrbitBlades` (M1.3).
- HUD: HP bar, MM:SS timer, current wave + next-wave countdown, kill counter, run-gold preview
  (`Gold: +N`), XP bar + level, connects `RunManager` signals and binds the player defensively (retries
  via `_process`). `CurrentWaveLabel` binds to the `wave_manager` group and appends `— Elite!` /
  `— Mini-Boss!` / `— Boss!` for special waves. `BossBox` binds to the first node in group `boss`, shows
  its name and live HP and hides on removal; this covers the 08:00 Skeleton Warlord and the final boss. Top-right `PauseButton` („II“) opens the pause menu.
- Pause menu (M2.4): pause-safe CanvasLayer (layer 15, `PROCESS_MODE_ALWAYS`), hidden by default. Opens
  from the HUD button or `Esc`/`pause`; refuses while another overlay already pauses the tree or no run
  is active. Releases the touch joystick, offers „Fortsetzen“, „Neustart“ and „Hauptmenü“. Restart and
  main-menu call `RunManager.abort_run()` (no result signal, reward or best-run update).
- Level-up screen: pause-safe CanvasLayer (`PROCESS_MODE_ALWAYS`), dim + panel + three offer buttons,
  applies selection, resolves the level-up and re-shows for queued levels.
- Game-over screen: pause-safe CanvasLayer; listens to `RunManager.run_ended` and `run_won`, shows
  time/kills/level, the gold reward (`Gold: +N`), the new total (`Bestand: N`) and the achieved run titles
  (Erster Kill, 50/150 Kills, Level 5/10, 5 Minuten überlebt, Waldkönig besiegt). Loss title "Du bist
  gefallen", victory title "Sieg!". Calls `SaveManager.complete_run(stats)` once per run, which records
  the best run and credits the reward. `Nächster Run` restarts; `Zur Heimatbasis` calls
  `RunManager.abort_run()` and opens the Haven.
- `SaveManager` (M2.1/M2.2): versioned `user://save.cfg` (ConfigFile schema 1) for gold, permanent
  upgrades, character unlocks, best run and quest progress. Missing/legacy fields are filled from defaults
  and migrated on load; mutations auto-save. `complete_run` records the best run and adds the run reward in
  one save; best run prefers victory, then longer time, more kills and higher level. `save_path` is
  replaceable for isolated tests.
- Main menu (M2.3/M2.5/M2.6/M3): `scenes/main_menu/main_menu.tscn` is the project start scene. It reads
  the saved gold and best-run level, starts `game.tscn` via „Spielen“, and opens the Haven („Upgrades“),
  character select („Helden“), quest overview („Quests“) and audio settings („Einstellungen“).
  `game.tscn` starts the run on scene load, starts quest tracking and applies the selected character plus
  purchased Haven upgrades; `RunManager` no longer auto-starts on boot.
- Haven (M2.5): `scenes/haven/haven.tscn` groups the five permanent upgrades into buildings (Schmiede,
  Trainingsplatz, Portal, Arkane Bibliothek, Abenteurergilde). Definitions live in `data/haven/*.tres`
  (`PermanentUpgradeDefinition`); `PermanentUpgradeCatalog` computes the next cost as
  `50 + 25 × current level` (max level 10), spends via `SaveManager.spend_gold()` and stores the new level
  via `set_permanent_upgrade()`. Each run start applies all purchased levels to the player
  (`game.gd`). The Haven shows the current gold, level and price and reports purchases.

## Commands and status

```bash
godot --headless --path . --import                                   # exit 0
godot --headless --fixed-fps 60 --path . --quit-after 300 res://tests/test_ui.tscn
# TEST_UI handled=3 paused=false  TEST_UI OK                        # exit 0
godot --headless --fixed-fps 60 --path . --quit-after 300 res://tests/test_game_over.tscn
# TEST_GAME_OVER defeat title='Du bist gefallen' achievements='Erfolge: Erster Kill'
# TEST_GAME_OVER victory title='Sieg!' achievements='Erfolge: Erster Kill, 50 Kills, 5 Minuten überlebt, Waldkönig besiegt'
# TEST_GAME_OVER OK                                                # exit 0
godot --headless --fixed-fps 60 --path . --quit-after 300 res://tests/test_save_manager.tscn
# TEST_SAVE_MANAGER saved gold=100 strength=2 best_time=60.0
# TEST_SAVE_MANAGER OK                                             # exit 0
godot --headless --fixed-fps 60 --path . --quit-after 300 res://tests/test_gold_rewards.tscn
# TEST_GOLD_REWARDS total=193 best_time=100.0
# TEST_GOLD_REWARDS OK                                             # exit 0
godot --headless --fixed-fps 60 --path . --quit-after 300 res://tests/test_main_menu.tscn
# TEST_MAIN_MENU OK gold=123 best_level=7                           # exit 0
godot --headless --fixed-fps 60 --path . --quit-after 300 res://tests/test_pause_menu.tscn
# TEST_PAUSE_MENU OK paused=true                                    # exit 0
godot --headless --fixed-fps 60 --path . --quit-after 300 res://tests/test_haven.tscn
# TEST_HAVEN OK upgrades=5 gold=675 strength=2                      # exit 0
godot --headless --fixed-fps 60 --path . --quit-after 300 res://tests/test_heroes.tscn
# TEST_HEROES OK characters=4 selected=mage unlocks=3               # exit 0
godot --headless --fixed-fps 60 --path . --quit-after 300 res://tests/test_quests.tscn
# TEST_QUESTS OK quests=7 completed=7 gold=240 mine=true            # exit 0
godot --headless --fixed-fps 60 --path . --quit-after 300 res://tests/test_settings.tscn
# TEST_SETTINGS OK master=35 sfx=60 muted=true                      # exit 0
```

The UI test triggers `add_xp(50)` (3 queued levels with the 5+5×level curve), auto-selects a card each
time, and confirms the tree is unpaused after the queue drains. The game-over test checks both the
defeat and victory paths, exact stat labels (including reward and balance), achievements, the two buttons
and the persisted best run. The save test isolates itself with `user://test_save_manager.cfg` and verifies
defaults, gold, permanent upgrades, unlocks, quests, best-run selection, persistence and legacy migration.
The gold test isolates `user://test_gold_rewards.cfg` and verifies formula boundaries, preview updates,
reward credit, best-run updates and save/load. The main-menu test isolates its save, seeds gold and a
best run, then checks the project start scene, displayed values, Heroes/Quests/Upgrades/Settings wiring
and the save hint.
The pause-menu test opens via the HUD button and `toggle()`, checks the paused state, joystick reset,
blocked opening while another overlay pauses, button labels/connections and `abort_run` cleanup.
The Haven test isolates its save, buys five upgrades (including two Strength levels), checks the cost
curve, persistence and the stats applied when a fresh `game.tscn` starts.

## M2.6 character integration (new)

- `SaveManager` gained `selected_character`, `total_kills`, `highest_level` and `boss_victories`; the
  sanitizer fills missing legacy keys from the best run. `complete_run` accumulates lifetime kills,
  highest level and boss victories, and still records the best run and credits gold in the same save.
- The main menu's „Helden“ button is enabled and opens `scenes/heroes/heroes.tscn`; the game-over screen
  calls `CharacterCatalog.refresh_unlocks()` after `complete_run`.
- The Haven test now expects the Mage's modifiers before permanent upgrades: 90 HP base, 1.2 damage,
  becoming 95 HP and 1.24 damage after Vitality/Strength.
- `tests/test_save_manager.tscn` covers the new defaults, selection persistence, lifetime counters and
  legacy fallback; `tests/test_heroes.tscn` covers the Heroes UI, unlock conditions and Mage run start.

## M3 quest integration (new)

- `QuestManager` is registered in `project.godot` after `SaveManager`. It loads `data/quests/*.tres`,
  tracks only after `start_run()`, stores progress in the existing `SaveManager` `quests` dictionary and
  credits rewards through `SaveManager.add_gold()`.
- `SaveManager.set_quest_progress(id, value, save := true)` now supports batched updates; `QuestManager`
  batches progress and flushes on completion, reward save, stop, run end and abort.
- `RunManager.abort_run()` emits `run_aborted` when a run was active so quest tracking stops cleanly.
- `game.gd` starts quest tracking after `RunManager.start_run()` and before character/Haven stats.
- `scenes/quests/quests.tscn` and the HUD `QuestLabel` expose progress; the main menu's „Quests“ button is
  enabled. `EnemySpawner` reports kills and the Forest King to `QuestManager`; cursed crystals spawn from
  `QuestSpawner` and advance the crystal stage.
- `tests/test_quests.tscn` covers quest data, progression, rewards, pickups, persistence and UI;
  `test_main_menu` expects the Quests button; `game_smoke` now isolates its save and checks the tracker.

## Contract alignment

All previously noted deviations are resolved:

- `RunManager` now exposes the contract API `has_pending_level_up()` and `consume_level_up()`; the level-up
  screen and test call `consume_level_up()`. Internal `pending_level_ups` bookkeeping remains private.
- `xp_for_level(level)` returns `5.0 + 5.0 * level`.
- `quick_feet` passes `0.08` (fraction) and `magnetism` passes `0.25` (fraction) to the player.

## Persistent achievements

- `SaveManager` owns `unlocked_achievements` with unique-title sanitization plus
  `get_unlocked_achievements()`, `is_achievement_unlocked()` and `unlock_achievement()`.
- `complete_run(stats)` merges `stats.achievements` into the persistent list with the existing single
  save at run end; aborted runs keep achievements run-scoped.
- `tests/test_save_manager.tscn` and `tests/test_game_over.tscn` cover deduplication, persistence and
  legacy defaults.

## Skeleton Warlord mini-boss

- The 08:00 wave now spawns the dedicated `skeleton_warlord` scene instead of pulling from the regular
  enemy pool. Regular enemies continue spawning during the wave.
- `enemy.gd` gained `display_name` and `health_changed`; the existing HUD `BossBox` therefore binds to and
  updates for both the mini-boss and the final Forest King.
- The mini-boss is cleared when the final boss wave starts, so only one boss bar is active.
- `tests/test_miniboss.tscn` covers spawn, HUD binding, regular spawns, pool exclusion and death cleanup.

## Placeholder audio

- `AudioManager` sits after `QuestManager` and provides pooled SFX with cooldowns. It reacts to
  `RunManager.leveled_up`/`run_won`/`run_ended`/`run_started` and `QuestManager.quest_completed`, and the
  gameplay scripts call the shared player/enemy/pickup/boss ids.
- Headless runs simulate playback bookkeeping to keep tests deterministic without Dummy-audio leaks.
- `tests/test_audio.tscn` covers the sound library, cooldowns, mute and all hook paths.

## Settings screen

- `scenes/settings/settings.tscn` + `scripts/ui/settings.gd` provide master/music/SFX sliders, percentage
  labels, mute, autosave debounce, live application through `AudioManager`, and a back button.
- `SaveManager` persists `master_volume`, `sfx_volume`, `music_volume` and `audio_muted`, emits
  `audio_settings_changed`, and migrates missing values to `1.0 / 1.0 / 0.7 / false`.
- HUD rows use `SafeArea` insets on mobile so notches do not cover labels or the pause button.
- `AudioManager` uses runtime `SFX`/`Music` buses and looping menu/combat tracks, exposes volume
  getters/setters and `apply_saved_settings()`, re-applies settings on load/change, and installs a
  `Master` hard limiter (`-1 dB`, `0.12 s` release) against SFX clipping.
- `tests/test_settings.tscn` covers defaults, live changes, labels, persistence and reload.

## Open issues

- Persistent achievements are not shown in a dedicated meta UI yet.
- Placeholder menu/combat music and the technical limiter are in; subjective final mixing and real assets are still open.
- Nothing is committed yet.
