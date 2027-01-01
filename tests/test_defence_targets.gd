extends Node3D

const SKELETON_SCENE := preload("res://scenes/enemies/skeleton.tscn")
const BOSS_SCENE := preload("res://scenes/bosses/siege_lord.tscn")
const FAR_AWAY := Vector3(0.0, 0.0, 40.0)
const WALK_FRAMES := 70

var _failures: Array[String] = []
var _hero: Node3D = null
var _target: DefenceTarget = null


func _ready() -> void:
	RunManager.start_run()
	_hero = Node3D.new()
	_hero.set_script(load("res://tests/helpers/dummy_player.gd"))
	add_child(_hero)
	_check_health()
	_check_choice()
	await _check_enemy_at_target()
	await _check_enemy_turns_on_hero()
	await _check_boss()
	RunManager.abort_run()
	if _failures.is_empty():
		print("TEST_DEFENCE_TARGETS OK")
	else:
		push_error("TEST_DEFENCE_TARGETS FAILED: " + ", ".join(_failures))
	get_tree().quit(0 if _failures.is_empty() else 1)


func _place_target(place: Vector3) -> DefenceTarget:
	var target := DefenceTarget.new()
	target.max_health = 200.0
	target.half_width = 3.0
	target.position = place
	add_child(target)
	return target


func _place(scene: PackedScene, place: Vector3) -> Node3D:
	var walker := scene.instantiate() as Node3D
	walker.position = place
	add_child(walker)
	return walker


func _check_health() -> void:
	_target = _place_target(Vector3.ZERO)
	var falls: Array[bool] = []
	_target.fallen.connect(func() -> void: falls.append(true))
	_target.take_damage(-50.0)
	_expect(is_equal_approx(_target.health, 200.0), "negative damage does not heal")
	_target.take_damage(50.0)
	_expect(is_equal_approx(_target.health, 150.0), "damage counts")
	_target.restore()
	_expect(is_equal_approx(_target.health, 200.0), "a target can be restored")
	_target.take_damage(500.0)
	_target.take_damage(500.0)
	_expect(falls.size() == 1 and not _target.is_alive(), "a target falls once")
	_target.restore()
	_expect(
		_target.get_nearest_point(Vector3(9.0, 0.0, 5.0)).is_equal_approx(Vector3(3, 0, 0)),
		"the nearest point stays on the target"
	)


func _check_choice() -> void:
	var walker := Node3D.new()
	walker.position = Vector3(0.0, 0.0, 10.0)
	add_child(walker)
	_hero.position = FAR_AWAY
	var choice := TargetChoice.new()
	_expect(choice.choose(walker, _hero, 1.0) == _target, "the target counts while the hero is far")
	_hero.position = Vector3(4.0, 0.0, 10.0)
	_expect(choice.choose(walker, _hero, 1.0) == _hero, "a close hero draws the enemy")
	_hero.position = Vector3(7.0, 0.0, 10.0)
	_expect(choice.choose(walker, _hero, 1.0) == _hero, "a hero is not forgotten at once")
	_hero.position = Vector3(9.0, 0.0, 10.0)
	_expect(choice.choose(walker, _hero, 1.0) == _target, "a hero who leaves is forgotten")
	_target.notice_distance = 5.0
	_expect(choice.choose(walker, _hero, 1.0) == _hero, "unnoticed targets are left alone")
	_target.notice_distance = 1000.0
	_target.take_damage(500.0)
	_expect(choice.choose(walker, _hero, 0.0) == _hero, "a fallen target is left at once")
	_target.restore()
	walker.free()


func _check_enemy_at_target() -> void:
	_hero.position = FAR_AWAY
	var skeleton := _place(SKELETON_SCENE, Vector3(1.0, 0.0, 3.0))
	for frame in WALK_FRAMES:
		await get_tree().physics_frame
	_expect(_target.health < _target.max_health, "an enemy hurts the target")
	_expect(skeleton.position.z > 0.5, "an enemy stops in front of it, %.2f" % skeleton.position.z)
	_expect(is_zero_approx(_hero.damage_taken), "the far hero is not hurt")
	skeleton.free()
	_target.restore()


func _check_enemy_turns_on_hero() -> void:
	var skeleton := _place(SKELETON_SCENE, Vector3(0.0, 0.0, 6.0))
	_hero.position = Vector3(2.5, 0.0, 6.0)
	for frame in WALK_FRAMES:
		await get_tree().physics_frame
	_expect(_hero.damage_taken > 0.0, "a close hero is attacked")
	_expect(is_equal_approx(_target.health, _target.max_health), "the target has peace meanwhile")
	skeleton.free()
	_hero.damage_taken = 0.0


func _check_boss() -> void:
	_hero.position = FAR_AWAY
	var boss := _place(BOSS_SCENE, Vector3(0.0, 0.0, 2.0))
	boss.set("nova_telegraph", 0.05)
	boss.call("force_attack", &"nova")
	for frame in 8:
		await get_tree().physics_frame
	var lost := _target.max_health - _target.health
	_expect(lost >= boss.get("nova_damage"), "a boss attack hits the target, %.0f" % lost)
	_expect(is_zero_approx(_hero.damage_taken), "it does not hit a hero who is far away")
	boss.free()


func _expect(condition: bool, description: String) -> void:
	if not condition:
		_failures.append(description)
