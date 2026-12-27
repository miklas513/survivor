extends Node3D

const DummyPlayer := preload("res://tests/helpers/dummy_player.gd")
const DummyTarget := preload("res://tests/helpers/dummy_target.gd")
const SKELETON_SCENE := preload("res://scenes/enemies/skeleton.tscn")
const WEAPON_SCENE_PATTERN := "res://scenes/weapons/%s.tscn"
const WEAPON_HEIGHT := Vector3(0.0, 1.2, 0.0)
const ATTACK_FRAMES := 20
const DAGGER_FRAMES := 30
const ORB_FRAMES := 60
const METEOR_FRAMES := 45
const TARGET_HEALTH := 100000.0
const TARGET_RADIUS := 0.4
const ENEMIES_LAYER := 4

var _failures: Array[String] = []
var _player: Node3D = null


func _ready() -> void:
	seed(11)
	RunManager.start_run()
	_player = Node3D.new()
	_player.set_script(DummyPlayer)
	add_child(_player)

	await _check_locked_weapon_waits()
	await _check_sword_slash()
	await _check_slash_faces_target()
	await _check_dagger_throw()
	await _check_nature_orb()
	await _check_chain_lightning()
	await _check_poison_nova()
	await _check_meteor_strike()
	await _check_critical_hits()
	await _check_poison_hurts_enemies()

	if _failures.is_empty():
		print("TEST_NEW_WEAPONS OK")
	else:
		push_error("TEST_NEW_WEAPONS FAILED: " + ", ".join(_failures))


func _check_locked_weapon_waits() -> void:
	var target := _add_target(Vector3(0.0, 0.0, -2.0))
	var weapon := _add_weapon("sword_slash")
	await _wait(ATTACK_FRAMES)
	_expect(target.hits == 0, "a locked weapon does not attack")
	_remove([weapon, target])


func _check_sword_slash() -> void:
	var front := _add_target(Vector3(0.0, 0.0, -1.5))
	var side := _add_target(Vector3(1.6, 0.0, -1.6))
	var back := _add_target(Vector3(0.0, 0.0, 2.5))
	var far := _add_target(Vector3(0.0, 0.0, -9.0))
	await _attack_with("sword_slash")
	_expect(front.hits > 0 and side.hits > 0, "the sword hits everything in its swing")
	_expect(back.hits == 0 and far.hits == 0, "the sword misses what is behind or far away")
	_remove([front, side, back, far])


func _check_slash_faces_target() -> void:
	var target := _add_target(Vector3(1.5, 0.0, 1.0))
	var weapon := _add_weapon("sword_slash")
	weapon.call("unlock")
	await _wait(ATTACK_FRAMES)
	var slash := weapon.get_child(0) as FadingEffect
	var middle := (
		slash.global_transform * slash.mesh.get_aabb().get_center() - weapon.global_position
	)
	var facing := middle.normalized().dot(target.position.normalized())
	_expect(facing > 0.95, "the visible swing points at the enemy: %.2f" % facing)
	_remove([weapon, target])


func _check_dagger_throw() -> void:
	var line := _add_line(4)
	await _attack_with("dagger_throw", DAGGER_FRAMES)
	_expect(line[0].hits > 0 and line[1].hits > 0, "a dagger flies through the first enemy")
	_expect(line[0].hits > line[3].hits, "a dagger stops after a few enemies")
	_remove(line)


func _check_nature_orb() -> void:
	var line := _add_line(4)
	await _attack_with("nature_orb", ORB_FRAMES)
	_expect(line.all(_is_hit), "the orb flies through everything")
	_expect(line.all(_is_poisoned), "the orb poisons everything")
	_remove(line)


func _check_chain_lightning() -> void:
	var line := _add_line(4)
	var lonely := _add_target(Vector3(20.0, 0.0, 0.0))
	await _attack_with("chain_lightning")
	_expect(line.slice(0, 3).all(_is_hit), "lightning jumps to three enemies")
	_expect(line[3].hits == 0, "lightning stops after three enemies")
	_expect(lonely.hits == 0, "lightning does not reach distant enemies")
	_remove(line)
	_remove([lonely])


