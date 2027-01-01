extends Node

signal xp_changed(current: float, needed: float)
signal level_changed(level: int)
signal elapsed_changed(seconds: float)
signal kills_changed(kills: int)
signal gold_changed(gold: int)
signal leveled_up(new_level: int)
signal boss_reward_opened
signal run_started
signal run_ended(stats: Dictionary)
signal run_won(stats: Dictionary)
signal run_aborted
signal endless_started
signal achievement_unlocked(title: String)

const RUN_DURATION: float = 600.0
const ELAPSED_SIGNAL_INTERVAL := 0.1
const SECONDS_PER_MINUTE := 60.0
const BASE_XP_PER_LEVEL := 5.0
const EXTRA_XP_PER_LEVEL := 5.0

const KILL_ACHIEVEMENTS := {1: "Erster Kill", 50: "50 Kills", 150: "150 Kills"}
const LEVEL_ACHIEVEMENTS := {5: "Level 5", 10: "Level 10"}
const ACHIEVEMENT_HALF_RUN := "5 Minuten überlebt"

const GOLD_PER_KILL: int = 2
const GOLD_PER_LEVEL: int = 5
const GOLD_PER_MINUTE: int = 5
const ENDLESS_HEALTH_GROWTH := 1.25
const ENDLESS_DAMAGE_GROWTH := 0.1
const DEFAULT_BONUSES := {&"gold_mult": 1.0, &"xp_mult": 1.0, &"rerolls": 0.0, &"start_levels": 0.0}
const HERO_FELL := "Du bist gefallen"

var map: MapDefinition = load("res://data/maps/cursed_forest.tres")
var difficulty: DifficultyDefinition = load("res://data/difficulties/normal.tres")
var endless: bool = false
var elapsed: float = 0.0
var level: int = 1
var xp: float = 0.0
var xp_to_next: float = 10.0
var kills: int = 0
var gold: int = 0
var run_active: bool = false
var victory: bool = false
var defeat_title: String = HERO_FELL
var achievements: Array[String] = []

var pending_level_ups: int = 0
var pending_boss_rewards: int = 0
var level_up_active: bool = false

var _bonus_gold: int = 0
var _endless_start: float = 0.0
var _paid_gold: int = 0
var _counted_kills: int = 0
var _bonuses: Dictionary = DEFAULT_BONUSES.duplicate()
var _elapsed_emit_accumulator: float = 0.0


func _process(delta: float) -> void:
	if not run_active:
		return

	elapsed += delta
	_check_half_run_achievement()
	_refresh_gold_preview()
	_elapsed_emit_accumulator += delta
	if _elapsed_emit_accumulator >= ELAPSED_SIGNAL_INTERVAL:
		_elapsed_emit_accumulator = 0.0
		elapsed_changed.emit(elapsed)
	if map.is_expedition() and elapsed >= map.expedition_seconds:
		end_run(true)


func start_run() -> void:
	elapsed = 0.0
	level = 1
	xp = 0.0
	xp_to_next = xp_for_level(level)
	kills = 0
	gold = 0
	victory = false
	defeat_title = HERO_FELL
	achievements.clear()
	_bonus_gold = 0
	_paid_gold = 0
	_counted_kills = 0
	endless = false
	_bonuses = DEFAULT_BONUSES.duplicate()
	pending_level_ups = 0
	pending_boss_rewards = 0
	level_up_active = false
	run_active = true
	get_tree().paused = false

	xp_changed.emit(xp, xp_to_next)
	level_changed.emit(level)
	elapsed_changed.emit(elapsed)
	kills_changed.emit(kills)
	gold_changed.emit(gold)
	run_started.emit()


func abort_run() -> void:
	var was_active := run_active
	run_active = false
	victory = false
	pending_level_ups = 0
	pending_boss_rewards = 0
	level_up_active = false
	get_tree().paused = false
	if was_active:
		run_aborted.emit()


func end_run(won: bool = false) -> void:
	if not run_active:
		return

	_check_half_run_achievement()
	if won:
		_unlock_achievement(map.victory_achievement)
	_update_gold(calculate_gold_reward(won))

	run_active = false
	victory = won
	level_up_active = false
	pending_level_ups = 0
	pending_boss_rewards = 0
	get_tree().paused = true

	if victory:
		run_won.emit(get_run_stats())
	else:
		run_ended.emit(get_run_stats())


func start_endless() -> void:
	if not victory or run_active or not map.has_endless():
		push_error("RunManager: endless mode needs a won run")
		return
	endless = true
	victory = false
	_endless_start = elapsed
	_paid_gold = gold
	_counted_kills = kills
	_bonus_gold += roundi(map.victory_gold * _get_gold_factor())
	run_active = true
	get_tree().paused = false
	endless_started.emit()


func get_endless_minutes() -> float:
	return (elapsed - _endless_start) / SECONDS_PER_MINUTE if endless else 0.0


