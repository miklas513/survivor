extends Node3D

const PLAYER_SCENE := preload("res://scenes/player/player.tscn")
const SKELETON_SCENE := preload("res://scenes/enemies/skeleton.tscn")
const CRYSTAL_SCENE := preload("res://scenes/enemies/xp_crystal.tscn")
const BOSS_SCENE := preload("res://scenes/bosses/forest_king.tscn")
const LEVEL := 5

var _failures: Array[String] = []
var _catalog := PetCatalog.new()
var _hero: CharacterBody3D = null


func _ready() -> void:
	seed(5)
	RunManager.start_run()
	_hero = PLAYER_SCENE.instantiate()
	add_child(_hero)
	_check_harmless()
	await _check_following()
	await _check_return()
	await _check_fox()
	await _check_fairy()
	await _check_wolf()
	await _check_owl()
	if _failures.is_empty():
		print("TEST_PETS OK")
	else:
		push_error("TEST_PETS FAILED: " + ", ".join(_failures))


func _check_harmless() -> void:
	for definition in _catalog.definitions:
		var pet := _add_pet(definition.id)
		_expect(
			pet.find_children("*", "CollisionObject3D").is_empty(), "%s blocks nobody" % pet.name
		)
		_expect(not pet.has_method("take_damage"), "%s cannot be hurt" % pet.name)
		_expect(pet.get_groups().is_empty(), "%s is nobody's target" % pet.name)
		pet.free()


func _check_following() -> void:
	var pet := _add_pet(&"owl")
	_hero.joystick_input = Vector2.RIGHT
	_hero.move_speed = 12.0
	await _wait(20)
	_hero.try_dash()
	await _wait(25)
	_expect(_distance(pet) < 7.0, "a pet keeps up with a fast hero, %.1f m" % _distance(pet))
	_hero.joystick_input = Vector2.ZERO
	_hero.move_speed = 6.0
	await _wait(25)
	_expect(_distance(pet) < 2.6, "a pet comes back to a resting hero, %.1f m" % _distance(pet))
	pet.free()


func _check_return() -> void:
	var camera := Camera3D.new()
	add_child(camera)
	camera.look_at_from_position(_hero.position + Vector3(0.0, 13.0, 11.0), _hero.position)
	camera.make_current()
	var pet := _add_pet(&"fairy")
	pet.global_position = _hero.global_position + Vector3(60.0, 0.0, 10.0)
	await _wait(1)
	_expect(_distance(pet) <= Pet.LEASH_DISTANCE, "a lost pet returns, %.1f m" % _distance(pet))
	_expect(not camera.is_position_in_frustum(pet.global_position), "it returns out of view")
	pet.free()
	camera.free()


func _check_fox() -> void:
	var pet := _add_pet(&"fox")
	var near := _add_crystal(Vector3(6.0, 0.55, 0.0), 1)
	var far := _add_crystal(Vector3(14.0, 0.55, 0.0), 1)
	var xp_before := RunManager.xp
	await _wait(60)
	_expect(not is_instance_valid(near), "the fox fetches a crystal")
	_expect(is_equal_approx(RunManager.xp, xp_before + 1.0), "its XP goes to the hero once")
	_expect(is_instance_valid(far), "the fox has a limited range")
	far.free()
	pet.free()


func _check_fairy() -> void:
	var pet := _add_pet(&"fairy")
	_hero.health = _hero.max_health
	await _wait(3)
	_expect(is_zero_approx(pet._until_heal), "the fairy waits while the hero is healthy")
	_hero.health = 50.0
	await _wait(5)
	var healed := pet.definition.get_power(LEVEL)
	_expect(is_equal_approx(_hero.health, 50.0 + healed), "it heals once, %.1f" % _hero.health)
	_hero.health = _hero.max_health
	pet.free()


func _check_wolf() -> void:
	var pet := _add_pet(&"wolf")
	var enemy := _add_enemy(SKELETON_SCENE, Vector3(5.0, 0.0, 0.0))
	enemy.max_health = 10.0
	enemy.health = 10.0
	var deaths: Array[bool] = []
	enemy.connect("died", func() -> void: deaths.append(true))
	await _wait(60)
	_expect(deaths.size() == 1, "a wolf kill counts like any other")
	_expect(get_tree().get_node_count_in_group("xp_crystals") == 1, "a wolf kill leaves XP")
	get_tree().get_first_node_in_group("xp_crystals").free()
	pet.free()


func _check_owl() -> void:
	var weak := _add_enemy(SKELETON_SCENE, Vector3(8.0, 0.0, 0.0))
	var boss := _add_enemy(BOSS_SCENE, Vector3(-10.0, 0.0, 0.0))
	var pet := _add_pet(&"owl")
	await _wait(3)
	boss.health = 1000.0
	boss.damage_reduction = 0.0
	boss.take_damage(100.0)
	_expect(
		is_equal_approx(boss.health, 870.0), "a marked boss takes 30 %% more: %.1f" % boss.health
	)
	var health: float = weak.health
	weak.take_damage(10.0)
	_expect(is_equal_approx(weak.health, health - 10.0), "only one enemy is marked")
	_expect(pet.get_node("Mark").visible, "the mark can be seen")
	boss.free()
	await _wait(2)
	_expect(pet._target == weak, "the next enemy is marked at once")
	pet.free()
	weak.take_damage(1.0)
	weak.free()


func _add_pet(id: StringName) -> Pet:
	var definition := _catalog.get_definition(id)
	var pet := definition.scene.instantiate() as Pet
	pet.accompany(_hero, definition, LEVEL)
	add_child(pet)
	return pet


func _add_enemy(scene: PackedScene, offset: Vector3) -> Node3D:
	var enemy := scene.instantiate() as Node3D
	enemy.position = _hero.position + offset
	add_child(enemy)
	return enemy


func _add_crystal(offset: Vector3, value: int) -> Node3D:
	var crystal := CRYSTAL_SCENE.instantiate() as Node3D
	crystal.position = Vector3(_hero.position.x, 0.0, _hero.position.z) + offset
	crystal.set("value", value)
	add_child(crystal)
	return crystal


func _distance(pet: Pet) -> float:
	var offset := pet.global_position - _hero.global_position
	return Vector2(offset.x, offset.z).length()


func _wait(frames: int) -> void:
	for i in frames:
		await get_tree().physics_frame


func _expect(condition: bool, description: String) -> void:
	if not condition:
		_failures.append(description)
