# Project Survivor — Shared Contracts

Four agents work in parallel on separate file sets. **This file is the contract.** Do not change an API
here without updating this file first; other agents code against it.

Engine: Godot 4.7.2, GDScript, mobile renderer. Project root: `res://`.

## Parallel work rules

1. **Only touch the files in your own "Owned files" list.** Never edit `project.godot`, `docs/`, `tests/game_smoke.tscn`, or files owned by another agent.
2. Everyone validates their own work with:
   ```bash
   godot --headless --path . --import
   godot --headless --path . --quit-after 300 res://tests/test_<area>.tscn
   ```
   The second command must run 300 frames with **no ERROR lines** (warnings are acceptable, but report them).
3. No `git commit`, no `git push`, no downloads, no external assets. Godot primitives + StandardMaterial3D only.
4. When done, write `docs/agents/report-<letter>.md` (what you built, commands run, exit status, open issues, simplifications).
5. If something in the contract is impossible, implement the smallest compatible workaround and document it in your report — do not silently deviate.

## Global identifiers

- Collision layers: **1** world, **2** player, **3** enemies, **4** player_projectiles, **5** pickups, **6** reserved_ground (nothing collides
  with it, but nothing is placed there either).
- Groups: `player`, `enemies`, `pickups`, `game`.
- Project main scene is `scenes/main_menu/main_menu.tscn`; `scenes/game/game.tscn` stays directly runnable and starts its own run.
- Movement plane is XZ, camera looks down at -50°. Units are meters.
- UI strings are German; code identifiers are English. Code has no comments (see `CLAUDE.md`).

## Engine notes

- Definitions are listed with `ResourceLoader.list_directory()`, because exported builds remap `.tres` files and a plain directory listing misses them.
- Definitions name scenes with scripts of creatures by path (`EnemyDefinition.scene_path`, `TroopDefinition.scene_path`), not as `PackedScene`. Their
  scripts need each other in a circle, so the engine reports leaked resources at exit, which fails the export and some tests.
- Flyers drop world layer 1 from their collision mask, so they pass over trees and only collide with the player.
- `DisplayServer.is_touchscreen_available()` is always true here, because the project emulates touch from the mouse. Mobile detection uses `OS.has_feature()` instead.
- The Forest King ignores the difficulty passed to `setup()` and uses fixed balance values.
- `joystick_input` and `joystick_output` are in screen space, so down is positive.

## Shared helpers

Use these instead of writing the same logic again:

- `ResourceDirectory.load_of_type(directory, type)`: all `.tres` definitions of one type, sorted by file name.
- `EnemyTargeting`: `is_alive(target)`, `get_living_enemies(tree)`, `find_nearest(origin, max_distance)`.
- `EnemyCrowd`: `get_positions(tree)`, all enemy positions, collected once per physics frame.
- `AutoWeapon`: base class of the three weapons (level, player multipliers, aiming, projectile fan).
- `CardBuilder`: styled cards, labels and buttons for the menu screens.
- `TimeFormat.minutes_and_seconds(total_seconds)`: `MM:SS` text.
- `scripts/bosses/boss_telegraphs.gd`: attack markers, spikes and rage ring of all bosses.

## Autoload: `RunManager` (`res://scripts/managers/run_manager.gd`, owned by Agent D)

```gdscript
signal xp_changed(current: float, needed: float)
signal level_changed(level: int)
signal elapsed_changed(seconds: float)
signal kills_changed(kills: int)
signal gold_changed(gold: int)
signal leveled_up(new_level: int)
signal boss_reward_opened          # free upgrade pick after the mini-boss
signal run_started
signal run_ended(stats: Dictionary)   # {time, kills, level, gold, victory, achievements}
signal run_won(stats: Dictionary)     # same payload, emitted when end_run(true)
signal run_aborted
signal achievement_unlocked(title: String)

const RUN_DURATION: float = 600.0   # 10-minute run schedule
const GOLD_PER_KILL: int = 2
const GOLD_PER_LEVEL: int = 5         # applied to level - 1
const GOLD_PER_MINUTE: int = 5
const GOLD_VICTORY_BONUS: int = 200

var elapsed: float          # seconds since run start
var level: int              # starts at 1
var xp: float
var xp_to_next: float
var kills: int
var gold: int               # current run reward (preview until end_run)
var run_active: bool
var victory: bool
var achievements: Array[String]       # display names unlocked during the current run

func start_run() -> void              # resets stats and achievements
func end_run(victory: bool = false) -> void
func abort_run() -> void              # clears run state + unpauses, no result signals/rewards
func add_xp(amount: float) -> void
func register_kill() -> void
func calculate_gold_reward(won: bool = false) -> int
func xp_for_level(lvl: int) -> float   # 5 + 5 * lvl
func has_pending_level_up() -> bool
func consume_level_up() -> void
func grant_boss_reward() -> void        # queues one free upgrade pick, called when the mini-boss dies
func time_left() -> float              # max(0, RUN_DURATION - elapsed)
```

The game scene calls `start_run()` in `game.gd::_ready()`; the autoload no longer starts a run on boot.
The main menu only switches scenes, and tests call `start_run()` explicitly. The pause menu calls
`abort_run()` before restarting or returning to the menu: it clears run state and unpauses without
emitting `run_ended`/`run_won`, awarding gold or updating a best run. When a run was active, `abort_run()`
emits `run_aborted` so `QuestManager` can flush and stop tracking.

`end_run` freezes the tree, adds `achievements` to the stats payload and emits `run_won` when `victory`
is true, otherwise `run_ended`. Run achievements are unlocked once per run: Erster Kill, 50 Kills,
150 Kills, Level 5, Level 10, 5 Minuten überlebt, Waldkönig besiegt. `achievement_unlocked` fires when one
is added; `start_run` clears the run list. The game-over screen passes the list to `SaveManager.complete_run`,
which persists unique titles for future meta UI; aborted runs do not persist achievements.

Gold is a run reward, not `kills`: `calculate_gold_reward()` returns
`kills * 2 + max(0, level - 1) * 5 + full_minutes * 5`, plus `200` when `won` is true. `gold` and
`gold_changed` expose a live preview during the run (no victory bonus); `end_run` recomputes the final
reward and puts it into `stats.gold`. The game-over screen grants it once through
`SaveManager.complete_run(stats)`.

`add_xp` increments `level` (possibly several times), emits `leveled_up` once per level and pauses the
scene tree (`get_tree().paused = true`). The level-up screen (Agent D) unpauses after a choice and calls
`consume_level_up()`; if `has_pending_level_up()` is still true it shows again.

## Autoload: `SaveManager` (`res://scripts/managers/save_manager.gd`, owned by Agent D)

Persists meta progression in `user://save.cfg` (ConfigFile, schema version 2). `project.godot` registers
it after `RunManager`. Missing or older fields are migrated/filled with defaults on load; `mage` is always
unlocked.

`SaveFile` (`scripts/managers/save_file.gd`) does the reading and writing, so that a crash never costs more than the last save:
- Every save is written to `save.cfg.tmp` and checked. Then the old save becomes `save.cfg.bak` and the new one takes its place.
- The last line `complete=true` marks a finished file. Only versions 0 and 1 load without it.
- A damaged save is moved to `save.cfg.damaged` and the backup is loaded. `load_game()` returns `false` if both are unusable.
- Test: `tests/test_save_safety.tscn`.

Rules for the content of a save (test: `tests/test_save_contents.tscn`):
- A save from a newer game keeps its version number and everything this version does not know: `[meta]` fields, items, and the gear of unknown heroes. This only works if a newer game stores new data in **new** `[meta]` fields and never changes the meaning of an old one.
- A field with a wrong value type falls back to its default. All other fields stay.
- `stage_spending(amount)` takes gold in memory only. The caller stores the purchase with a call that saves, so price and purchase land in the same save.

```gdscript
signal save_loaded
signal game_saved
signal audio_settings_changed
signal equipment_item_added(item: EquipmentItem)

const SAVE_VERSION: int = 2
const DEFAULT_SAVE_PATH := "user://save.cfg"
const META_SECTION := "meta"

var save_path: String              # tests point this at an isolated user:// file
var data: Dictionary               # version, gold, permanent_upgrades, unlocked_characters,
                                   # selected_character, total_kills, highest_level, boss_victories,
                                   # unlocked_achievements, master_volume, sfx_volume, music_volume, audio_muted,
                                   # best_run, quests

func reset_progress() -> void
func has_save_file() -> bool
func load_game() -> bool
func save_game() -> bool
func get_gold() -> int
func add_gold(amount: int) -> void
func stage_spending(amount: int) -> bool
func get_permanent_upgrade(id: StringName) -> int
func get_permanent_upgrades() -> Dictionary
func set_permanent_upgrade(id: StringName, level: int) -> void
func get_unlocked_characters() -> Array[String]
func is_character_unlocked(id: StringName) -> bool
func unlock_character(id: StringName) -> void
func get_selected_character() -> StringName
func set_selected_character(id: StringName) -> void
func get_total_kills() -> int
func get_highest_level() -> int
func get_boss_victories() -> int
func get_unlocked_achievements() -> Array[String]
func is_achievement_unlocked(title: String) -> bool
func unlock_achievement(title: String) -> bool
func get_master_volume() -> float
func get_sfx_volume() -> float
func get_music_volume() -> float
func is_audio_muted() -> bool
func is_touch_controls_on_desktop() -> bool      # default false
func set_touch_controls_on_desktop(value: bool) -> void
func set_audio_settings(master: float, sfx: float, muted: bool, music: float) -> void
func get_quest_progress(id: StringName) -> int
func get_all_quest_progress() -> Dictionary
func set_quest_progress(id: StringName, value: int) -> void
func stage_quest_progress(id: StringName, value: int) -> void   # updates data without saving
func get_best_run() -> Dictionary
func record_run(stats: Dictionary) -> void
func complete_run(stats: Dictionary) -> int   # records best run + grants stats.gold, returns new balance
```

Gold/upgrade/unlock/character/audio mutations auto-save. `set_audio_settings` clamps volumes to 0–1
and emits `audio_settings_changed`; a negative `music` leaves the music value unchanged. `AudioManager`
applies the values live. Missing audio keys migrate to `1.0 / 1.0 / 0.7 / false` (master/SFX/music/mute). `set_quest_progress` also saves;
`stage_quest_progress` batches progress in memory and the caller must call `save_game()` later. `best_run` stores
`{time, kills, level, gold, victory}`; `record_run` replaces it only when the candidate is better
(victory first, then longer time, more kills, higher level) and does not change the gold balance.
`complete_run` records a better best run, adds `stats.gold`, adds the run's kills to `total_kills`,
raises `highest_level`, increments `boss_victories` on victory, merges `stats.achievements` into the
persistent unique `unlocked_achievements` list, saves once and returns the new gold total.
The game-over screen calls `complete_run(stats)` exactly once per run for defeat and victory, then
`CharacterCatalog.refresh_unlocks()`. Tests must set `SaveManager.save_path` to a unique
`user://test_*.cfg` and clean it up so the real save is untouched.

## Autoload: `QuestManager` (`res://scripts/quests/quest_manager.gd`)

Registered after `RunManager` and `SaveManager`. Loads `data/quests/*.tres` (`QuestDefinition`) sorted by
`sort_order`. Progress is stored in the `SaveManager` `quests` dictionary. Tracking only starts through
`start_run()` (called by `game.gd`), so tests that start `RunManager` alone do not mutate quest progress.

```gdscript
signal quests_changed
signal quest_progressed(id: StringName, current: int, target: int)
signal quest_completed(id: StringName)
signal crystals_requested(count: int)

func get_definitions() -> Array[QuestDefinition]
func get_definition(id: StringName) -> QuestDefinition
func get_main_quests() -> Array[QuestDefinition]
func get_challenges() -> Array[QuestDefinition]
func get_active_main_quest() -> QuestDefinition
func get_progress(id: StringName) -> int
func is_completed(definition: QuestDefinition) -> bool
func is_active(definition: QuestDefinition) -> bool
func is_mine_unlocked() -> bool
func start_run() -> void
func stop_run() -> void
func register_kill(enemy_id: StringName) -> void
func register_crystal_collected() -> void
func register_boss_defeated(boss_id: StringName) -> void
func register_level(level: int) -> void
func register_survival(seconds: float) -> void
func get_progress_text(definition: QuestDefinition) -> String
func get_status_text(definition: QuestDefinition) -> String
func get_tracker_text() -> String
```

`QuestDefinition` fields: `id`, `title`, `description`, `category` (`main`/`side`/`challenge`), `objective`
(`enter_forest`/`kill_enemy`/`collect_crystal`/`defeat_boss`/`reach_level`/`survive_time`), `filter`,
`target`, `reward_gold`, `sort_order`, `prerequisite` (side quests: quest that must be complete first).

| Id | Category | Objective | Filter | Target | Reward |
|---|---|---|---|---|---|
| `forest_enter` | main | `enter_forest` | – | 1 | 0 |
| `forest_skeletons` | main | `kill_enemy` | `skeleton` | 100 | 25 |
| `forest_crystals` | main | `collect_crystal` | – | 3 | 25 |
| `forest_boss` | main | `defeat_boss` | `forest_king` | 1 | 100 |
| `mine_boss` | main | `defeat_boss` | `crystal_queen` | 1 | 150 |
| `ice_boss` | main | `defeat_boss` | `frost_dragon` | 1 | 200 |
| `inferno_boss` | main | `defeat_boss` | `hell_lord` | 1 | 250 |
| `swamp_boss` | side | `defeat_boss` | `hydra` | 1 | 175 |
| `desert_boss` | side | `defeat_boss` | `pharaoh` | 1 | 225 |
| `castle_boss` | side | `defeat_boss` | `vampire_count` | 1 | 300 |
| `shadow_boss` | side | `defeat_boss` | `shadow_lord` | 1 | 400 |
| `challenge_kills` | challenge | `kill_enemy` | – | 100 | 30 |
| `challenge_level` | challenge | `reach_level` | – | 10 | 30 |
| `challenge_survive` | challenge | `survive_time` | – | 300 | 30 |

