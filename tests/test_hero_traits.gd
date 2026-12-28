extends Node3D

const PLAYER_SCENE := preload("res://scenes/player/player.tscn")
const SKELETON_SCENE := preload("res://scenes/enemies/skeleton.tscn")
const WARLORD_SCENE := preload("res://scenes/enemies/skeleton_warlord.tscn")
const FREEZING_STACKS := 5

var _failures: Array[String] = []
var _player: Node3D = null


func _ready() -> void:
	seed(3)
	RunManager.start_run()
	_player = PLAYER_SCENE.instantiate()
	add_child(_player)
	await _check_freezing()
	await _check_frost_aura()
	await _check_raised_servants()
	_check_rage()
	_check_new_passives()
	if _failures.is_empty():
		print("TEST_HERO_TRAITS OK")
	else:
		push_error("TEST_HERO_TRAITS FAILED: " + ", ".join(_failures))


func _check_freezing() -> void:
	var enemy := _add_enemy(SKELETON_SCENE, Vector3(9.0, 0.0, 0.0))
	enemy.apply_chill(FREEZING_STACKS)
	await _wait(2)
	var place := enemy.global_position
	await _wait(20)
	_expect(enemy.global_position.is_equal_approx(place), "a frozen enemy stands still")
	enemy.max_health = 1000.0
	enemy.health = 1000.0
	enemy.take_damage(10.0)
	_expect(is_equal_approx(enemy.health, 987.0), "a frozen enemy takes more: %.1f" % enemy.health)
	await _wait(90)
	_expect(not enemy.global_position.is_equal_approx(place), "the ice melts")
	enemy.free()

	var warlord := _add_enemy(WARLORD_SCENE, Vector3(9.0, 0.0, 0.0))
	warlord.apply_chill(FREEZING_STACKS)
	var start := warlord.global_position
	await _wait(20)
	_expect(not warlord.global_position.is_equal_approx(start), "a mini-boss cannot be frozen")
	warlord.free()


func _check_frost_aura() -> void:
	var trait_node := _add_trait("frost_aura")
	var near := _add_enemy(SKELETON_SCENE, Vector3(2.0, 0.0, 0.0))
	var far := _add_enemy(SKELETON_SCENE, Vector3(12.0, 0.0, 0.0))
	await _wait(3)
	_expect(near._chill.get_speed_factor() < 1.0, "the aura slows near enemies")
	_expect(is_equal_approx(far._chill.get_speed_factor(), 1.0), "the aura has a limited radius")
	near.free()
	far.free()
	trait_node.free()


func _check_raised_servants() -> void:
	var trait_node := _add_trait("raise_dead")
	trait_node.raise_chance = 1.0
	for i in 9:
		var enemy := _add_enemy(SKELETON_SCENE, Vector3(3.0 + i, 0.0, 0.0))
		enemy.take_damage(10000.0)
	await _wait(2)
	_expect(trait_node.get_servant_count() == 6, "at most six servants")
	var victim := _add_enemy(SKELETON_SCENE, Vector3(6.0, 0.0, 0.0))
	victim.max_health = 1000.0
	victim.health = 1000.0
	await _wait(60)
	_expect(victim.health < 1000.0, "servants fight enemies")
	victim.free()
	trait_node.free()


func _check_rage() -> void:
	var trait_node := _add_trait("berserker_rage")
	var calm: float = _player.damage_mult
	_player.health = _player.max_health
	_player._invulnerable_left = 0.0
	_player.take_damage(_player.max_health * 0.5)
	_expect(is_equal_approx(_player.damage_mult, calm + 0.3), "half health gives 30 % damage")
	_player.heal(1000.0)
	_expect(is_equal_approx(_player.damage_mult, calm), "a healed hero calms down")
	trait_node.free()


func _check_new_passives() -> void:
	var cooldown: float = _player.dash_cooldown
	_player.apply_stat_bonus(&"dash_recharge", 0.1)
	_expect(is_equal_approx(_player.dash_cooldown, cooldown * 0.9), "the dash recharges faster")
	_player.apply_stat_bonus(&"kill_heal", 2.0)
	_player.health = 50.0
	var enemy := _add_enemy(SKELETON_SCENE, Vector3(5.0, 0.0, 0.0))
	enemy.take_damage(10000.0)
	_expect(is_equal_approx(_player.health, 52.0), "a kill heals the hero")


func _add_trait(trait_name: String) -> Node:
	var scene := load("res://scenes/heroes/traits/%s.tscn" % trait_name) as PackedScene
	var trait_node := scene.instantiate()
	_player.add_child(trait_node)
	return trait_node


func _add_enemy(scene: PackedScene, place: Vector3) -> Node3D:
	var enemy := scene.instantiate() as Node3D
	enemy.position = place
	add_child(enemy)
	return enemy


func _wait(frames: int) -> void:
	for i in frames:
		await get_tree().physics_frame


func _expect(condition: bool, description: String) -> void:
	if not condition:
		_failures.append(description)