func get_health_factor() -> float:
	return difficulty.health_mult * pow(ENDLESS_HEALTH_GROWTH, get_endless_minutes())


func get_damage_factor() -> float:
	return difficulty.damage_mult * (1.0 + ENDLESS_DAMAGE_GROWTH * get_endless_minutes())


func get_run_stats() -> Dictionary:
	return {
		"time": elapsed,
		"kills": kills - _counted_kills,
		"level": level,
		"gold": gold - _paid_gold,
		"victory": victory,
		"endless": endless,
		"expedition": map.is_expedition(),
		"map": map.id,
		"difficulty_rank": difficulty.rank,
		"achievements": achievements.duplicate(),
	}


func time_left() -> float:
	return maxf(0.0, RUN_DURATION - elapsed)


func get_expedition_time_left() -> float:
	return maxf(0.0, map.expedition_seconds - elapsed)


func add_xp(amount: float) -> void:
	if not run_active or amount <= 0.0:
		return

	xp += amount * float(_bonuses[&"xp_mult"])
	var gained_level := false
	while xp >= xp_to_next:
		xp -= xp_to_next
		_gain_level()
		gained_level = true

	_refresh_gold_preview()
	xp_changed.emit(xp, xp_to_next)
	if gained_level:
		level_changed.emit(level)
		_open_next_level_up()


func add_level_share(share: float) -> void:
	add_xp(xp_to_next * share / float(_bonuses[&"xp_mult"]))


func add_bonus_gold(amount: int) -> void:
	_bonus_gold += amount
	_refresh_gold_preview()


func apply_stat_bonus(stat: StringName, value: float) -> void:
	if not _bonuses.has(stat):
		push_error("RunManager: unknown run bonus '%s'" % stat)
		return
	_bonuses[stat] += value


func grant_start_levels() -> void:
	var count := int(_bonuses[&"start_levels"])
	if not run_active or count <= 0:
		return
	for i in count:
		_gain_level()
	_refresh_gold_preview()
	xp_changed.emit(xp, xp_to_next)
	level_changed.emit(level)
	_open_next_level_up()


func get_rerolls_left() -> int:
	return int(_bonuses[&"rerolls"])


func use_reroll() -> bool:
	if get_rerolls_left() <= 0:
		return false
	_bonuses[&"rerolls"] -= 1.0
	return true


func _gain_level() -> void:
	level += 1
	xp_to_next = xp_for_level(level)
	pending_level_ups += 1
	if LEVEL_ACHIEVEMENTS.has(level):
		_unlock_achievement(LEVEL_ACHIEVEMENTS[level])


func register_kill() -> void:
	if not run_active:
		return
	kills += 1
	if KILL_ACHIEVEMENTS.has(kills):
		_unlock_achievement(KILL_ACHIEVEMENTS[kills])
	_refresh_gold_preview()
	kills_changed.emit(kills)


func calculate_gold_reward(won: bool = false) -> int:
	var minutes := int(elapsed / SECONDS_PER_MINUTE)
	var reward := (
		kills * GOLD_PER_KILL + maxi(0, level - 1) * GOLD_PER_LEVEL + minutes * GOLD_PER_MINUTE
	)
	if won:
		reward += map.victory_gold
	return maxi(0, roundi(reward * _get_gold_factor()) + _bonus_gold)


func _get_gold_factor() -> float:
	return float(_bonuses[&"gold_mult"]) * difficulty.gold_mult


func xp_for_level(target_level: int) -> float:
	return BASE_XP_PER_LEVEL + EXTRA_XP_PER_LEVEL * float(target_level)


func _refresh_gold_preview() -> void:
	_update_gold(calculate_gold_reward())


func _update_gold(value: int) -> void:
	if value == gold:
		return
	gold = value
	gold_changed.emit(gold)


func _check_half_run_achievement() -> void:
	if elapsed >= RUN_DURATION * 0.5:
		_unlock_achievement(ACHIEVEMENT_HALF_RUN)


func has_pending_level_up() -> bool:
	return pending_level_ups > 0 or pending_boss_rewards > 0


func grant_boss_reward() -> void:
	if not run_active:
		return
	pending_boss_rewards += 1
	_open_next_level_up()


func consume_level_up() -> void:
	level_up_active = false
	get_tree().paused = false
	if has_pending_level_up():
		call_deferred("_open_next_level_up")


func _unlock_achievement(title: String) -> void:
	if title in achievements:
		return
	achievements.append(title)
	achievement_unlocked.emit(title)


func _open_next_level_up() -> void:
	if not run_active or level_up_active or not has_pending_level_up():
		return

	level_up_active = true
	get_tree().paused = true
	if pending_boss_rewards > 0:
		pending_boss_rewards -= 1
		boss_reward_opened.emit()
		return
	pending_level_ups -= 1
	leveled_up.emit(level)
