extends Node3D
## Auto-targeting weapon: fires magic bolts at the nearest enemy.

@export var base_interval: float = 0.9
@export var range: float = 18.0
@export var bolt_scene: PackedScene

var _weapon_level: int = 1
var _cooldown: float = 0.3
var _base_damage: float = 12.0
var _player: Node3D = null


func _ready() -> void:
	_player = get_parent() as Node3D
	_cooldown = 0.3
	if bolt_scene == null:
		bolt_scene = load("res://scenes/weapons/magic_bolt.tscn")


func _process(delta: float) -> void:
	if not RunManager.run_active:
		return

	_cooldown -= delta
	if _cooldown > 0.0:
		return

	var target := _find_nearest_enemy()
	if target == null:
		_cooldown = 0.1
		return

	_fire_at(target)
	_cooldown = base_interval / _attack_speed_mult()


func upgrade_weapon() -> int:
	_weapon_level = mini(_weapon_level + 1, 5)
	return _weapon_level


func get_weapon_level() -> int:
	return _weapon_level


func _find_nearest_enemy() -> Node3D:
	var nearest: Node3D = null
	var nearest_distance := range
	for node in get_tree().get_nodes_in_group("enemies"):
		var enemy := node as Node3D
		if enemy == null or not is_instance_valid(enemy):
			continue
		if enemy.has_method("is_alive") and not bool(enemy.call("is_alive")):
			continue
		var distance := global_position.distance_to(enemy.global_position)
		if distance < nearest_distance:
			nearest_distance = distance
			nearest = enemy
	return nearest


func _fire_at(target: Node3D) -> void:
	if bolt_scene == null:
		return

	var aim := Vector3(target.global_position.x, global_position.y, target.global_position.z)
	if aim.distance_squared_to(global_position) < 0.0001:
		return

	look_at(aim, Vector3.UP)
	var direction := (aim - global_position).normalized()
	var count := _projectile_count()
	var spread := deg_to_rad(7.0)

	for i in count:
		var angle := 0.0
		if count > 1:
			angle = lerpf(-spread, spread, float(i) / float(count - 1))
		var shot_direction := direction.rotated(Vector3.UP, angle)
		var bolt := bolt_scene.instantiate() as Node3D
		if bolt == null:
			continue
		var scene_root := get_tree().current_scene
		if scene_root == null:
			scene_root = get_tree().root
		scene_root.add_child(bolt)
		bolt.global_position = global_position + shot_direction * 0.6
		bolt.call("setup", shot_direction, _damage(), target)


func _projectile_count() -> int:
	if _weapon_level >= 5:
		return 3
	if _weapon_level >= 3:
		return 2
	return 1


func _damage() -> float:
	var level_mult := 1.0 + 0.15 * float(_weapon_level - 1)
	return _base_damage * level_mult * _damage_mult()


func _damage_mult() -> float:
	var value: Variant = _player.get("damage_mult")
	if value is float:
		return maxf(0.1, value)
	return 1.0


func _attack_speed_mult() -> float:
	var value: Variant = _player.get("attack_speed_mult")
	if value is float:
		return maxf(0.1, value)
	return 1.0