Only the first incomplete main quest is active; the three challenges are always active until complete.
`start_run()` completes `forest_enter`. Kills advance the kill challenge and the active main kill quest
when the filter matches. Completing `forest_skeletons` emits `crystals_requested(remaining)`. Crystal
pickups advance `forest_crystals`; defeating `forest_king` completes `forest_boss` and unlocks the mine.
`register_level`/`register_survival` store a maximum, while kills/crystals increment. Rewards are credited
immediately with `SaveManager.add_gold()`. Progress uses `stage_quest_progress()` and is flushed on
completion, reward save, `stop_run()`, `run_ended`/`run_won` or `run_aborted`.

Cursed crystals: `scenes/quests/cursed_crystal.tscn` (Area3D, layer 5, mask 2, groups `cursed_crystals`
and `pickups`) float and fly toward the player, then call `QuestManager.register_crystal_collected()`.
`scripts/quests/cursed_crystal_spawner.gd` listens to `crystals_requested` and spawns the remaining
crystals in a 4–5.5 m ring around group `player`. Test helpers:
`spawn_crystals(count) -> int`, `get_spawned_count() -> int`, `clear_crystals()`. `game.tscn` has a
`QuestSpawner` node for it.

## Autoload: `ErrorReporter` (`res://scripts/managers/error_reporter.gd`)

Sends script errors and crashes to Sentry, tagged with map, hero and difficulty. It only starts when `sentry/options/dsn` is set
and never in headless runs, so tests send nothing. `tools/enable_crash_reports.sh` sets it in the GitHub builds from the variable `SENTRY_DSN`. No personal data, log files or screenshots are sent, but a report carries the last 100 printed lines, including those of `GameLog`.
The add-on in `addons/sentry` is Sentry for Godot 2.6.1 (MIT, github.com/getsentry/sentry-godot), cut down to Windows
and Linux x86_64, macOS and Android arm; `sentry.gdextension` lists only these. Android needs the Gradle build for it.

## Autoload: `GameLog` (`res://scripts/managers/game_log.gd`)

`write(event: String, details: Dictionary = {})` prints one line with the run time, such as
`[08:00] mini-boss spawned id=orc_brute`, and emits `line_written(line)`. Run start and end, bosses, upgrades and ultra
weapons are logged. Godot also writes these lines and every error to `user://logs/godot.log` (last 10 starts, also on phones).
Log what happened, never personal data. Call it for rare events only, not every frame.

## Autoload: `SessionWatch` (`res://scripts/managers/session_watch.gd`)

Keeps `user://open_session.txt` while the game is open in the foreground. If the file is still there at the next start, the last
session crashed, froze or was killed, for example for using too much memory: it logs this and sends it to Sentry with the last known state.
Every 30 seconds it logs a `health` line (run time, map, FPS, nodes, video memory, free memory) and saves it in that file.
A native crash can therefore appear twice in Sentry: as the crash itself and as this message.
Test: `tests/test_session_watch.tscn`.

## Autoload: `BackNavigation` (`res://scripts/managers/back_navigation.gd`)

Handles the Android back button (`quit_on_go_back` is off). It presses the last visible button of group `back_buttons`:
„Zurück“ in menus, „Schließen“ in overlays, pause or resume in a run, „Zur Heimatbasis“ on the result screen. A level-up stays open.
If no such button is visible, as in the main menu, the game closes. New screens add their back button to the group.
Test: `tests/test_back_button.tscn`.

## Autoload: `AudioManager` (`res://scripts/managers/audio_manager.gd`)

Registered after `QuestManager`. Loads 11 placeholder SFX WAVs from `assets/audio/sfx/*.wav` into a
16-player pool with a 45 ms per-id cooldown, plus menu/combat music from
`assets/audio/music/*_theme.tres`: shuffled `AudioStreamPlaylist`s of self-composed sections (combat 8 × 21 s, menu 5 × 27 s).
Rebuild them with `godot --headless --path . -s res://tools/build_music.gd`; the notes are in that file. Music uses an `AudioStreamPlayer` on a dedicated `Music` bus.

```gdscript
func play_sfx(id: StringName, volume_db: float = 0.0, pitch_variation: float = 0.0) -> bool
func reset_cooldowns() -> void
func stop_all() -> void
func set_muted(value: bool) -> void
func is_muted() -> bool
func toggle_muted() -> bool
func get_loaded_sound_ids() -> Array[StringName]
func get_sound_stream(id: StringName) -> AudioStream
func get_active_sfx_count() -> int
func get_last_played_id() -> StringName
func apply_saved_settings() -> void
func set_master_volume(value: float) -> void
func get_master_volume() -> float
func set_sfx_volume(value: float) -> void
func get_sfx_volume() -> float
func set_music_volume(value: float) -> void
func get_music_volume() -> float
func play_music(track_id: StringName) -> bool
func stop_music() -> void
func get_music_stream(id: StringName) -> AudioStream
func get_current_music() -> StringName
func is_music_playing() -> bool
func get_loaded_music_ids() -> Array[StringName]
```

| Id | Wired from |
|---|---|
| `player_hit` | Player damage |
| `enemy_hit` | Enemy base damage |
| `enemy_die` | Enemy base death |
| `dash` | Successful player dash |
| `xp_pickup` | XP crystal pickup |
| `crystal_pickup` | Cursed crystal pickup |
| `level_up` | `RunManager.leveled_up` |
| `quest_complete` | `QuestManager.quest_completed` (skips the immediate `forest_enter` completion) |
| `boss_die` | Skeleton Warlord and Forest King death |
| `victory` | `RunManager.run_won` |
| `defeat` | `RunManager.run_ended` |

All SFX players use a runtime `SFX` bus routed to Master; music uses `Music`. A `Master` hard limiter
(`ceiling_db = -1`, `release = 0.12`) guards against clipping when many sounds overlap. `apply_saved_settings()`
reads master/SFX/music volume and mute and is called at startup, on `save_loaded`, and on
`audio_settings_changed`. The menu track starts at boot, `RunManager.run_started` switches to combat, and
`run_aborted`/`run_won`/`run_ended` return to menu music. `tests/test_settings.tscn` covers the screen and
persistence; `tests/test_audio.tscn` covers tracks, cooldowns, mute and hooks. `reset_cooldowns()` runs on
`RunManager.run_started`. In `--headless` runs (`DisplayServer` name `headless`) playback is simulated:
ids/cooldowns/last-id/music state work, but no `AudioStreamPlayer` is started, avoiding Dummy-audio leaks
while keeping tests deterministic.

## Player: `res://scripts/player/player.gd` + `scenes/player/player.tscn` (Agent A)

Node: `CharacterBody3D`, group `player`, layer 2, mask 1|3.

```gdscript
signal health_changed(current: float, maximum: float)
signal died
signal dash_state_changed(ready: bool)

var health: float
var max_health: float
var joystick_input: Vector2     # -1..1, written by touch controls each frame
var damage_mult: float          # 1.0 default, additive fractions
var attack_speed_mult: float    # 1.0 default
var pickup_radius_mult: float   # 1.0 default
var rare_drop_mult: float       # 1.0 default
var healing_mult: float         # 1.0 default, multiplies heal()
var critical_chance: float      # 0.0 default, character/upgrade crit fraction
var armor: float                # 0..0.6 damage reduction fraction

func take_damage(amount: float) -> void   # applies armor, 0.5 s i-frames, ignored while dashing
func heal(amount: float) -> void          # scales amount by healing_mult
func try_dash() -> void                   # used by the dash button
func get_dash_charge() -> float           # 0 while dashing, 1 when ready; DashIndicator reads it
func apply_stat_bonus(stat: StringName, value: float) -> void
```

`apply_stat_bonus` keys and semantics (all called by the upgrade system):

| stat | effect |
|---|---|
| `max_health` | flat +HP, also heals by the same amount |
| `move_speed` | fraction, `0.08` = +8 % |
| `damage_mult` | fraction, adds to `damage_mult` |
| `attack_speed_mult` | fraction, adds to `attack_speed_mult` |
| `pickup_radius` | fraction, adds to `pickup_radius_mult` |
| `rare_drop` | fraction, adds to `rare_drop_mult`; the part above 1.0 is added to the rare-crystal chance |
| `armor` | fraction, adds to `armor`, clamp 0.6 |
| `kill_heal` | flat HP healed per kill |
| `dash_recharge` | fraction, shortens `dash_cooldown` |

An upgrade with `applies_to_run` (Soul Lantern, `xp_mult`) goes to `RunManager.apply_stat_bonus()` instead.

The player scene **must** contain a child `WeaponPivot` instancing `res://scenes/weapons/weapon_pivot.tscn`
at `position = Vector3(0, 1.2, 0)`. It calls `upgrade_weapon()` on it for the "Magic Bolt" upgrade.

Stats: `move_speed = 6.0`, `max_health = 100.0`, `dash_speed = 18.0`, `dash_duration = 0.15`,
`dash_cooldown = 1.2`. Keyboard: WASD (`move_left` etc.) / arrows (`ui_left` etc.), Space = `dash`. Touch: `joystick_input`.

## Haven: permanent upgrades (Agent D)

`data/haven/permanent_upgrade_definition.gd` (`class_name PermanentUpgradeDefinition`): `id`,
`display_name`, `description`, `building`, `building_name`, `stat`, `value_per_level`, `max_level`,
`base_cost`, `cost_step`, `sort_order`, `applies_to_run`, `single_use`. Twelve `.tres` files live in `data/haven/`:

| id | stat | per level | building | max |
|---|---|---|---|---|
| `strength` | `damage_mult` | +2 % | Schmiede | 10 |
| `vitality` | `max_health` | +5 HP | Trainingsplatz | 10 |
| `agility` | `move_speed` | +2 % | Portal | 10 |
| `fortune` | `rare_drop` | +2 % | Arkane Bibliothek | 10 |
| `magnetism` | `pickup_radius` | +5 % | Abenteurergilde | 10 |
| `haste` | `attack_speed_mult` | +2 % | Schmiede | 10 |
| `brutality` | `critical_damage_mult` | +5 % | Schmiede | 10 |
| `precision` | `critical_chance` | +1 % | Trainingsplatz | 10 |
| `greed` | `gold_mult` (run) | +5 % | Abenteurergilde | 10 |
| `wisdom` | `xp_mult` (run) | +3 % | Arkane Bibliothek | 10 |
| `second_look` | `rerolls` (run) | +1 | Arkane Bibliothek | 3 |
| `head_start` | `start_levels` (run, single use) | +1 | Kriegslager | 5 |

`scripts/progression/permanent_upgrade_catalog.gd` (`class_name PermanentUpgradeCatalog`) loads and sorts
the definitions. Cost is `base_cost + cost_step * current_level`. `buy(id)` spends gold
through `SaveManager.stage_spending()` and stores the new level via `SaveManager.set_permanent_upgrade()`,
which saves both together. `apply_to_player(player)` applies every purchased level with `apply_stat_bonus()`.
`apply_to_run()` does the same for `applies_to_run` upgrades on `RunManager.apply_stat_bonus()`; `start_run()` clears those
bonuses. A `single_use` upgrade goes back to level 0 there, so bought start levels count for one run, also an aborted one.
`RunManager.grant_start_levels()` then opens one upgrade choice per level. `use_reroll()` feeds the „Neue Karten“ button.

`scenes/haven/haven.tscn` + `scripts/ui/haven.gd` is the meta screen (`PROCESS_MODE_ALWAYS`). It shows
the gold balance, groups upgrades by building, and offers `Kaufen (N Gold)` or `Maximal`. The main menu's
„Upgrades“ button and the game-over screen's „Zur Heimatbasis“ button open it. `scripts/game/game.gd`
applies all purchased upgrades after `RunManager.start_run()`, so they affect every new run.

## Characters (M2.6)

`data/characters/character_definition.gd` (`class_name CharacterDefinition`) is the data-driven character
definition: `id`, `display_name`, `title`, `description`, `start_weapon`, `start_weapon_name`,
`health_mult`, `move_speed_mult`, `damage_mult`, `attack_speed_mult`, `armor`, `healing_mult`,
`critical_chance`, `poison_mult`, `model`, `unlock_kind` (`default`/`level`/`kills`/`boss`), `unlock_value`,
`unlock_text`, `price` and `sort_order`.

| Id | Name | Start weapon | Modifiers | Unlock |
|---|---|---|---|---|
| `mage` | Magier · Arkanist | Magic Bolt | +20 % damage, −10 % max HP | default |
| `knight` | Ritter · Wächter | Sword Slash | +25 % max HP, +10 % armor | Mage level 15 |
| `rogue` | Schurkin · Schattenklinge | Dagger Throw | +20 % move speed, +10 % crit | 500 lifetime kills |
| `druid` | Druidin · Naturhüterin | Nature Orb | +20 % healing, +25 % poison | Forest King defeated |
| `necromancer` | Totenbeschwörer · Seelenrufer | Soul Skull | −10 % max HP, `raise_dead` | 2000 lifetime kills |
| `frost_witch` | Frosthexe · Herrin des Winters | Ice Shards | −10 % max HP, +10 % attack speed, `frost_aura` | level 25 in one run |
| `berserker` | Berserker · Blutaxt | Axe Throw | +15 % max HP, `berserker_rage` | 5000 lifetime kills |

`trait_scene` is added to the player at run start, `trait_text` describes it. `RaiseDead`: 12 % of kills rise as a servant (at most 6, 15 s).
`FrostAura`: chills enemies within 3.2 m every 0.8 s. `BerserkerRage`: up to +60 % damage as health falls.
Enemies call `on_enemy_killed(place)` on the group `kill_listeners` when they die.

Reaching the goal only reveals a hero. It is playable once bought: Knight 500, Rogue 1000, Druid 1500, Necromancer 2000, Frost Witch 2500, Berserker 3000 gold (`price`).
Heroes owned before this rule stay owned. `start_weapon` is an upgrade id: `game.gd` calls `UpgradeSystem.grant(start_weapon)`, so the
weapon starts at level 1 and all other weapons stay locked until picked. `model` replaces the mesh of the player's `Body`.

`scripts/progression/character_catalog.gd` (`class_name CharacterCatalog`) loads and sorts
`data/characters/*.tres`. `get_selected_definition()` falls back to the Mage when the saved character is
missing or locked. `select(id)` persists through `SaveManager.set_selected_character()`.
`is_revealed()` evaluates lifetime stats, `buy()` spends the gold and stores the hero in `unlocked_characters`, `is_owned()` reads it. `apply_to_player(player)`
multiplies the player's base stats, sets `health` to the new max and emits `health_changed`.

