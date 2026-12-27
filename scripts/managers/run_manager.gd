extends Node
## Autoload "RunManager": run state, XP/level progression and run statistics.

const RUN_DURATION: float = 600.0

signal xp_changed(current: float, needed: float)
signal level_changed(level: int)
signal elapsed_changed(seconds: float)
signal kills_changed(kills: int)
signal gold_changed(gold: int)
signal leveled_up(new_level: int)
signal run_started
signal run_ended(stats: Dictionary)
signal run_won(stats: Dictionary)
signal run_aborted
signal achievement_unlocked(title: String)

const ACHIEVEMENT_FIRST_KILL := "Erster Kill"
const ACHIEVEMENT_KILLS_50 := "50 Kills"
const ACHIEVEMENT_KILLS_150 := "150 Kills"
const ACHIEVEMENT_LEVEL_5 := "Level 5"
const ACHIEVEMENT_LEVEL_10 := "Level 10"
const ACHIEVEMENT_HALF_RUN := "5 Minuten überlebt"
const ACHIEVEMENT_BOSS := "Waldkönig besiegt"

const GOLD_PER_KILL: int = 2
const GOLD_PER_LEVEL: int = 5
const GOLD_PER_MINUTE: int = 5
const GOLD_VICTORY_BONUS: int = 50

var elapsed: float = 0.0
var level: int = 1
var xp: float = 0.0
var xp_to_next: float = 10.0
var kills: int = 0
var gold: int = 0
var run_active: bool = false
var victory: bool = false
var achievements: Array[String] = []

## Level-ups that still need a card choice (supports multiple queued levels).
var pending_level_ups: int = 0
var level_up_active: bool = false

var _elapsed_emit_accumulator: float = 0.0


func _process(delta: float) -> void:
	if not run_active:
		return

	elapsed += delta
	if elapsed >= RUN_DURATION * 0.5:
		_unlock_achievement(ACHIEVEMENT_HALF_RUN)
	_refresh_gold_preview()
	_elapsed_emit_accumulator += delta
	if _elapsed_emit_accumulator >= 0.1:
		_elapsed_emit_accumulator = 0.0
		elapsed_changed.emit(elapsed)


func start_run() -> void:
	elapsed = 0.0
	level = 1
	xp = 0.0
	xp_to_next = xp_for_level(level)
	kills = 0
	gold = 0
	victory = false
	achievements.clear()
	pending_level_ups = 0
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
	level_up_active = false
	get_tree().paused = false
	if was_active:
		run_aborted.emit()


func end_run(won: bool = false) -> void:
	if not run_active:
		return

	if elapsed >= RUN_DURATION * 0.5:
		_unlock_achievement(ACHIEVEMENT_HALF_RUN)
	if won:
		_unlock_achievement(ACHIEVEMENT_BOSS)

	var final_gold := calculate_gold_reward(won)
	if final_gold != gold:
		gold = final_gold
		gold_changed.emit(gold)

	run_active = false
	victory = won
	level_up_active = false
	pending_level_ups = 0
	# Freeze the game world on game over.
	get_tree().paused = true

	var stats := {
		"time": elapsed,
		"kills": kills,
		"level": level,
		"gold": gold,
		"victory": victory,
		"achievements": achievements.duplicate(),
	}
	if victory:
		run_won.emit(stats)
	else:
		run_ended.emit(stats)


func time_left() -> float:
	return maxf(0.0, RUN_DURATION - elapsed)


func add_xp(amount: float) -> void:
	if not run_active or amount <= 0.0:
		return

	xp += amount
	var gained_level := false
	while xp >= xp_to_next:
		xp -= xp_to_next
		level += 1
		xp_to_next = xp_for_level(level)
		pending_level_ups += 1
		gained_level = true
		if level == 5:
			_unlock_achievement(ACHIEVEMENT_LEVEL_5)
		if level == 10:
			_unlock_achievement(ACHIEVEMENT_LEVEL_10)

	_refresh_gold_preview()
	xp_changed.emit(xp, xp_to_next)
	if gained_level:
		level_changed.emit(level)
		_open_next_level_up()


func register_kill() -> void:
	if not run_active:
		return
	kills += 1
	if kills == 1:
		_unlock_achievement(ACHIEVEMENT_FIRST_KILL)
	if kills == 50:
		_unlock_achievement(ACHIEVEMENT_KILLS_50)
	if kills == 150:
		_unlock_achievement(ACHIEVEMENT_KILLS_150)
	_refresh_gold_preview()
	kills_changed.emit(kills)


func calculate_gold_reward(won: bool = false) -> int:
	var minutes := int(elapsed / 60.0)
	var reward := (
		kills * GOLD_PER_KILL
		+ maxi(0, level - 1) * GOLD_PER_LEVEL
		+ minutes * GOLD_PER_MINUTE
	)
	if won:
		reward += GOLD_VICTORY_BONUS
	return maxi(0, reward)


func xp_for_level(target_level: int) -> float:
	return 5.0 + 5.0 * float(target_level)


func _refresh_gold_preview() -> void:
	var reward := calculate_gold_reward()
	if reward == gold:
		return
	gold = reward
	gold_changed.emit(gold)


func has_pending_level_up() -> bool:
	return pending_level_ups > 0


func consume_level_up() -> void:
	level_up_active = false
	get_tree().paused = false
	if pending_level_ups > 0:
		call_deferred("_open_next_level_up")


func _unlock_achievement(title: String) -> void:
	if title in achievements:
		return
	achievements.append(title)
	achievement_unlocked.emit(title)


func _open_next_level_up() -> void:
	if not run_active or level_up_active or pending_level_ups <= 0:
		return

	level_up_active = true
	pending_level_ups -= 1
	get_tree().paused = true
	leveled_up.emit(level)
