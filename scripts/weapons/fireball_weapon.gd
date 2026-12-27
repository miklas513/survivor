extends Node3D
## Auto-targeting Fireball weapon: lobs explosive projectiles that damage and burn groups.

@export var definition: WeaponDefinition
@export var blast_radius: float = 2.8
@export var blast_radius_per_level: float = 0.25
@export var burn_dps_ratio: float = 0.2
@export var burn_duration: float = 3.0

var _weapon_level: int = 1
var _unlocked: bool = false
var _cooldown: float = 0.3
var _player: Node3D = null


func _ready() -> void:
	_player = get_parent() as Node3D
	if definition == null:
		definition = load("res://data/weapons/fireball.tres")
	set_process(_unlocked)


func unlock() -> void:
	_unlocked = true
	_cooldown = 0.25
	set_process(true)


func is_unlocked() -> bool:
	return _unlocked


func upgrade_weapon() -> int:
	_weapon_level = mini(_weapon_level + 1, _max_level())
	unlock()
	return _weapon_level


func get_weapon_level() -> int:
	return _weapon_level


func _process(delta: float) -> void:
	if not _unlocked or not RunManager.run_active:
		return

	_cooldown -= delta
	if _cooldown > 0.0:
		return

	var target := _find_nearest_enemy()
	if target == null:
		_cooldown = 0.2
		return

	_fire_at(target)
	_cooldown = _interval() / _attack_speed_mult()


func _find_nearest_enemy() -> Node3D:
	var nearest: Node3D = null
	var nearest_distance := _attack_range()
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
	var projectile_scene := _projectile_scene()
	if projectile_scene == null:
		return

	var aim := Vector3(target.global_position.x, global_position.y, target.global_position.z)
	if aim.distance_squared_to(global_position) < 0.0001:
		return

	var direction := (aim - global_position).normalized()
	var count := _projectile_count()
	var spread := deg_to_rad(8.0)

	for i in count:
		var angle := 0.0
		if count > 1:
			angle = lerpf(-spread, spread, float(i) / float(count - 1))
		var shot_direction := direction.rotated(Vector3.UP, angle)
		var projectile := projectile_scene.instantiate() as Node3D
		if projectile == null:
			continue
		var scene_root := get_tree().current_scene
		if scene_root == null:
			scene_root = get_tree().root
		scene_root.add_child(projectile)
		projectile.global_position = global_position + shot_direction * 0.7
		projectile.call(
			"setup",
			shot_direction,
			_damage(),
			_blast_radius(),
			_damage() * burn_dps_ratio,
			burn_duration,
			target
		)


func _projectile_count() -> int:
	if _weapon_level >= 5:
		return 3
	if _weapon_level >= 3:
		return 2
	return 1


func _damage() -> float:
	var level_mult := 1.0 + 0.2 * float(_weapon_level - 1)
	return _base_damage() * level_mult * _damage_mult()


func _blast_radius() -> float:
	return blast_radius + blast_radius_per_level * float(_weapon_level - 1)


func _max_level() -> int:
	if definition != null:
		return maxi(1, definition.max_level)
	return 5


func _base_damage() -> float:
	if definition != null:
		return definition.base_damage
	return 18.0


func _interval() -> float:
	if definition != null:
		return maxf(0.1, definition.base_interval)
	return 2.2


func _attack_range() -> float:
	if definition != null:
		return maxf(1.0, definition.attack_range)
	return 16.0


func _projectile_scene() -> PackedScene:
	if definition != null and definition.projectile_scene != null:
		return definition.projectile_scene
	return load("res://scenes/weapons/fireball.tscn") as PackedScene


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