`scenes/heroes/heroes.tscn` + `scripts/ui/heroes.gd` (`PROCESS_MODE_ALWAYS`) shows one card per character,
its stats and start weapon. A hero whose goal is open shows only „???“ and the goal. The main menu's „Helden“ button opens it.
`scripts/game/game.gd` applies the selected character **before** the Haven upgrades, so the Mage starts at
90 HP and the permanent Vitality bonus adds on top.

## Creature models

Every creature is one mesh with one surface and one material, so it costs one draw call plus its shadow. How they are built: "Sculpted models".

- Models stand on `y = 0` and look along `+Z`. Vertex alpha 0 makes a part glow. `UV2` holds the swing amplitude and
  pivot height of a limb, `UV.x` marks parts that bob with each step, `UV.y` is the flap amplitude of a wing.
- `Body` of the player, every enemy and the Forest King is a `CreatureBody` (`scripts/visuals/creature_body.gd`): `start_flash()`, `stop_flash()`,
  `is_flashing()`, `walk(distance)` and `stand_still(delta)`. It sets the shader's instance parameters, so the material is never duplicated.
  `stride_radians_per_meter` sets the step length; larger creatures use smaller values.
- `AttackMotion` (`scripts/visuals/attack_motion.gd`, a child of every boss) winds `body` up during `attack_telegraphed`, starts the blow 0.12 s before the end so
  that it lands on `attack_started`, holds it (a charge for `charge_duration`) and returns to rest. It only sets the instance parameters `strike` (-1 wound up, 0 rest,
  1 struck) and `strike_kind` (`BLOW` spikes, shards, nova; `CHARGE`; `CAST` summon, rain, rage) and `extra_cull_margin`. Damage and timing stay in `boss.gd`.
  A recipe allows it with `get_strikes()`: poses in degrees per part, mirrored to the right side, see `tools/sculpt/strike_recipe.gd`.

### Sculpted models (heroes, gear, pets, projectiles, creatures of the finished maps)

The detailed look comes from sculpted models: rounded shapes with a baked colour picture and a baked relief picture.
How to give a whole map this look: `docs/MAP_LOOK_GUIDE.md`. `tools/capture/look.sh` wraps all build, bake and picture commands.

- A recipe (`tools/sculpt/subjects/<name>.gd`, `gear/<hero>_gear.gd` or `sheets/projectiles.gd`) describes a body as `Sculpture` pieces
  (`egg`, `limb`, `path`, `block`, `boulder`, `spar`, `hoop`, `blade`, `skirt`), each with a surface (skin, metal, cloth, fur …) and a colour. Shared parts:
  `tools/sculpt/parts/hero_recipe.gd`, `canine_recipe.gd`, `armored_knight.gd`, `demon.gd`, `wraith.gd`, `spider.gd`, `golem.gd`, `yeti.gd`, `mineral.gd`, `rift_rim.gd`, `broken_column.gd`, `tools/sculpt/gear/gear_recipe.gd`, `robed_gear.gd`.
- **Build in three steps**, `<names>` separated by spaces:
  1. `godot --headless --path . -s res://tools/build_sculptures.gd -- <names>` writes the mesh with its joints.
  2. `godot --path . --rendering-method forward_plus res://tools/sculpt/bake_sculptures.tscn -- [draft] <names>` needs a renderer and writes
     `<name>_color.webp` (alpha = metal) and `<name>_form.webp` (object normal, alpha = glow) to `res://out/`. Copy them to
     `assets/models/sculpted/`; import them as VRAM compressed with mipmaps, without alpha border fix.
  3. `… build_sculptures.gd -- dress <names>` writes the material and puts it on the mesh. Commit recipe, `.res`, `.tres`, `.webp`, `.import`.
- **Budgets:** hero 1850 triangles, gear 1900, pet 1200, common enemy 1000 to 1500, map boss 3300, projectile 350. Pictures: 512² for heroes, gear
  and the shared projectile sheet, less for enemies and pets. Every creature stays one draw call plus its shadow. `tests/test_sculpted_models.tscn` checks this.
- **Vertex data:** `UV.x` = step bob + 8 × packed depth of the joint, `UV.y` = flap, `UV2` = swing and joint height, `CUSTOM0` = picture
  coordinates, knee bend, knee height. `CUSTOM0.w = -1` marks headwear.
  Bosses only: `CUSTOM1` and `CUSTOM2` = share of the eight `Sculpture.Part`s (forearms, arms, wings, jaw, upper body), written by `dress`, read by the shaders
  `creature_boss` and `creature_boss_spirit` (`strike_pose.gdshaderinc`). Ordinary creatures keep `creature_sculpted` without these channels.
- **Headwear:** pieces in the group `Sculpture.HEADWEAR` vanish while a helmet item is worn (`bare_head`, set by `CreatureBody.wear()`), so the
  helmet of the gear replaces the own one. Only build something there that every gear helmet really replaces.
- **New creature:** write the recipe with feet on `y = 0` and the face to `+Z`, build it, leave `material_override` of `Body` empty and add it to the test.
  Collision sizes never follow the model: the test demands that a body touches the hero only where contact damage starts, and that no shot passes through it.
- **Light on the hero:** the global shader parameter `hero_position` (set by the camera rig) lights ground and plants around the hero. Hero and gear
  materials get a brighter key and a rim light from `HERO_LOOK` in `tools/sculpt/sculpt_files.gd`.
- **Hit flash:** all creature shaders share `hit_flash.gdshaderinc`: a red-orange tint that fades within 0.08 s.
- **Projectiles, XP crystals, health orbs** share one picture. A material differs only in `tint`, `light` and `edge_glow`.
- **Danger zones** use `danger.tres` (instance parameters `color`, `half_size`, `progress`, `is_round`): the fill reaches the edge when the blow lands. The size on screen is the size of the hit.
  `danger_around.tres` is the same zone for the blast of a standing object: inside `DangerCircle.object_size` (metres, zero = none) it stays almost clear.
  Behind obstacles `danger_behind.gdshader` keeps them visible: obstacle shaders write stencil 1, creature shaders 0. Markers of bosses join the group
  `danger_zones` with the meta value `light_radius`, so the darkness of the Shadow Realm never hides them.
- **Health bars** of enemies appear with the first damage (`health_bar.tres`, instance parameter `share`).
- **Recipe extras:** `get_look()` returns material values of the body, `get_shader()` another shader (`creature_spirit`, `scenery_sculpted`).
- **Auras** of elites, minibosses and an enraged boss are rune rings (`aura_elite.tres`, `aura_miniboss.tres`, `aura_rage.tres`). They only mark, they never hurt.
- **View on the hero:** foliage, `stonework` and `scenery_sculpted` include `clear_view.gdshaderinc` and turn see-through between camera and hero. Collision stays.
- **Stonework:** `tools/build_stonework.gd` builds walls, the obelisk, the spike trap, `castle_floor_*`, `shadow_floor_*`, `mine_floor_*`, `ice_floor_*`, `swamp_floor_*`, `desert_floor_*`, `inferno_floor_*`, the stone bridge and the lava bank with `stone_builder.gd`, one repeating sheet per map (`castle_stone.tres`, `shadow_debris.tres`, `mine_rock.tres`, `ice_debris.tres`, `swamp_debris.tres`, `desert_stone.tres`, `inferno_debris.tres`; `inferno_bridge.tres` is the same sheet, much paler).
- **Floors:** `map_floor.gdshader` mixes two baked sheets per map (`forest_floor.tres`, `castle_floor.tres`, `shadow_floor.tres`, `mine_floor.tres`, `ice_floor.tres`, `swamp_floor.tres`, `desert_floor.tres`, `inferno_floor.tres`). Sheets come from `tools/sculpt/bake_sheets.tscn`.
- **Ice lakes** are one plane with `ice_lake.tres` and a snow rim (`ice_rim.tres`) just below it, so overlapping lakes merge. The visible rim marks the sliding area.
- **Swamp pools:** `mud_pool` and `toxic_pool` are one plane each with `swamp_pool.gdshader` (`swamp_mud.tres` matte brown = slows, `swamp_venom.tres` glowing = hurts). The liquid always reaches at least the zone radius and bulges up to 10 % outwards, so nobody is hurt outside the visible pool.
  Black ponds are painted by `map_floor` (`pond_shape.gdshaderinc`, shared with the shore reeds in `stonework`) and never have an effect.
- **Lava river:** one plane with `lava_flow.gdshader`. The liquid is always at least 1.24 m wide on each side (burn zone 1.1 m, solid 1.2 m) and bulges only outwards; `test_sculpted_models` reads `LAVA_HALF_WIDTH`.
  Colour code of the map: yellow-orange with black plates = lava, hurts; pale stone = bridge, safe; red with rings or edges = danger zone. `lava_light.gdshader` paints the glow beside the river, `lava_bank.res` the stones. Neither has an effect.
- **Spike trap:** the stone frame is wider than the blast radius (1.8 m), so nobody is hurt outside it. Ready = dark holes, warning = filling circle, out = bright steel tips.
- **Sandstorm:** `sandstorm.gdshader` covers at most 52 % of the picture, less in the middle, so danger zones stay visible.
- **Driving snow:** `WindSnow` (`scripts/visuals/wind_snow.gd`) draws all streaks around the hero in one draw call. The motes of the swamp (`swamp_motes.tres`) and the low dust of the desert (`desert_dust.tres`) and the embers and ash of the Inferno (`inferno_embers.tres`, `inferno_ash.tres`) use the same script.
- **Summoning circle:** `BossTelegraphs.add_summon_circle(center, radius, seconds)` draws the rune circle of all bosses (`summon.tres`). It announces helpers and never hurts.
  `BossTelegraphs.spike_mesh` replaces the thorn spike of a boss (Frost Dragon: `ice_spike.res`, Hydra: `hydra_fang.res`, Pharaoh: `tomb_stake.res`, Hell Lord: `hell_stake.res`).
- **Forest plants:** `tools/build_plants.gd` builds trees (also `snow_pine`), thickets and `ground_cover_*` from `forest_plants.webp`. Ground cover never blocks and stays below 0.75 m.
  `GroundCover.accent` places a scene (light shafts in the forest, buried statues in the desert, broken battering rams in the Inferno) on some chunks.

## Weapons (Agent C)

All weapons extend `AutoWeapon` (`definition`, `unlock()`, `is_unlocked()`, `upgrade_weapon()`, `get_weapon_level()`,
damage, critical hits, attack interval). Weapons that fire on a timer extend `CooldownWeapon` and implement
`_attack() -> bool` (false = no target, try again soon). A critical hit deals double damage. Every enemy in group
`enemies` needs `take_damage`, `apply_burn`, `apply_poison` and `apply_chill`; burn and poison use `DamageOverTime` and add up.
Short visuals come from `WeaponEffects` (`blast`, `sector`, `lightning`) as self-freeing `FadingEffect` nodes. Every `FadingEffect` needs a `look`:
a material whose shader has `color` and `age` (0 to 1). `sector` ends exactly at its radius, so give it the radius that is really hit.
An effect with a `look` (a `ShaderMaterial` with `color` and `age`, such as `blast.tres`) burns out through `age` instead of fading its alpha.

| Weapon | Script | Behaviour (level 1) |
|---|---|---|
| Sword Slash | `sword_slash.gd` | 26 damage to all in a 130° swing, reach 3 m, every 0.85 s |
| Dagger Throw | `throwing_weapon.gd` | 10 damage, each dagger hits 2 enemies, every 0.6 s |
| Nature Orb | `throwing_weapon.gd` | 9 damage and poison to all it touches, every 1.5 s |
| Chain Lightning | `chain_lightning.gd` | 16 damage, 3 targets, one more per level, every 1.8 s |
| Poison Nova | `poison_nova.gd` | 5 damage and poison within 3.6 m, every 2.6 s |
| Meteor Strike | `meteor_strike.gd` | 34 damage within 2.4 m of a random enemy, every 3.2 s |
| Soul Skull | `throwing_weapon.gd` + `seeking_projectile.gd` | 9.5 damage, jumps to 3 enemies, every 1.15 s |
| Ice Shards | `throwing_weapon.gd` | 11 damage and 1 chill to 2 enemies, every 0.75 s |
| Axe Throw | `throwing_weapon.gd` + `returning_projectile.gd` | 17 damage to all it touches, also on the way back, every 1.3 s |

`Chill`: each stack slows by 10 % (bosses 4 %) for 3 s; five stacks freeze for 1.5 s and raise damage taken by 30 %.
Mini-bosses and bosses never freeze.

Test: `tests/test_new_weapons.tscn`.

`res://scripts/weapons/weapon_manager.gd`, attached to `scenes/weapons/weapon_pivot.tscn` (Node3D):

```gdscript
func upgrade_weapon() -> int      # increments weapon level, returns new level
func get_weapon_level() -> int
```

Auto-attack: finds the nearest node in group `enemies` within 18 m, aims the pivot at it and fires.
Bolt count by level: 1 (lv1–2), 2 (lv3–4), 3 (lv5+). Damage scaling per level: `+15 %` per level above 1.
Reads `damage_mult` / `attack_speed_mult` from the node in group `player` defensively (`"x" in player`).

`res://scripts/weapons/magic_bolt.gd` (Area3D, layer 4, mask 3):

```gdscript
func setup(direction: Vector3, damage: float, target: Node3D = null) -> void
```

On `body_entered`: if body is in group `enemies` → `body.take_damage(damage)` + `queue_free()`.
Frees itself after `lifetime` seconds. Slight homing toward `target` is desired.

### Fireball weapon (M1.2)

`res://data/weapons/weapon_definition.gd` (`class_name WeaponDefinition`): `id`, `display_name`,
`description`, `max_level`, `base_damage`, `base_interval`, `attack_range`, `projectile_scene`.

`res://scripts/weapons/fireball_weapon.gd`, attached to `scenes/weapons/fireball_weapon.tscn`
(Node3D child `FireballWeapon` of the player, locked until unlocked):

```gdscript
func unlock() -> void
func is_unlocked() -> bool
func upgrade_weapon() -> int
func get_weapon_level() -> int
```