func _check_poison_nova() -> void:
	var near := _add_target(Vector3(2.0, 0.0, 0.0))
	var behind := _add_target(Vector3(-2.0, 0.0, 0.5))
	var far := _add_target(Vector3(9.0, 0.0, 0.0))
	await _attack_with("poison_nova")
	_expect(_is_poisoned(near) and _is_poisoned(behind), "the nova poisons all around")
	_expect(not _is_poisoned(far), "the nova has a limited radius")
	_remove([near, behind, far])


func _check_meteor_strike() -> void:
	var target := _add_target(Vector3(6.0, 0.0, 0.0))
	var neighbour := _add_target(Vector3(7.2, 0.0, 0.0))
	await _attack_with("meteor_strike", METEOR_FRAMES)
	_expect(_is_hit(target) and _is_hit(neighbour), "a meteor hits a whole group")
	_remove([target, neighbour])


func _check_critical_hits() -> void:
	var target := _add_target(Vector3(0.0, 0.0, -1.5))
	_player.set("critical_chance", 1.0)
	await _attack_with("sword_slash")
	_player.set("critical_chance", 0.0)
	var normal: float = load("res://data/weapons/sword_slash.tres").base_damage
	var dealt: float = (TARGET_HEALTH - target.health) / maxf(1.0, target.hits)
	_expect(is_equal_approx(dealt, normal * 2.0), "a critical hit doubles damage: %.1f" % dealt)
	_remove([target])


func _check_poison_hurts_enemies() -> void:
	var enemy := SKELETON_SCENE.instantiate()
	add_child(enemy)
	enemy.global_position = Vector3(40.0, 0.0, 0.0)
	enemy.call("apply_burn", 4.0, 2.0)
	enemy.call("apply_poison", 6.0, 2.0)
	await _wait(3)
	var lost: float = enemy.max_health - enemy.health
	_expect(is_equal_approx(lost, 5.0), "poison and fire add up, lost %.1f" % lost)
	enemy.queue_free()


func _attack_with(weapon_name: String, frames := ATTACK_FRAMES) -> void:
	var weapon := _add_weapon(weapon_name)
	weapon.call("unlock")
	await _wait(frames)
	_remove([weapon])


func _add_weapon(weapon_name: String) -> Node3D:
	var scene := load(WEAPON_SCENE_PATTERN % weapon_name) as PackedScene
	var weapon := scene.instantiate() as Node3D
	_player.add_child(weapon)
	weapon.position = WEAPON_HEIGHT
	return weapon


func _add_line(count: int) -> Array[Node3D]:
	var line: Array[Node3D] = []
	for index in count:
		line.append(_add_target(Vector3(0.0, 0.0, -1.5 - 1.2 * index)))
	return line


func _add_target(place: Vector3) -> Node3D:
	var target := StaticBody3D.new()
	target.collision_layer = ENEMIES_LAYER
	target.set_script(DummyTarget)
	target.set("health", TARGET_HEALTH)
	var capsule := CapsuleShape3D.new()
	capsule.radius = TARGET_RADIUS
	var shape := CollisionShape3D.new()
	shape.shape = capsule
	shape.position = Vector3.UP
	target.add_child(shape)
	target.position = place
	add_child(target)
	return target


func _is_hit(target: Node3D) -> bool:
	return target.hits > 0


func _is_poisoned(target: Node3D) -> bool:
	return target.poison_count > 0


func _remove(nodes: Array) -> void:
	for node: Node in nodes:
		node.free()


func _wait(frames: int) -> void:
	for i in frames:
		await get_tree().physics_frame


func _expect(condition: bool, description: String) -> void:
	if not condition:
		_failures.append(description)
