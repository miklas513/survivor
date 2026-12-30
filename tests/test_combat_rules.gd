extends Node3D

const PLAYER_SCENE := preload("res://scenes/player/player.tscn")
const SKELETON_SCENE := preload("res://scenes/enemies/skeleton.tscn")
const BOSS_SCENE := preload("res://scenes/bosses/forest_king.tscn")
const DUMMY_PLAYER := preload("res://tests/helpers/dummy_player.gd")
const HARD: DifficultyDefinition = preload("res://data/difficulties/hard.tres")
const HIT := 20.0
const HIT_PROTECTION_FRAMES := 30
const DASH_FRAMES := 9
const MARGIN_FRAMES := 3
const TOUCH_DISTANCE := Vector3(0.0, 0.0, 0.5)

var _failures: Array[String] = []


func _ready() -> void:
	await _check_armor()
	await _check_difficulty_damage()
	await _check_hit_protection()
	await _check_dash_protection()
	await _check_contact_rhythm(SKELETON_SCENE)
	await _check_contact_rhythm(BOSS_SCENE)
	if _failures.is_empty():
		print("TEST_COMBAT_RULES OK")
	else:
		push_error("TEST_COMBAT_RULES FAILED: " + ", ".join(_failures))
	get_tree().quit(0 if _failures.is_empty() else 1)


func _check_armor() -> void:
	for case: Array in [[0.0, 20.0], [0.25, 15.0], [0.6, 8.0], [5.0, 8.0]]:
		var player := await _add_player()
		player.call("apply_stat_bonus", &"armor", case[0])
		var lost := _hit(player)
		_expect_number(lost, case[1], "damage with %.2f armor" % case[0])
		await _remove(player)


func _check_difficulty_damage() -> void:
	var usual := RunManager.difficulty
	RunManager.difficulty = HARD
	var player := await _add_player()
	_expect_number(_hit(player), HIT * HARD.damage_mult, "damage on hard")
	RunManager.difficulty = usual
	await _remove(player)


func _check_hit_protection() -> void:
	var player := await _add_player()
	_expect_number(_hit(player), HIT, "first hit")
	_expect_number(_hit(player), 0.0, "second hit in the same moment")
	await _wait(HIT_PROTECTION_FRAMES - MARGIN_FRAMES)
	_expect_number(_hit(player), 0.0, "hit just before the protection ends")
	await _wait(MARGIN_FRAMES * 2)
	_expect_number(_hit(player), HIT, "hit after the protection")
	await _remove(player)


func _check_dash_protection() -> void:
	var player := await _add_player()
	player.call("try_dash")
	_expect_number(_hit(player), 0.0, "hit at the start of a dash")
	await _wait(DASH_FRAMES - MARGIN_FRAMES)
	_expect_number(_hit(player), 0.0, "hit during a dash")
	var health: float = player.get("health")
	player.call("suffer", HIT)
	_expect_number(health - float(player.get("health")), 0.0, "ground damage during a dash")
	await _wait(MARGIN_FRAMES * 2)
	_expect_number(_hit(player), HIT, "hit after a dash")
	await _remove(player)


func _check_contact_rhythm(scene: PackedScene) -> void:
	var hero := Node3D.new()
	hero.set_script(DUMMY_PLAYER)
	add_child(hero)
	var enemy := scene.instantiate() as Node3D
	enemy.set("auto_attack", false)
	enemy.position = TOUCH_DISTANCE
	add_child(enemy)
	var damage: float = enemy.get("contact_damage")
	var interval_frames := roundi(
		float(enemy.get("contact_interval")) * Engine.physics_ticks_per_second
	)
	await _wait(MARGIN_FRAMES)
	_expect_number(hero.get("damage_taken"), damage, "%s hits at first touch" % enemy.name)
	await _wait(interval_frames - MARGIN_FRAMES * 2)
	_expect_number(hero.get("damage_taken"), damage, "%s waits between hits" % enemy.name)
	await _wait(MARGIN_FRAMES * 2)
	_expect_number(hero.get("damage_taken"), damage * 2.0, "%s hits again" % enemy.name)
	enemy.free()
	await _remove(hero)


func _add_player() -> Node3D:
	var player := PLAYER_SCENE.instantiate() as Node3D
	add_child(player)
	await get_tree().physics_frame
	return player


func _remove(node: Node) -> void:
	node.free()
	await get_tree().physics_frame


func _hit(player: Node3D) -> float:
	var health: float = player.get("health")
	player.call("take_damage", HIT)
	return health - float(player.get("health"))


func _wait(frames: int) -> void:
	for i in frames:
		await get_tree().physics_frame


func _expect_number(actual: float, wanted: float, what: String) -> void:
	if not is_equal_approx(actual, wanted):
		_failures.append("%s: %.2f instead of %.2f" % [what, actual, wanted])