Config lives in `data/weapons/fireball.tres`. Auto-targets the nearest enemy within 16 m. Damage is
`18 × (1 + 0.2 × (level−1)) × player.damage_mult`; interval `2.2 / attack_speed_mult`. Projectile count
1/2/3 at lv1/3/5. Blast radius `2.8 + 0.25 × (level−1)`, burn DPS = 20 % of hit damage for 3 s.
The upgrade system unlocks the weapon on the first `fireball` pick, then calls `upgrade_weapon()`.

`res://scripts/weapons/fireball.gd` (Area3D layer 4, mask 1|3): explodes on the first body impact or
after 3 s, damages + burns all enemies inside the horizontal blast radius, shows a short expanding sphere,
then frees itself. `setup(direction, damage, radius, burn_dps, burn_duration, target := null)`.

### Orbit Blades weapon (M1.3)

`res://scripts/weapons/orbit_blades.gd`, attached to `scenes/weapons/orbit_blades.tscn`
(Node3D child `OrbitBlades` of the player, locked until unlocked):

```gdscript
func unlock() -> void
func is_unlocked() -> bool
func upgrade_weapon() -> int
func get_weapon_level() -> int
func get_blade_count() -> int
```

Config lives in `data/weapons/orbit_blades.tres`. Orbit radius `2.2 + 0.2 × (level−1)`, angular speed
`2.4 + 0.25 × (level−1)` rad/s, blade count = weapon level (max 5). Blades are runtime-created `Area3D`s
(layer 4, mask 3) that orbit the player at y = 1.2 and deal contact damage with a per-target cooldown of
`0.5 / attack_speed_mult` s. Damage is `8 × (1 + 0.15 × (level−1)) × player.damage_mult`. The upgrade
system unlocks the weapon on the first `orbit_blades` pick, then calls `upgrade_weapon()`.

## Enemies (Agent B)

`res://scripts/enemies/enemy.gd` (CharacterBody3D, group `enemies`, layer 3, mask 1|2):

```gdscript
signal died
signal health_changed(current: float, maximum: float)

@export var definition: EnemyDefinition   # optional; overrides exported stats when set
@export var display_name: String = ""     # filled from definition when empty
@export var contact_interval: float = 0.8

var health: float
var damage_reduction: float   # 0..0.9, copied from the definition

func take_damage(amount: float) -> void   # emits health_changed while alive
func apply_burn(dps: float, duration: float) -> void   # refreshable DoT, ticks every 0.5 s
func setup(difficulty: float) -> void   # called right after instantiate, scales health
```

Chase AI: move toward the node in group `player`; contact damage every `contact_interval` within 1.1 m.
`definition.behavior == &"flyer"` disables world-layer collision so flyers ignore obstacles.
Ground enemies and bosses slide around obstacles with `ObstacleSteering`. Each walker owns one and calls `steer(walker, direction, delta)`; at a long wall (box shape) it walks to the nearest end first.

Obstacles: every solid prop under `Props` of a map contains a `Solid` StaticBody3D on the world layer (trees and boulders too). It blocks the
player, ground enemies and fireballs; magic bolts and flyers pass. `Obstacles.is_free(world, position)` and
`Obstacles.find_free_offset(world, center, offset)` keep spawned, summoned and returning enemies, shrines, missions and quest crystals out of
solid props and off reserved ground. Test: `tests/test_obstacles.tscn`.
`slow_down(factor, duration)` slows ground enemies (mud); flyers ignore it.
On death: emit `died`, spawn XP crystal at own position with `definition.xp_value`, `queue_free()`.
Rare crystals (golden, 3× XP) drop with `rare_drop_chance` (2 %) plus the player's `rare_drop_mult - 1.0`.
Load `xp_crystal.tscn` via `preload`; do **not** call `RunManager.register_kill()` in the enemy — the
spawner/game does it on `died` (Agent B wires it in `enemy_spawner.gd`).

### Enemy definitions: `data/enemies/*.tres`

`EnemyDefinition` (`class_name`, Resource): `id`, `display_name`, `max_health`, `move_speed`,
`contact_damage`, `contact_interval`, `xp_value`, `behavior` (`chaser`/`flyer`), `is_elite`,
`damage_reduction` (0..0.9 fraction), `unlock_time` (seconds into the run), `spawn_weight`, `scene_path`
(String, avoids a resource/scene reference cycle).

| Id | HP | Speed | Damage | XP | Behavior | Elite | Armor | Unlock | Weight |
|---|---|---|---|---|---|---|---|---|---|
| `skeleton` | 30 | 4.0 | 8 | 1 | chaser | – | 0 | 0 s | 1.0 |
| `goblin` | 18 | 6.25 | 6 | 1 | chaser | – | 0 | 120 s | 1.0 |
| `zombie` | 80 | 2.5 | 12 | 2 | chaser | – | 0 | 240 s | 0.7 |
| `skeleton_champion` | 240 | 3.5 | 18 | 6 | chaser | yes | 30 % | 240 s | 0.25 |
| `shadow_bat` | 22 | 5.25 | 7 | 1 | flyer | – | 0 | 360 s | 0.8 |
| `skeleton_warlord` | 1792 | 5.5 | 30 | 30 | chaser | yes | 25 % | 480 s | 0.0 |

Scenes: `scenes/enemies/{skeleton,goblin,zombie,skeleton_champion,shadow_bat,skeleton_warlord}.tscn`. The
shadow bat's collision mask loses layer 1 at runtime (trees/ground), so it can fly through obstacles. The
champion has a larger body, a golden crown and an aura ring; it drops a 6-XP crystal. The Skeleton Warlord
is the dedicated 08:00 mini-boss: large armored skeleton with axe, purple aura, its own health bar, groups
`boss`/`enemies`/`miniboss`, and `spawn_weight = 0.0` so regular spawn selection never picks it. Its
`health_changed` signal lets the HUD BossBox track it just like the final boss.

Pickups extend `MagnetPickup` (`scripts/progression/magnet_pickup.gd`): float, fly to the player, then `collect()`.

Health orb: `res://scenes/enemies/health_orb.tscn`, group `health_orbs`, heals 20 % of max health and waits while the player is
healthy. `EnemyDefinition.health_drop_chance`: 1 % for normal enemies, 3 % for elites (lowered twice on owner request, 2026-12-27).
Test: `tests/test_health_orbs.tscn`.

XP crystal: `res://scenes/enemies/xp_crystal.tscn`, Area3D, layer 5, mask 2, `@export var value := 1`.
Magnet radius `3.5 * player.pickup_radius_mult` (if the player has that property); on reach
`RunManager.add_xp(value)` and `queue_free()`.

Spawner: `res://scenes/enemies/enemy_spawner.tscn` (Node3D) + `scripts/managers/enemy_spawner.gd`, ring
spawn 16–24 m around player. Uses the active `WaveDefinition` from `WaveManager` for interval, max alive
and difficulty; falls back to the old 10-min lerp when no wave manager is present. Enemy type comes from
`data/enemies/*.tres`: definitions whose `unlock_time <= RunManager.elapsed` are weighted by `spawn_weight`.
During an elite wave (`wave_kind == &"elite"`), elite definitions use `spawn_weight * elite_wave_weight_multiplier`
(default 3.0). Signal `wave_changed(alive: int)`. Helpers for tests:

```gdscript
func get_definitions() -> Array[EnemyDefinition]
func get_available_definitions(seconds: float = -1.0) -> Array[EnemyDefinition]
func pick_definition_for_time(seconds: float) -> EnemyDefinition
func get_spawn_weight(definition: EnemyDefinition) -> float
func get_boss() -> Node3D                # active final boss or null
func get_miniboss() -> Node3D            # active 08:00 mini-boss or null
```

Enemies and bosses walk `move_speed * hero speed gained during the run` (`HeroPace`), so speed upgrades never let the hero
outrun everything. Speed from the Haven, equipment and the hero itself counts only for mini-bosses, which have speed 5.5
(hero: 6). A living mini-boss calls 6 regular enemies to its side every 8 s, the first after 4 s.

`WaveDefinition.enemy_scene` and the spawner's `skeleton_scene` remain as fallbacks when no definitions
are loaded. On death the spawner calls `QuestManager.register_kill(definition.id)` before
`RunManager.register_kill()`. On a `miniboss` wave the spawner instantiates the dedicated
`skeleton_warlord` definition at `player + (0, 0, -10)` and exposes it through `get_miniboss()`; regular
enemies keep spawning. The warlord has `spawn_weight = 0.0`, so it never enters the regular pool, and its
death reports `skeleton_warlord` to `QuestManager`. On a `boss` wave the spawner clears the mini-boss,
pauses regular spawning, instantiates `wave.enemy_scene` (fallback: exported `boss_scene`) at
`player + (0, 0, -12)`, and exposes it through `get_boss()` until its `boss_died` signal fires; it reports
`forest_king` kill/boss-defeat progress to `QuestManager`, emits `wave_changed`, then clears the boss. The
boss itself registers the run kill so standalone boss deaths are counted too.

## Left-behind enemies: `scripts/managers/straggler_return.gd` (Agent B)

`StragglerReturn` in `game.tscn` moves every living enemy more than `leash_distance` (28 m) from the player to
a random spot 20–26 m from the player, outside the camera view and preferably ahead of the running direction. Health and burn stay as they are. This
includes the miniboss and the Forest King, as decided by the owner on 2026-12-27.

Without it, enemies outrun on the endless map keep counting towards `max_alive`, so new spawns stop.
Test: `tests/test_straggler_return.tscn`.

## Maps: `data/maps/*.tres` (`MapDefinition`)

A map names its terrain scene, wave directory, enemy directory, mini-boss, final boss, victory text and achievement.
`unlock_quest` (empty = open) names the quest that opens it. `RunManager.map` holds the map of the next run; `game.gd`
applies it in `_enter_tree()` and adds the terrain as `EndlessMap`. `MapCatalog` lists the maps and `is_unlocked()`.
`scenes/map_select/map_select.tscn` opens from "Spielen" and starts the run. A new map needs data and scenes, no script.

| Map | Unlock | Enemies | Mini-boss | Boss |
|---|---|---|---|---|
| `cursed_forest` | open | `data/enemies/` | Skeleton Warlord | Forest King |
| `resource_valley` | open | `data/enemies/valley/`: rat, goblin, wild dog, bat, treant | Elder Treant (weaker) | none, expedition |
| `city_gate` | open | `data/enemies/siege/`: skeleton, goblin, bog troll, shadow bat, haunted armor | Executioner (weaker) | Siege Lord, defence |
| `forgotten_mine` | Forest King (`forest_boss`) | `data/enemies/mine/`: spider, bat, stone golem, crystal golem | Mine Warden | Crystal Queen |
| `frozen_lands` | Crystal Queen (`mine_boss`) | `data/enemies/ice/`: wolf, wisp, yeti, frost knight | Yeti Chief | Frost Dragon |
| `inferno` | Frost Dragon (`ice_boss`) | `data/enemies/inferno/`: imp, flame skull, brute, hellhound, hell knight | Infernal Smith | Hell Lord |
| `poison_swamp` | Crystal Queen (`mine_boss`) | `data/enemies/swamp/`: toad, mosquito, bog troll, bog spider, treant | Elder Treant | Hydra |
| `desert_tombs` | Hydra (`swamp_boss`) | `data/enemies/desert/`: scarab, locust, mummy, jackal, tomb guard | Sphinx Golem | Pharaoh |
| `haunted_castle` | Hell Lord (`inferno_boss`) | `data/enemies/castle/`: rat, ghost, ghoul, gargoyle, haunted armor | Executioner | Vampire Count |
| `shadow_realm` | Vampire Count (`castle_boss`) | `data/enemies/shadow/`: shade, void spider, void brute, shadow hound, shadow knight | Soul Eater | Shadow Lord |

Special rules live in the terrain scene as nodes from `scenes/hazards/`:

- `GroundZone` (`mud_pool`, `toxic_pool`) under `Hazards`: slows or hurts the hero (`slow_down()`, `suffer()`, no invulnerability
  frames), slows or poisons enemies and lets the hero slide (`glide()`). `half_length` stretches the circle into a lane.
- `sandstorm.tscn`: 35 s calm, 3 s warning, 10 s storm; the storm sets `player.wind`.
- `castle_wall.tscn`: long walls (box shape).
- `darkness.tscn`: covers the screen below the HUD except around the hero, goals and the nodes in group `light_sources`, and around boss markers in group `danger_zones`.

The spawner hands its `EnemyDefinition` to the enemy, so several definitions can share one scene (`cave_bat` uses
`shadow_bat.tscn`).
In simulated runs without permanent upgrades the mine kills a simple bot after 1 to 8 minutes, the forest after 5 or later.
Test: `tests/test_maps.tscn`.

## Obstacles of the maps: `scenes/game/`, `scenes/hazards/`

Each map has one identity made of three kinds of building blocks:

| Map | Identity | Extra |
|---|---|---|
| `cursed_forest` | `thicket` hedges to break | `fallen_log` |
| `resource_valley` | `timber`, `stone_block`, `ore_rock`, `herb_patch`, `crystal_vein` to harvest | - |
| `city_gate` | open field in front of the city wall, `boulder`, `fallen_log`, turret sites | - |
| `forgotten_mine` | tunnels of `mine_wall` | `explosive_barrel` |
| `frozen_lands` | `ice_lake` to slide on (20 % faster, hard to turn) | `ice_pillar` to break |
| `inferno` | `lava_river` with a `stone_bridge` every 20 m | - |
| `poison_swamp` | large `mud_pool` fields with firm paths between them; they slow walkers too | `spore_pod` |
| `desert_tombs` | fields of `spike_trap` around short pieces of `ruin_wall` | - |
| `haunted_castle` | 20 m rooms of `castle_wall` with doorways at the corners | `cracked_wall` to collapse |
| `shadow_realm` | two pairs of rifts (`rift_violet`, `rift_cyan`) | - |

- **Layout rule:** every solid prop is one convex shape, and gaps between two solid props stay wider than 2.2 m, the widest boss. That is why
  nothing can be trapped or cut off, although enemies have no path finding. `tests/test_maps.tscn` checks the gaps and
  `tests/test_map_layouts.tscn` floods each repeating tile from the start. Build "rooms" and "tunnels" from walls with gaps, never from touching walls.
  Long flat walls raise the damage a fleeing hero takes the most, so use few of them and keep them short.
- The hero starts at the origin: no solid prop within 3.5 m, no danger within 6 m.
- `DangerCircle.color`: red for blasts that hurt the hero, a pale colour for those that only hit enemies (`cracked_wall`, `spore_pod`).
- `EndlessMap` moves everything under `Props` (solid), `Hazards` (walkable) and `Decor`, and calls `restore()` on a node when its tile moves.
- `Breakable` breaks after `hits` projectile hits or area attacks (`Breakable.hit_all_near()`), and at once when a dashing hero or a charging boss
  runs into it (`Breakable.smash_touched_by()`). `rubble_mesh` replaces the stone rubble (spore pod: torn skin). It is not in group `enemies`, so weapons never aim at it. `xp_value`, `gold` and
  `health_orb_chance` are its loot. While broken it reserves its place until `restore()`.
- `bursting_obstacle.gd` is a `Breakable` with a fuse (`DangerCircle` shows the blast) and a `Blast`. A `Blast` takes a share of the enemy's full
  health, a smaller one from mini-bosses and bosses, fixed damage from the hero, and hits other breakables, so barrels chain.
- `spike_trap`: only the hero sets it off. Warning for 0.8 s, then it hurts everyone on it, so running across is safe and lures chasers in.
- `lava_river`: stops ground enemies. The hero can wade through (14 damage per second) or dash across unhurt; `hero_passage.gd` lets them pass.
- Rifts name each other in `partner_path`, close for 8 s after use and never send the hero back before they have left. The camera jumps along.
- Tests: `tests/test_breakables.tscn`, `tests/test_hazards.tscn`, shared base `tests/helpers/hazard_stage.gd`.

## Equipment: `scripts/equipment/`, `data/equipment/`

- Six slots, four rarities (1 to 4 random stats, value factor, sell price, drop weight per difficulty rank), twelve stats and four sets
  with bonuses at 2, 4 and 6 pieces. All of it is data; a new stat must be known to `apply_stat_bonus()` of the hero or `RunManager`.
- `BossLoot` (in `game.tscn`, group `boss_loot`): a mini-boss drops one item, the final boss the better one of two rolls. Items are
  saved at once, so a lost run keeps them.
- One shared inventory, one six-slot loadout per hero. `SaveManager.data["equipment"]` holds `items` (every item, worn or not, each with
  an `id`) and `loadouts` (hero id to a list of item ids). In memory an item is either in the bag (`EquipmentInventory.items`, up to 60)
  or worn by exactly one hero, so selling and the full-bag sale can never take worn gear. Taking gear off may exceed the 60.
- `EquipmentMigration.upgrade()` runs in `SaveManager` on every load. It hands the global `equipped` list of old saves to the hero
  selected in that save and does nothing to newer saves. Damaged entries are skipped. References to missing items are ignored; if an
  item is listed twice, the first hero keeps it. Gear of locked or unknown heroes goes back to the bag. Unknown items stay hidden; they and the loadouts of unknown heroes are written back unchanged, except for gear that was sold or put on another hero.
- API of `EquipmentInventory` (create one when needed, it reads the current save; do not keep it while others write):

```gdscript
var items: Array[EquipmentItem]                      # the bag, without worn items
func add(item) -> bool                               # false: bag full, sold instead
func equip(hero_id, item) -> void                    # takes it from another wearer if needed; the old item goes to the bag
func unequip(hero_id, slot) -> void
func sell(item) -> void                              # bag items only
func can_wear(hero_id) -> bool                       # known and unlocked
func get_worn(hero_id) -> Dictionary[StringName, EquipmentItem]   # slot id -> item, a copy
func get_wearer(item) -> StringName                  # &"" when it is in the bag
func get_items_of_others(hero_id) -> Array[EquipmentItem]
func get_totals(hero_id) -> Dictionary[StringName, float]         # items plus set bonuses
func describe_gear(hero_id) -> String                # short summary for the hero screen
func apply_to(player, hero_id) -> void               # called by game.gd for the hero being played
```

- `SaveManager.equipment_item_added(item)` fires whenever a new item is stored in the bag, not when it is sold or changes its wearer.
- Screen: `scenes/equipment/equipment.tscn`, with hero tabs (`hero_tabs.gd`) and a slot filter (`slot_filter.gd`). It starts on the
  selected hero; `open_for_hero(tree, hero_id, return_scene)` of `scripts/ui/equipment.gd` opens it for another one.
- Tests: `tests/test_equipment.tscn`, `tests/test_equipment_heroes.tscn` (loadouts, migration), `tests/test_equipment_screen.tscn`.

### Boss treasures (unique items)

- One hand-made item per final boss: `data/equipment/uniques/*.tres` (`UniqueItemDefinition`: `boss_id`, `boss_name`, `slot`, `icon`,
  `accent_color`, fixed `stats`, `effect_text`, `effect_scene`, `flavour`). The shared rarity look is `data/equipment/unique_rarity.tres`
  (`EquipmentCatalog.UNIQUE_RARITY`). It is not in `catalog.rarities`, so random loot never rolls it. Uniques belong to no set.
- `EquipmentItem.unique_id` (`is_unique()`) marks one. The save holds it as `"unique"`; slot, rarity and stats are always restored from the
  definition, so a balance change reaches owned items and damaged values do not matter. A build that does not know a
  treasure hides it and keeps it in the save. Builds up to number 70 drop it instead.
- For every item use `catalog.get_item_name(item)`, `get_item_icon(item)` and `get_rarity(item.rarity)`; `catalog.get_unique(item.unique_id)`
  gives the definition. A new treasure needs data, a picture (see "Pictures of heroes, pets and items") and an effect scene.
- Drop: `BossTreasure.roll(inventory, boss_id, difficulty)`, called by `BossLoot` after the normal loot. Certain while the player has never
  found it (`EquipmentInventory.has_found_unique()`, stored in the `discovered` list), then `DifficultyDefinition.unique_drop_chance`
  (25 %, 35 %, 50 %). A duplicate is sold for the price of the rarity (500 gold). A unique goes into a full bag too (61/60).
- Effects: `scenes/equipment/effects/<id>.tscn` with a small script in `scripts/equipment/effects/`, based on `UniqueEffect`.
  `apply_to()` adds them to the hero at run start. Damage grows with `damage_mult` and 8 % per hero level, radii with `area_mult`.
  `PiercingProjectile` with `damage` 0 is no hit at all: it calls no `take_damage`, so no flash, sound or `on_enemy_hit`, and only applies its
  poison and chill. The Hydra claws use this: the spit only poisons, so the effect stays below 5 % of the damage of a mid-run build.
- Hooks for effects: hero signals `struck` (a hit got through) and `revived`, hero property `revival_health` (one saved life), and
  `on_enemy_hit(enemy)` on group `hit_listeners` (direct hits only, no burn or poison, not the killing blow). Do not deal damage in
  `on_enemy_hit`, it would call itself.
- Screen: `scenes/equipment/boss_treasures.tscn` lies over the equipment screen. `ConfirmButton` asks before a unique is sold and ignores
  a double tap.
- Tests: `tests/test_boss_items.tscn`, `tests/test_boss_item_effects.tscn`.

### Visible equipment

- **Drop:** `BossLoot` saves the item first, then a `LootDrop` (`scenes/equipment/loot_drop.tscn`) jumps out of the giver, rests with a
  beam in the rarity colour and flies to the hero. When it lands, `LootBanner` names it. A drop of a mini-boss pauses with the game,
  so it plays after the reward choice. Drops of the final boss ignore the pause: `is_presenting()` is true until `presented` fires,
  and the result screen waits for that (about 2.8 s). New sources of loot call `_present(item, catalog, giver)`.
- **Result:** `LootPanel` lists `get_found_items()` (`get_sold_items()` were sold because the bag was full) beside the statistics.
- **New items:** `EquipmentItem.is_new` is saved as `new` with the item. `EquipmentInventory.add()` sets it, `mark_all_seen()` clears it
  when the equipment screen opens; the marks stay for that visit. Items of older saves have no field and count as seen.
  `CountBadge` shows `get_new_items().size()` on the sign of the forge in the main menu.
- **Comparison:** `EquipmentAdvisor.get_changes(hero_id, item)` is the difference of the totals after a swap, so gained and lost set
  bonuses count. The rating of values (`EquipmentCatalog.rate()`) is the sum of `value / value_max`: one perfect common roll is one
  point, whatever the stat. An item is better when the rating of its changes is above 0.01.
- **„Beste anlegen“:** `wear_best(hero_id)` puts on the combination with the highest rating including set bonuses, from the bag and
  the hero's own items, never from other heroes. It keeps only the best plan per combination of set pieces, so it is exact and fast.
- **On the model:** `CharacterDefinition.gear` is a mesh with one surface per slot, named after the slot id. `HeroOutfit.create_mesh()`
  merges the surfaces of the worn items into one mesh (one draw call, no shadow) and colours it; `CreatureBody.wear(mesh)` shows it and
  passes walk phase, flash and tint on. `scenes/ui/hero_preview.tscn` (`HeroPreview`) shows the same in menus.
- Gear recipes: `tools/models/gear/<hero>_gear.gd`, built with `-s res://tools/build_gear.gd` into `assets/models/gear/`. Their vertex
  colours are roles, not colours: red is brightness, green marks trim (rarity colour), blue marks glowing gems. Plates get
  `EquipmentCatalog.get_accent_color(item)` (the set's `accent_color`), times the rarity's `brightness`; `glow` lets the trim shine.
- A worn unique stays on with „Beste anlegen“, because the rating does not know its effect. `describe_loot()` shows the effect instead of values.
- Name, icon and colour of an item always come from `get_item_name()`, `get_item_icon()` and `get_accent_color()` of the catalog.
- Test: `tests/test_visible_gear.tscn`.

## Pets: `scripts/pets/`, `data/pets/*.tres`

One pet at a time accompanies the hero. `PetDefinition` holds the goal, the price, `upgrade_costs` (levels 2 to 5) and one value per
level for `power`, `interval` and `reach`; `effect_text` fills them in as `{power}`, `{power_percent}`, `{interval}` and `{reach}`.

| Id | Role | Goal | Price | Levels 2–5 |
|---|---|---|---|---|
| `fox` | fetches XP crystals beyond the hero's own pickup range | any boss victory | free | 200 / 400 / 700 / 1100 |
| `fairy` | heals the hero, only when hurt | `mine_boss` | 1000 | 300 / 600 / 1000 / 1500 |
| `owl` | marks the enemy with the highest health × contact damage, which takes more damage | 3000 lifetime kills | 1500 | 300 / 600 / 1000 / 1500 |
| `wolf` | bites; damage grows with run level and `damage_mult` | `ice_boss` | 2000 | 300 / 600 / 1000 / 1500 |

- `PetCatalog`: `is_revealed()`, `is_owned()`, `get_level()`, `buy()` (first purchase and level up), `select()`, `send_home()`, `get_active()`
  and `create_active_pet(hero)`, which `game.gd` calls at run start. A pet with price 0 is owned as soon as its goal is reached.
- Save fields: `pets` (id → level) and `selected_pet`. Empty means never chosen, then the free pet comes along; `none` means no pet.
- `Pet` (`scripts/pets/pet.gd`) follows, keeps up with the hero's speed and returns just out of view beyond 22 m. Subclasses override `_act(delta)`.
  Pets are plain `Node3D`s without collision or groups, so nothing can hit, target or be blocked by them. They walk through obstacles.
- `expose(bonus, duration)` on enemies and bosses (`WeakSpot`) raises the damage they take. XP crystals are in group `xp_crystals`.
- `scenes/pets/pets.tscn` is the „Haustiere“ screen. The kennel in the main menu shows the badge „neu!“ while a revealed pet is not bought.
- Pets are not on the minimap: they always stay close to the hero. Tests: `tests/test_pets.tscn`, `tests/test_pet_shop.tscn`.

## Difficulty and endless mode

- `data/difficulties/*.tres` (`DifficultyDefinition`: `rank`, `health_mult`, `damage_mult`, `gold_mult`): Normal, Hard (+50 % health,
  +30 % damage, +50 % gold), Nightmare (twice the step). `RunManager.difficulty` holds the choice of the next run.
- `DifficultyCatalog.is_unlocked(difficulty, map)`: beating a rank opens the next one on the same map. `SaveManager` keeps
  `beaten_difficulties` per map; saves from before this feature count a finished boss quest as a victory on Normal.
- The victory screen offers endless mode: `RunManager.start_endless()` continues the won run without a final boss. Enemies gain
  25 % health (compounding) and 10 % damage per minute, a mini-boss comes every 120 s. Gold and kills already paid out are not
  paid twice. `SaveManager.get_endless_record(map_id)` holds the best total time in seconds.
- Leaving endless mode through the pause menu („Neustart“, „Hauptmenü“) pays its gold, kills and record like a defeat. Leaving a normal run pays nothing.
- Enemies and bosses use `RunManager.get_health_factor()`, the hero's `take_damage()` uses `get_damage_factor()`.
- Test: `tests/test_difficulty.tscn`.

## Shrines, side missions and treasure chests: `scripts/events/`

- `ShrineKeeper` (in `game.tscn`) opens a shrine after 45 s and then every 70 s, at most two at once, 14 to 22 m away. A third one
  replaces the farthest shrine if that is more than 28 m away; beyond 60 m a shrine is always given up. The hero
  charges it by standing inside its `ChargeCircle` for 3 s. Effects are data: `data/shrines/*.tres` (`ShrineDefinition`: `heal`,
  `xp`, `gold` or `boost` with `stat`, `amount`, `duration`). `TimedBoost` takes the stat back when it ends.
- `MissionBoard` (group `mission_board`) starts a mission after 80 s and then every 105 s, the last one before 500 s. Missions are data:
  `data/missions/*.tres` (`MissionDefinition`: `destroy_portals`, `kill_enemies`, `stay_unhurt`, `hold_circle`). Rewards are gold
  (`RunManager.add_bonus_gold()`) or a free upgrade pick, plus one equipment item with the probability `item_chance` (0.35). Goals
  are in group `mission_goals` and stay on the edge of the minimap. Only `MissionDefinition` files belong in this folder.
- `TreasureKeeper` brings a guarded chest about twice per run (`data/treasure/treasure_chest.tres`: time windows, distances, guards;
  in endless mode every `endless_interval` seconds). `EnemySpawner.spawn_guard(place, health_mult)` picks the toughest unlocked
  enemy of the map that is not an elite. `ChestGuard` lets a guard sleep until the hero is within `wake_distance` or hits one of
  them. When all guards are dead, the hero opens the chest by standing at it. If the hero leaves it more than `forget_distance`
  behind, the chest and its guards vanish (`EnemySpawner.dismiss()`) and a new one comes `return_seconds` later.
- Enemies in group `anchored` (portals, chest guards) are not moved by `StragglerReturn`. Awake guards out of view go back to
  their post when the hero is more than `give_up_distance` away from the chest. They keep their wounds.
- `call_group("boss_loot", "drop_from_goal", giver)` rolls and stores one item and drops it from `giver`, or from the hero if it is `null`.
- `announce(icon, title, text)` on group `announcements` shows the banner that also announces ultra weapons. Messages queue up.
- Tests: `tests/test_events.tscn`, `tests/test_goals.tscn`, `tests/test_treasure.tscn`.

### Making goals visible

- Every goal with a place has a `GoalBeacon` (`scenes/events/goal_beacon.tscn`, group `goal_beacons`): light beam, pulsing ground
  ring and floating icon. `show_as(icon, color)` sets its look. On the dark map a beacon lights its surroundings before any lantern does.
- `GoalWaypoints` in the HUD draws an arrow with icon and distance for every beacon that is off-screen or below a HUD element. The
  direction is that of the line from the hero to the goal on screen, which also works for goals behind the camera. The
  badge sits at the screen edge and slides inwards or along the edge to avoid other badges and every visible `Control` in group
  `waypoint_obstacles`. Put new HUD elements at the screen edge into that group.
- `GoalDefinition` (`data/goals/*.tres`) holds the hint, icon and colour of a goal type. `GoalGuide.introduce(tree, goal)` shows the
  hint the first time per save (`goal_<id>` in the `discovered` list) or always with `always_announced`; otherwise it plays a sound.
- `EnemySpawner` places an enemy before adding it to the tree. An enemy that was added at the origin and moved afterwards carried
  away a hero who stood there.

## Endless map: `scripts/game/endless_map.gd` (Orchestrator)

The terrain scene of a map (`scenes/maps/*.tscn`, root `EndlessMap`) holds `Ground` and `Props`. Every node keeps its home position and is moved in
steps of `tile_size` (80 m) so it is always the copy closest to `focus`, the camera rig. The layout
therefore repeats every 80 m in all directions and the player never reaches an edge.

- `tile_size` must stay larger than the visible width (about 73 m on a 21:9 screen), or trees pop into view.
- `Ground` is three tiles wide, so it still covers the view when the focus is at the border of a tile.
- New scenery goes under `Props`, `Hazards` or `Decor` with x and z between -40 and 40.
- `Props` runs `scripts/game/ground_cover.gd`: it fills the tile with 10 m plant chunks (group `ground_cover`), one draw
  call each. The layout is fixed by `layout_seed`. Trees are in group `trees`.
- `map_floor.gdshader` colours the ground by world position, so moving `Ground` never shows a seam.
  Keep it dark and low in contrast, or green enemies become hard to see.
- Test: `tests/test_endless_map.tscn`.

## Boss: `scripts/bosses/boss.gd` + `scenes/bosses/*.tscn`

All bosses share the script. `attack_rotation` picks from `spikes`, `charge`, `summon`, `shards` (a star of marked lines),
`nova` (a large disc around the boss) and `rain` (many discs around the player);
`summoned_scene` and `summoned_id` name the helpers. The text below describes the Forest King.

`ForestKing` is a `CharacterBody3D` in groups `boss` and `enemies` (layer 3, mask 1|2). Stats: 4000 HP,
3.25 m/s, 20 contact damage every 1.0 s, 15 % damage reduction. `setup(difficulty)` intentionally keeps
the fixed balance.

```gdscript
signal health_changed(current: float, maximum: float)
signal attack_telegraphed(kind: StringName, delay: float)
signal attack_started(kind: StringName)
signal boss_died

func is_alive() -> bool
func is_enraged() -> bool
func apply_burn(dps: float, duration: float) -> void
func take_damage(amount: float) -> void
func force_attack(kind: StringName) -> void   # spikes / charge / summon / rage (tests)
```

Attacks: **spikes** (red discs, first on the player's position, hit only if the player stays inside),
**charge** (red line telegraph, one hit, then recovery), **summon** (pale green rune circle, three skeletons), and
**rage** below 50 % HP (orange disc, +40 % speed, +25 % contact damage, +15 % charge speed, faster attack
interval, aura). Telegraphs use `danger.tres`, spikes the sculpted `boss_spike.res`, both under a top-level `Telegraphs`
node. Summoned skeleton deaths report `skeleton` to `QuestManager` and `RunManager`. Death registers the
boss kill, emits `boss_died` and calls `RunManager.end_run(true)`.

## Waves: `scripts/managers/wave_manager.gd` + `data/waves/*.tres`

`WaveDefinition` (`class_name`, Resource): `id`, `display_name`, `start_time`, `spawn_interval`,
`max_alive`, `difficulty`, `wave_kind` (`normal`/`elite`/`miniboss`/`boss`), `enemy_scene`, `rest_seconds` (pause at the end of
the wave), `has_boss_escort` (regular enemies keep coming while the boss lives).

```gdscript
signal wave_started(wave: WaveDefinition, index: int)
signal rest_started                     # a pause begins, also before a first wave that starts later than 0

var waves: Array[WaveDefinition]      # sorted by start_time
var current_index: int
var current_wave: WaveDefinition

func refresh() -> void
func get_wave_index(seconds: float) -> int   # -1 before the first wave
func get_wave_for_time(seconds: float) -> WaveDefinition
func get_next_wave() -> WaveDefinition          # null on the final wave
func time_until_next_wave() -> float
func is_resting() -> bool               # the spawner sends nobody meanwhile
```

Schedule (start times): 0 weak, 120 stronger, 240 elites, 360 denser, 480 mini-boss, 600 boss.
Spawn interval / max alive: 0.9 s / 66, 0.73 s / 100, 0.64 s / 100, 0.41 s / 100, 0.5 s / 100, 0.68 s / 88. The owner chose this "medium"
difficulty on 2026-12-27: before it, a simulated player who kept dodging was never hit.
`05_miniboss.tres` is backed by the dedicated `Skeleton Warlord` (`data/enemies/skeleton_warlord.tres`,
`scenes/enemies/skeleton_warlord.tscn`), spawned once at 480 s while regular enemies continue.
`06_boss.tres` points its `enemy_scene` at `scenes/bosses/forest_king.tscn`. Group `wave_manager`; HUD
reads it for the current wave (`CurrentWaveLabel`, with elite/mini-boss/boss suffix) and the "next wave"
countdown.

## UI (Agent D)

- `scenes/main_menu/main_menu.tscn` — `Control`, `process_mode = ALWAYS`, project start scene: a town at night, seen from above. Each
  building opens a screen; the gear button opens the settings. The top bar shows the saved gold, the best level, the
  save hint and the version. See „Start page town“. Tests: `tests/test_main_menu.tscn`, `tests/test_town.tscn`.
- `assets/ui/dark_fantasy_theme.tres` — project-wide fallback theme (`gui/theme/custom`), used by the start page. It must not
  reference imported files: it loads before the first import. All other screens set `menu_theme.tres` or `hud_theme.tres` and pick a
  look with `theme_type_variation` (`PrimaryButton`, `CardPanel`, `HudLabel`, …) instead of local style boxes. See "Screens during a run".
  `PermanentUpgradeDefinition` and `CharacterDefinition` need an `icon`. Test: `tests/test_menu_look.tscn`.
- `scenes/ui/hud.tscn` — HP bar (top left), timer (top center), current/next wave, kills + run-gold
  preview `Gold: +N` (top right), XP bar + level (bottom), plus a hidden `BossBox` (name + HP bar) that
  binds to the first node in group `boss` and shows while it is alive. `QuestLabel` below the HP box shows
  `QuestManager.get_tracker_text()` and is hidden outside a tracked run. Reads `RunManager` and
  `QuestManager` signals; finds the player via group `player` and connects defensively
  (`if player.has_signal("health_changed")`). Top-right `PauseButton` opens the pause menu. HUD rows
  apply platform safe-area insets (top labels/buttons inward, XP bar/level upward) via `SafeArea`.
- `scenes/ui/minimap.tscn` (`Minimap`) — round map in the HUD, centred on the player, up is away from the camera. Shows
  everything within `view_radius` metres, refreshed ten times per second. Each `MinimapLayer` resource draws one group;
  `keep_at_edge` pins distant bosses and quest crystals to the rim. Test: `tests/test_minimap.tscn`.
- `scenes/ui/pause_menu.tscn` — `CanvasLayer`, `process_mode = ALWAYS`, layer 15, hidden by default.
  Opens via the HUD `PauseButton` or `Esc`/`pause` and refuses to open while another overlay already
  pauses the tree (level-up/game-over) or no run is active. Offers „Fortsetzen“, „Neustart“ and
  „Hauptmenü“; opening releases the touch joystick, restart/main-menu call `RunManager.abort_run()`.
  `UpgradeOverview` beside the buttons lists every upgrade with its level and the picks left; picked ones come first.
  Test: `tests/test_pause_menu.tscn`.
- `scenes/haven/haven.tscn` — `Control`, `process_mode = ALWAYS`, meta screen. Shows gold and the five
  buildings; buy buttons call `PermanentUpgradeCatalog.buy()`, which spends gold and persists the level.
  „Zurück“ returns to the main menu. Test: `tests/test_haven.tscn`.
- `scenes/ui/level_up_screen.tscn` — `CanvasLayer`, `process_mode = ALWAYS`, hidden by default. On
  `RunManager.leveled_up` → pause, show 3 offers, apply on click, unpause, handle queued level-ups.
- `scenes/ui/upgrade_card.tscn` (`UpgradeCard`, a `Button`): `show_upgrade(definition, next_level)`. Weapons are orange,
  passives teal. Every `UpgradeDefinition` needs an `icon`; the self-drawn SVGs are in `assets/icons/`.
- `scenes/ui/game_over_screen.tscn` — `CanvasLayer`, `process_mode = ALWAYS`, hidden by default. Listens
  to `run_ended` (title "Du bist gefallen") and `run_won` (title "Sieg!") and shows time/kills/level, the
  gold reward (`Gold: +N`), the new balance (`Bestand: N`) and the formatted achievement list. Calls
  `SaveManager.complete_run(stats)` once per run (best-run history, gold credit, lifetime stats,
  persistent achievements) and `CharacterCatalog.refresh_unlocks()`, then ignores duplicate result signals. `NextRunButton`
  ("Nächster Run") unpauses, resets `RunManager` and reloads the current scene; `HomeButton`
  ("Zur Heimatbasis") calls `RunManager.abort_run()` and opens the Haven.
- `scenes/heroes/heroes.tscn` — character select (`PROCESS_MODE_ALWAYS`). Shows stats, start weapon and
  unlock state; only unlocked characters can be selected. The main menu's „Helden“ button
  opens it.
- `scenes/quests/quests.tscn` — quest overview (`PROCESS_MODE_ALWAYS`). Lists the main quest chain and
  challenges with title, description, progress, status, reward and the mine-unlock state; „Zurück“ returns
  to the main menu. Test: `tests/test_quests.tscn`.
- `scenes/settings/settings.tscn` — audio settings (`PROCESS_MODE_ALWAYS`). Master/music/SFX sliders with
  percentage labels, mute CheckButton, autosave debounce and status text; „Zurück“ saves and returns to
  the main menu. Applies changes live through `SaveManager.set_audio_settings`/`AudioManager`. Test:
  `tests/test_settings.tscn`.
- `scripts/progression/upgrade_system.gd` + `data/upgrades/upgrade_definition.gd`
  (`class_name UpgradeDefinition`) + `data/upgrades/*.tres`. A run holds at most 4 weapons (the start weapon counts) and
  4 passives (`SLOTS_PER_CATEGORY`, owner decision). `get_offers()` leaves out what no longer fits and mixes both
  categories; `can_pick()`, `get_used_slots()`, `get_slot_limit()` and `get_remaining_picks()` feed the UI.
- **Everything maxed:** when `get_offers()` is empty, the level-up screen (also after a mini-boss) offers every
  `data/level_rewards/*.tres` (`LevelRewardDefinition`: `gold`, `heal`; owner decision). `heal` is a flat amount of HP:
  it never raises or exceeds the maximum and scales with `healing_mult` (druid 1.2). Test: `tests/test_maxed_level_up.tscn`.
- **Discoveries:** `SaveManager.discover(id)` stores every upgrade at its first pick and every ultra weapon when it is formed.
  The pause overview shows „???“ for unknown upgrades. Partners appear there and on cards only for a discovered ultra weapon
  (`get_known_ultra()`); before that nothing hints at a pair (owner decision).
- `scripts/ui/dash_indicator.gd` (`DashIndicator`) draws the dash recharge as a ring: on the HUD with the key, or around the
  dash button when the touch controls are visible.
- **Ultra weapons:** `data/ultra_weapons/*.tres` (`UltraWeaponDefinition`) pairs each weapon with one passive. When both are
  at their maximum level, `UpgradeSystem` calls `AutoWeapon.evolve(ultra)` and emits `ultra_unlocked(ultra)`, which
  `scenes/ui/ultra_banner.tscn` announces. `damage_factor` multiplies the damage, `projectile_scene` swaps the projectile
  (`scenes/weapons/ultra/`) and `weapon_changes` sets exported weapon properties, so a new ultra weapon needs no code.
  In half of all choices one card belongs to the pair with the most levels (`CLOSEST_PAIR_CHANCE`), so that a focused
  player finishes about one or two ultra weapons per run.
  The goal is about 2.5 to 4 times the damage of the full weapon (`tests/test_ultra_weapons.tscn` prints it).

| Weapon | Passive | Ultra weapon |
|---|---|---|
| Soul Skull | Soul Lantern | Soul Legion |
| Ice Shards | Winter Cloak | Absolute Zero |
| Axe Throw | Blood Pact | Ragnarok |
| Magic Bolt | Arcane Power | Arcane Storm |
| Fireball | Flame Tome (`area_mult` +8 %) | Inferno |
| Dagger Throw | Keen Eye | Dagger Storm |
| Nature Orb | Regeneration | World Tree |
| Orbit Blades | Stone Skin | Blade Fortress |
| Sword Slash | Vitality | Titan Slash |
| Chain Lightning | Swift Hands | Thunderstorm |
| Meteor Strike | Magnetism | Armageddon |
| Poison Nova | Quick Feet | Plague |

- `scenes/ui/touch_controls.tscn` is **Agent A's** (joystick + dash button). HUD must not overlap it.
  Root node is in group `touch_controls`; `release()` clears the joystick when the pause menu opens.
  Hidden and input-disabled on desktop unless `SaveManager.is_touch_controls_on_desktop()` (settings screen).
  Touches in the left half re-center the joystick, clamped so its base stays fully on screen; drags
  normalize to `joystick_output`. Test: `tests/test_touch_controls.tscn`. Project uses
  `window/stretch/aspect="expand"` so anchored UI fills wide phone displays instead of letterboxing.
  `scripts/ui/safe_area.gd` (`class_name SafeArea`) converts `DisplayServer.get_display_safe_area()` from
  physical screen pixels to viewport insets with `get_insets(viewport_size)`; `calculate_insets(safe_area,
  screen_size, viewport_size)` is the pure test hook. Desktop/tests get zero insets.

Upgrades for the slice (id → effect): `magic_bolt` (weapon level +1), `fireball` (unlock at first pick,
then weapon level +1), `orbit_blades` (unlock at first pick, then weapon level +1), `arcane_power`
(+15 % damage), `swift_hands` (+12 % attack speed), `vitality`
(+20 max HP), `quick_feet` (+8 % move speed), `magnetism` (+25 % pickup radius). `max_level = 5` each.
Effects live in the `.tres` files: `weapon_node_name` names the player child to unlock or upgrade, `stat` and
`stat_bonus` go to `apply_stat_bonus()`. A new upgrade needs no script change.
The hero's start weapon is granted at the start of the run, so it is offered four times.
Offers: 3 random, no duplicates, skip maxed-out.

### Pictures of heroes, pets and items

- **One painted picture each** for heroes, pets, items, upgrades, ultra weapons, haven upgrades, maps, goals and HUD symbols: 256x256 webp
  with alpha, `icon` of the definition, in `assets/icons/` (`equipment/`, `ultra/`, `maps/map_<id>`, `goals/goal_<name>`).
- **Import size:** `process/size_limit` 192 for upgrades, ultras, haven and maps, 128 for goals and HUD symbols, none for heroes, pets and
  items. All upgrade pictures stay in memory during a run, so do not raise it without measuring.
- **Ultra weapons** repeat the motif of their weapon, bigger and glowing, in front of the spiked gold ring of `halo.gdshaderinc`. Only they
  have this ring.
- **Baked from shaders:** `tools/pictures/subjects/<name>.gdshader` models one subject as a distance field: `map(p)` returns distance and
  part, `relief()` the fine surface, `paint()` the material of a part. `FRAME` is centre and half size of the view, `FALLOFF` darkens a
  bust towards the bottom. Shared parts: `shapes` (forms, metal, leather, cloth, gems), `light` (warm key, cold rim), `heads`, `canine`,
  `hand`, `cuirass`, `boot`, `skull`, `heart`, `sword`, `dagger`, `axe`, `shard`, `bolt`, `flame`, `ember`, `meteor`, `spirit`, `fumes`,
  `lightning`, `orb`, `book`, `wing`, `halo`; `diorama` is the floating island, moon and dead tree of the map pictures.
- **Bake again:** run `tools/pictures/bake_pictures.tscn -- <names>` with real rendering (no names: all, about 2 minutes in software) and
  copy the files from `res://out/` to `assets/icons/`. Import: lossless, `mipmaps/generate=true`. Picture and shader have the same name.
- **Look rules:** serious, worn materials, muted colours and one accent colour per subject. It must be recognised at 24 px on a dark frame
  and on brown wood, by silhouette plus accent. No backdrop: the alpha channel is the silhouette of undiscovered treasures. No text.
- The project's `default_texture_filter` is linear with mipmaps, otherwise these pictures get grainy when drawn small. Pictures without
  mipmaps look exactly as before.
- Test: `tests/test_pictures.tscn` (own picture, size, mipmaps, silhouette, fills the frame, light and shadow).

### Start page town

- **Places are data:** one `TownPlaceDefinition` per building in `data/town/` (name, purpose, `target_scene`, tap area, sign,
  highlight mask, `notice`). `TownView` builds a `TownPlace` button for each, `sort_order` 0 gets the first focus. All areas are in
  pixels of the 1760x960 town picture. `main_menu.gd` maps a `notice` key (`new_items`, `new_pet`) to the text of the red badge.
- **Framing:** `TownFrame.fit(view_size, insets)` keeps the inner 1000x720 (`SAFE_AREA`) visible on every screen from 4:3 to
  21:9, also beside a notch, and fills the rest with town. Keep every sign and tap area inside `SAFE_AREA`.
- **The picture is baked, not live 3D:** the town is seen from high above (55 degrees down, no sky). `tools/town/` builds it from single stones, shingles and planks and renders it once
  with Forward+. The phone draws only 2D layers: `town.webp` (colour), `town_light.webp` (fire and window light, for the flicker),
  one `place_<id>.png` mask per building. Mist, smoke, sparks, crows and walkers are drawn on top. Walkers have no depth, so keep
  their straight ways (`TownWalker`) on open streets.
- **Layout:** `town_scene.gd` holds the buildings, houses and walls, `town_land.gd` the ground, streets, trails and river. Keep the
  buildings apart, none may hide another; 1 m is about 17.5 px across and 14 px in depth.
  `MARKED_HOUSES` turns an ordinary house into a place; ids go up to 26 in the mask bake. The market stalls are built last, so that nothing else moves.
- **Bake again** after changing `tools/town/`: run `tools/town/bake_town.tscn` with `--rendering-method forward_plus -- final`
  (without `final`: quick preview, `picture`: colour layer only) and `tools/town/bake_props.tscn`. Both write to `res://out/`; copy
  the files to `assets/town/` and the printed `PLACE` rectangles to `highlight_area`. Both webp files are imported as lossy.
- **Look rules for later restyling:** night, muted colours, cold moonlight against warm fire. Base colours: stone (0.40, 0.39, 0.38),
  timber (0.21, 0.15, 0.105), plaster (0.50, 0.45, 0.36), slate (0.20, 0.22, 0.26), oxblood cloth (0.36, 0.07, 0.06), brass
  (0.50, 0.38, 0.17); candle light (1.0, 0.56, 0.2), arcane light (0.32, 0.72, 0.78). Saturated colour only for light sources.
  No flat surfaces: every material has grain or pits, uneven brightness, worn edges, moss or a wet film
  (`town_surface.gdshader`). No two pieces are the same: vary size, tilt and shade, let roofs sag. Signs are dark wood with
  iron, a small brass name and a large cream purpose text; focus is a gold frame plus a glowing outline.

### Menus behind the town

- **Theme:** the seven menus and the boards of a run set `assets/menu/menu_theme.tres` as `theme` on their root. `CardBuilder` picks its
  variations. Define a new variation completely, otherwise the plain type of this theme wins. Text on parchment uses the inks of
  `Parchment`; on leather the `CardBuilder` colours. `tests/test_menu_look.tscn` checks both for a contrast of 4.5.
- **`BakedStyleBox`:** nine-slice of a baked picture; `border` in UI units, `overhang` (sign chains), `is_cropped_to_height` crops
  wood and leather instead of squashing them.
- **Rooms:** `scenes/ui/menu_room.tscn` with `texture = room_<menu>.webp`, one room per menu (gate, tavern, forge, kennel, mage study, notice
  board, desk). The vault of the boss treasures is loaded on opening and dropped on closing. Never preload a room or the theme in a
  script: they must be freed with the menu.
- **`MenuFrame`** centres the content (`max_width`) and keeps clear of notches. **`FadingScroll`** fades a list where it goes on, scrolls to the
  focused control and sets panels inside to `MOUSE_FILTER_PASS`, because a panel that stops the mouse also stops touch scrolling.
- **Bake again** after changing `tools/town/menu_*.gd`: run `tools/town/bake_menu_parts.tscn`, or `tools/town/bake_rooms.tscn` with
  `--rendering-method forward_plus -- <rooms> final`. Copy the webp files from `res://out/` to `assets/menu/` and keep them lossy
  (`compress/mode=1`, quality 0.88). A room is 1760x960 pixels; the outer 180 pixels and the top strip are what players see.

### Screens during a run

- **Two looks:** what is always visible (HUD, minimap, touch controls, waypoints, mission panel) uses `assets/hud/hud_theme.tres`: thin iron, dark
  and quiet, one atlas `assets/hud/hud.webp`, so it stays one texture. Keep it small and free of ornaments. Boards that pause the run
  (level-up, pause, result, loot) and the two banners use `assets/menu/menu_theme.tres` with `BoardTitleLabel` as title.
- A `CanvasLayer` has no theme: set `theme` on its child controls. Do not preload a run scene from a script with `class_name`, otherwise the
  menu theme stays in memory.
- **`BakedStyleBox.region`** cuts a part out of the atlas. Bake the atlas with `tools/town/bake_hud_parts.tscn --rendering-method forward_plus`,
  copy `res://out/hud.webp` to `assets/hud/` and keep it lossy without mipmaps.
- **`HealthBar`** beats with its heart and flashes its frame below 30 % life.
- **No hitch on level-up:** the three `UpgradeCard`s are pooled and `TextRehearsal` draws the board with all letters, almost invisible, during
  the first two frames of a run. Alpha must stay above 0.007, below that Godot skips drawing.
- **`StepBar`** draws the levels of an upgrade or pet as one control.
- Test: `tests/test_run_look.tscn` (all four sizes, notch left and right, fits, no overlaps, touch targets). `LayoutCheck` holds the shared rules.

## Ownership

| Agent | Owned files |
|---|---|
| A | `scenes/player/player.tscn`, `scenes/player/camera_rig.tscn`, `scripts/player/player.gd`, `scripts/player/camera_rig.gd`, `scripts/ui/touch_controls.gd`, `scripts/ui/safe_area.gd`, `scenes/ui/touch_controls.tscn`, `tests/test_player.tscn`, `tests/test_touch_controls.tscn` |
| B | `scenes/enemies/skeleton.tscn`, `scenes/enemies/goblin.tscn`, `scenes/enemies/zombie.tscn`, `scenes/enemies/skeleton_champion.tscn`, `scenes/enemies/shadow_bat.tscn`, `scenes/enemies/skeleton_warlord.tscn`, `scenes/enemies/xp_crystal.tscn`, `scenes/enemies/enemy_spawner.tscn`, `scenes/bosses/forest_king.tscn`, `scripts/enemies/enemy.gd`, `scripts/progression/xp_crystal.gd`, `scripts/managers/enemy_spawner.gd`, `scripts/managers/straggler_return.gd`, `scripts/bosses/boss.gd`, `data/enemies/*`, `tests/test_enemies.tscn`, `tests/test_enemy_variety.tscn`, `tests/test_elites.tscn`, `tests/test_boss.tscn`, `tests/test_miniboss.tscn`, `tests/test_straggler_return.tscn` |
| C | `scenes/weapons/magic_bolt.tscn`, `scenes/weapons/weapon_pivot.tscn`, `scenes/weapons/fireball.tscn`, `scenes/weapons/fireball_weapon.tscn`, `scenes/weapons/orbit_blades.tscn`, `scripts/weapons/magic_bolt.gd`, `scripts/weapons/weapon_manager.gd`, `scripts/weapons/fireball.gd`, `scripts/weapons/fireball_weapon.gd`, `scripts/weapons/orbit_blades.gd`, `data/weapons/*`, `tests/test_weapons.tscn`, `tests/test_fireball.tscn`, `tests/test_orbit_blades.tscn` |
| D | `scripts/managers/run_manager.gd`, `scripts/managers/save_manager.gd`, `scripts/progression/upgrade_system.gd`, `scripts/progression/permanent_upgrade_catalog.gd`, `scripts/progression/character_catalog.gd`, `scripts/quests/*`, `scripts/managers/audio_manager.gd`, `data/upgrades/*`, `data/haven/*`, `data/characters/*`, `data/quests/*`, `scenes/main_menu/main_menu.tscn`, `scenes/haven/haven.tscn`, `scenes/heroes/heroes.tscn`, `scenes/quests/*`, `scenes/settings/*`, `scripts/ui/main_menu.gd`, `scripts/ui/haven.gd`, `scripts/ui/heroes.gd`, `scripts/ui/quests.gd`, `scripts/ui/settings.gd`, `scenes/ui/hud.tscn`, `scenes/ui/pause_menu.tscn`, `scenes/ui/level_up_screen.tscn`, `scenes/ui/upgrade_card.tscn`, `scripts/ui/upgrade_card.gd`, `scenes/ui/game_over_screen.tscn`, `scripts/ui/hud.gd`, `scripts/ui/pause_menu.gd`, `scripts/ui/level_up_screen.gd`, `scripts/ui/game_over_screen.gd`, `tests/test_ui.tscn`, `tests/test_pause_menu.tscn`, `tests/test_game_over.tscn`, `tests/test_save_manager.tscn`, `tests/test_gold_rewards.tscn`, `tests/test_main_menu.tscn`, `tests/test_haven.tscn`, `tests/test_heroes.tscn`, `tests/test_quests.tscn`, `tests/test_settings.tscn` |
| Orchestrator | `project.godot`, `scenes/game/game.tscn`, `scripts/game/game.gd`, `docs/`, `assets/audio/*`, `tests/test_audio.tscn`, `tests/game_smoke.tscn`, `scenes/game/pine.tscn`, `scenes/game/oak.tscn`, `scenes/game/dead_tree.tscn`, `scenes/game/boulder.tscn`, `scripts/game/ground_cover.gd`, `scripts/game/endless_map.gd`, `tests/test_endless_map.tscn` |

Integration is the orchestrator's job: `game.tscn` instantiates the player, camera rig, spawners, HUD,
pause menu, level-up screen, touch controls and the upgrade system. The main menu opens the Heroes,
Quests, Haven and Settings screens. Game start begins a fresh run, starts quest tracking, applies the selected
character and then the saved permanent upgrades. `AudioManager` reacts to run/quest/level signals and
gameplay events without its own start call, and applies saved audio settings through `SaveManager`.

## Materials and smithy: `scripts/gathering/`, `scripts/equipment/smithy.gd`

- **Materials:** `data/materials/*.tres` (`CraftingMaterialDefinition`), listed by `MaterialCatalog`. The save file keeps them
  under `materials`: `SavedMaterials.get_amount()`, `stage()`, `can_pay()`, `pay(gold, materials)` (all or nothing).
- **Expedition:** a map with `expedition_seconds > 0` has no final boss and no endless mode. Reaching the time wins the run and pays
  `victory_gold`. It counts neither as best run nor as boss victory, but opens the next difficulty of this map.
- **`ResourceNode`** (`scenes/gathering/`) is a `Breakable`. Standing within `harvest_reach` hits it every `seconds_per_hit`; shots and dashes
  work too. It drops `amount` × `DifficultyDefinition.material_mult` and is in group `resource_<material id>` (minimap) until it breaks.
- **`MaterialPouch`** (group `material_pouch`, in `game.tscn`) counts the run and stages every pickup at once, so death or quitting loses nothing.
- **`Smithy`:** `craft(recipe, slot, set)` and `upgrade(item)` check and pay a `MaterialPrice`. Recipes: `data/smithy/recipes/`, one per rarity.
  Upgrade cost: `data/smithy/upgrade_price.tres`. `EquipmentItem.level` goes to 10, each level adds 10 % of the base values.
- **Screens:** `scenes/smithy/smithy.tscn` opens from the equipment screen. `MaterialCounter` in the HUD shows only on expeditions.
- The mini-boss gets the `EnemyDefinition` of its map, so one scene can have another strength per map.
- Tests: `tests/test_gathering.tscn`, `tests/test_smithy.tscn`.

## Runes: `scripts/runes/`, `data/runes/`

- **Data:** `data/runes/<kind>_<tier>.tres` (`RuneDefinition`: `id`, `stat`, `value`, `tier`, `gold`, `materials`, `icon`). Six kinds in three
  tiers; the kind is the `stat`. Tiers of a kind share one picture. `RuneCatalog` lists them: `definitions`, `get_definition(id)` (null for
  unknown ids), `get_tiers()`, `get_of_tier(tier)`. `EquipmentCatalog.describe_rune(rune)` gives the bonus as text.
- **`RunePouch`** (static, saved as `runes`) holds the runes that are not in an item. `add(rune_id, amount)`, `get_amount(rune_id)` and
  `take(rune_id) -> bool` (one rune, false if there is none). **`add` and `take` only change the memory; the caller saves.** To sell a rune for
  gold, check `price.is_affordable()`, call `RunePouch.add()` and then `price.pay()`, which saves both together.
- **Sockets:** `EquipmentRarityDefinition.rune_sockets`. `EquipmentItem.runes` lists the rune ids, saved as `runes` with the item. They follow
  the item to other heroes. Only runes that are known, have a socket and are the first of their kind count (`get_active_runes(item)`).
  Unknown or surplus runes have no effect, but stay and can be taken out. Game versions from before the runes drop them from the items.
- **Bonus:** `EquipmentCatalog.get_values(item)` is `item.stats` plus runes. Totals, comparison, „Beste anlegen“ and the hero in a run use it.
  `item.stats` never contains runes, so levels do not raise them.
- **`RuneSmith`** crafts, inserts and removes, each with exactly one save. It uses the discount of the city smithy. A replaced rune, the runes of
  a sold item and those of an item that no longer fits into the bag return to the pouch. Nothing destroys a rune.
- **Screen:** tab „Runen“ of the smithy (`scenes/smithy/rune_workshop.tscn`). Values are shown with one decimal place everywhere,
  because runes are smaller than one percent.
- **Pictures:** the signs are invented. Do not replace them with historical runes, as several of them are used as extremist symbols.
- **Strength** (calculated, 200 random sets of six legendary items at +10 per case): twelve runes of tier III give 20 to 24 % more damage
  or 23 to 27 % more toughness when all go into one of them, and 9 to 14 % overall (geometric mean of both) in every mix. Tier I gives
  3 to 6 % overall.
- **Price:** twelve runes of tier III cost 18000 gold, 5400 stone and 300 crystal, 30 % less with the finished smithy of the city.
- Test: `tests/test_runes.tscn`.

## City defence: `scripts/defence/`, `scenes/defence/`, `data/turrets/`, map `city_gate`

- **Data on the map:** `MapDefinition.is_defence` (no endless mode, no shrines, missions, chests or returning stragglers), `overlay` (a scene
  that `game.gd` adds above the HUD) and `victory_materials` (paid once by `MaterialPouch` on a victory, times `material_mult`).
  Nothing asks for the id of the map. Waves, pauses and enemies are `data/waves/siege/` and `data/enemies/siege/`.
- **Lanes:** if a map has nodes in group `enemy_entries`, regular enemies, mini-boss and boss arrive at a random one of them. Without them they
  arrive around the hero as before.
- **`DefenceTarget`** (Node3D, group `defence_targets`) is everything besides the hero that enemies may attack, the gate and the soldiers:
  `take_damage(amount)` (applies the damage factor of the difficulty), `is_alive()`, `health`, `restore()`, `get_nearest_point(from)`, signals
  `health_changed(current, maximum)`, `damaged`, `fallen`; exports `max_health`, `half_width` (long targets like the gate are attacked along
  their local x axis) and `notice_distance` (enemies further away ignore it). A fallen target is ignored, not removed.
- **`TargetChoice`** (one per enemy and boss) decides four times a second: the hero within 5 m (kept up to 8 m), otherwise the nearest living target
  that notices, otherwise the hero. Enemies stop in front of a target. Area attacks of bosses hit the hero and every target inside once.
- **`CityGate`** (group `city_gate`) ends the run with `RunManager.end_run(false)` when it falls. `RunManager.defeat_title` names the reason.
- **Muster area:** eight `Marker3D` in group `muster_places` in front of the gate, in the order in which they should be filled. Nothing solid may
  stand there. The `Garrison` fills them.
- **Turrets** are data: `TurretDefinition` (price per level, damage, `seconds_per_shot`, reach, model) with a `ShotDefinition` (model, speed, arc,
  `blast_radius`, `chill_stacks`) that `DefenceShot` flies. A `TurretSite`
  has a fixed `id`, is open only while `is_resting()` and always solid. **Do not rename the ids**, they are in the save file.
  `TurretYard` checks, pays and saves once: `build(site, turret)` raises the level or changes the kind, which refunds everything that was paid
  for the old turret at current prices. Turrets cannot be attacked and stay after every run.
- **Save:** `turrets` = `{site: {"kind": ..., "level": ...}}`, read through `SavedTurrets`. Unknown kinds stay in the save file and block only their site.
- **HUD:** `defence_hud.tscn` shows the gate, the button at a site (key E) and `turret_board.tscn`. `SiegeReport` writes wave, enemies left and countdown.
- **Models:** `tools/build_stonework.gd -- <name>` builds only the named pieces.
- Tests: `tests/test_city_defence.tscn`, `tests/test_defence_targets.tscn`, `tests/test_turrets.tscn`.

### Balance of the city defence (simulated on 2027-01-01)

- A simple bot (mage, dodges and dashes, picks random cards) played the final values, ten runs per case on normal. Without upgrades and turrets it won 0
  of 10 and died or lost the gate after about 4 minutes; with six turrets of level 2 it won 8. With a few upgrades and common gear and three
  turrets of level 2 it won 4, with medium gear 3 without turrets and 9 with three turrets of level 2, with strong gear 9 without turrets.
- On hard, medium gear and six turrets of level 3 won 4 of 4. On nightmare, strong gear and six turrets of level 5 won 4 of 4. A victory takes 7 to 8 minutes.
- Nobody has played the map by hand yet, so real results may differ. Turning `difficulty` and `spawn_interval` of `data/waves/siege/` changes the strength most.

## Army: `scripts/army/`, `scenes/army/`, `data/troops/`, barracks in `data/city/barracks.tres`

- **Barracks:** a city building with `CityBuildingDefinition.soldier_counts` (number of soldiers per level, 2 to 8). `City.get_soldier_count()` and
  `City.get_soldier_level()` read it. Its card in the city opens `scenes/barracks/barracks.tscn` as soon as it is built.
- **Troops are data:** `TroopDefinition` (health and damage per level, `seconds_per_strike`, `reach`, `guard_distance`, `first_post`, `scene_path`, `shot`).
  A troop with a `shot` (`ShotDefinition`, shared with the turrets) fights from afar. Troops have the level of the barracks.
- **`Army`** splits the soldiers between the kinds: `get_count(troop)`, `can_add(troop)`, `add(troop)` (takes one from the largest other kind,
  free, saved at once). Saved as `army` = `{troop id: wished number}`. When the barracks grow, the same proportion is kept;
  without a choice the split is even. Unknown kinds stay in the save and are ignored.
- **`Garrison`** is a node in the map scene, so an army exists only where a map has one (`city_gate`). It puts a soldier on each place of the group
  `muster_places`, each kind from its `first_post` on, and brings everybody back with full health on `WaveManager.rest_started`.
- **`Soldier`** is a `DefenceTarget`. He attacks the nearest enemy within `guard_distance` of his post and returns to it. Swordsmen go to meet enemies,
  archers stay. Soldiers have no collision, so they never block the hero; they walk around turrets and keep apart. Enemies notice them
  within 4 m. Group `soldiers` holds only those who stand. Nothing is ever lost or paid twice.
- Tests: `tests/test_army.tscn` (barracks, split, save, screens), `tests/test_soldiers.tscn` (fighting, falling, returning, maps).

### Balance of the army (simulated on 2027-01-01)

- The bot of the city defence, ten runs per case on normal with an even split. Won without army / with barracks of level 3 / level 10:
  no upgrades and no turrets 0 / 0 / 4, with three turrets of level 1 0 / 1 / 8, with six of level 2 8 / 7 / 10; few upgrades, common gear and
  three turrets of level 2 4 / 9 / 10; medium gear without turrets 3 / 6 / 10, with three of level 2 9 / 10 / 10; strong gear 9 / 10 / 10.
- **The army does not win alone:** with the complete army and no turrets a hero who never moves lost 10 of 10 (no upgrades, medium gear). An invulnerable
  hero who stands aside and does no damage lost the gate in 15 of 15 runs after 5 to 6 minutes, with every split; without army after one minute.
- A standing hero with strong gear still shoots: he won 3 of 10 on normal without army and 9 of 10 with the complete one, 4 on hard and 1 on nightmare.
- All levels of the barracks cost 8250 gold, 1320 wood, 1320 stone, 660 ore and 140 leather. The projection of the city above does not include them.

## Market: `scripts/market/`, `data/market/`

- **Data:** `data/market/market.tres` (`MarketDefinition`: number of offers, weights and gold prices per rarity and rune tier, `exchange_loss`) and
  `data/market/bundles/*.tres` (`MaterialBundleDefinition`). A new bundle needs only a `.tres` file, a new rarity or rune tier a weight and a price.
- **`Market`** shows the offers of the day: two pieces of gear for different slots, two different runes and two bundles of different materials.
  They are drawn once per day (UTC), saved at once under `market` (`SavedMarket`: `day`, `offers`) and never drawn again that day.
  `buy(offer)` pays, hands over and marks the offer with exactly one save. A full bag blocks gear instead of selling it.
- **Changed clock:** only a day later than the saved one brings new offers. After a clock far in the future the saved day is pulled back to
  tomorrow. The offers stay the same, but nobody waits for longer than two days. Tests hand their own clock to `Market.new(inventory, clock)`.
- **`MarketShelf`** draws the offers and turns a saved offer (`item`, `rune` or `bundle`) into a `MarketOffer`. Prices always come from the data, not from
  the save. Offers with unknown content are hidden and stay in the save.
- **`MaterialExchange`** swaps materials by `CraftingMaterialDefinition.trade_value` (wood and stone 2, ore 3, leather and herbs 12, crystal 20).
  The trader gives half of the value back, so every way round through several materials loses at least half.
- **No way to earn gold:** materials and runes cannot be sold for gold. Gear costs 6 to 15 times its sell price, and crafting costs more gold than the
  piece brings, even with the finished smithy of the city. `tests/test_market.tscn` checks this; keep it that way when prices change.
- **Prices:** runes cost three times the gold of crafting them, but no stone or crystal. Buying everything costs about 7000 gold a day on average
  (calculated); a run on nightmare brings about 3400 in the simulation.
- The screen `scenes/market/market.tscn` opens from the market in the town. Swapping everything asks first (`ConfirmButton`).
- Test: `tests/test_market.tscn`.

## City: `scripts/city/city.gd`, `data/city/`

- **Buildings are data:** `CityBuildingDefinition` (price, `produced` material with `hourly_amount_per_level`, `storage_hours_per_level`,
  `smithy_discount_per_level`, `soldier_counts`). A new building needs only a `.tres` file and a picture.
- **`City`** reads and writes the save file through `SavedCity` (`city_levels`, `city_collections` = unix time when the current store was started).
  Nothing runs in the background: `get_waiting()` calculates the goods from the time that has passed, up to `get_storage()`.
- `collect_all()` keeps started work, `build()` collects first, so nothing is lost. Setting the clock back restarts the work at the new time.
- Tests hand their own clock to `City.new(clock)`. `Smithy` reads the discount once when it is created.
- **Sources:** the city makes wood, stone and ore. Leather (`EnemyDefinition.dropped_material`), herbs and crystal come only from the valley.
- The screen `scenes/city/city.tscn` opens from the town hall. Its badge appears when a store is a quarter full.
- Tests: `tests/test_city.tscn`, `tests/test_gathering.tscn`, `tests/test_expedition.tscn`.

### Balance of valley, city and smithy (simulated on 2027-01-01)

- A simple bot played the valley on the final waves: without upgrades it survives about 4 of 10 runs, with a few upgrades and common gear
  6 of 8, with medium gear on normal and hard and with strong gear on nightmare all of 3 each. Collected material is kept after a death.
- A calculated projection (not played) with three valley runs a day: first building on day 1, city finished after about 12 days,
  six legendary items at +10 after about 21. With one run a day: about 23 and 39 days.
- The city delivers a little more than half of the wood and ore and about three quarters of the stone.
- Once the city is finished, stone and gold pile up. Runes are the use for both.
