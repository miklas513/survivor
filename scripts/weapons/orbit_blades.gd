extends Node3D
## Orbit Blades weapon: blades circle the player and deal contact damage with a per-target cooldown.

@export var definition: WeaponDefinition
@export var base_orbit_radius: float = 2.2
@export var orbit_radius_per_level: float = 0.2
@export var base_orbit_speed: float = 2.4
@export var orbit_speed_per_level: float = 0.25
@export var blade_hit_radius: float = 0.5

var _weapon_level: int = 1
var _unlocked: bool = false
var _orbit_angle: float = 0.0
var _player: Node3D = null
var _blades: Array[Area3D] = []
var _cooldowns: Dictionary = {}


func _ready() -> void:
	_player = get_parent() as Node3D
	if definition == null:
		definition = load("res://data/weapons/orbit_blades.tres")
	set_physics_process(_unlocked)


func unlock() -> void:
	_unlocked = true
	set_physics_process(true)
	_rebuild_blades()


func is_unlocked() -> bool:
	return _unlocked


func upgrade_weapon() -> int:
	_weapon_level = mini(_weapon_level + 1, _max_level())
	unlock()
	return _weapon_level


func get_weapon_level() -> int:
	return _weapon_level


func get_blade_count() -> int:
	return _blades.size()


func _physics_process(delta: float) -> void:
	if not _unlocked or not RunManager.run_active:
		return

	_tick_cooldowns(delta)
	_orbit_angle = wrapf(_orbit_angle + _orbit_speed() * delta, 0.0, TAU)

	var radius := _orbit_radius()
	var count := _blades.size()
	for i in count:
		var blade := _blades[i]
		if not is_instance_valid(blade):
			continue
		var angle := _orbit_angle + TAU * float(i) / float(count)
		blade.position = Vector3(cos(angle) * radius, 0.0, sin(angle) * radius)
		blade.rotation.y = -angle
		_damage_overlaps(blade)


func _tick_cooldowns(delta: float) -> void:
	for id in _cooldowns.keys():
		var remaining := float(_cooldowns[id]) - delta
		if remaining <= 0.0:
			_cooldowns.erase(id)
		else:
			_cooldowns[id] = remaining


func _damage_overlaps(blade: Area3D) -> void:
	for body in blade.get_overlapping_bodies():
		var enemy := body as Node3D
		if enemy == null or not is_instance_valid(enemy):
			continue
		if not enemy.is_in_group("enemies"):
			continue
		if enemy.has_method("is_alive") and not bool(enemy.call("is_alive")):
			continue
		var id := enemy.get_instance_id()
		if _cooldowns.has(id):
			continue
		_cooldowns[id] = _contact_interval()
		if enemy.has_method("take_damage"):
			enemy.call("take_damage", _damage())


func _rebuild_blades() -> void:
	for blade in _blades:
		if is_instance_valid(blade):
			blade.queue_free()
	_blades.clear()

	for i in _blade_count():
		_blades.append(_create_blade(i))


func _create_blade(index: int) -> Area3D:
	var blade := Area3D.new()
	blade.name = "Blade%d" % (index + 1)
	blade.collision_layer = 8
	blade.collision_mask = 4
	blade.monitoring = true

	var shape := CollisionShape3D.new()
	var sphere := SphereShape3D.new()
	sphere.radius = blade_hit_radius
	shape.shape = sphere
	blade.add_child(shape)

	var mesh_instance := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = Vector3(0.16, 0.16, 1.4)
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.45, 0.85, 1.0)
	material.emission_enabled = true
	material.emission = Color(0.25, 0.6, 1.0)
	material.emission_energy_multiplier = 1.8
	mesh.material = material
	mesh_instance.mesh = mesh
	blade.add_child(mesh_instance)

	add_child(blade)
	return blade


func _blade_count() -> int:
	return mini(_weapon_level, _max_level())


func _orbit_radius() -> float:
	return base_orbit_radius + orbit_radius_per_level * float(_weapon_level - 1)


func _orbit_speed() -> float:
	return base_orbit_speed + orbit_speed_per_level * float(_weapon_level - 1)


func _damage() -> float:
	var level_mult := 1.0 + 0.15 * float(_weapon_level - 1)
	return _base_damage() * level_mult * _damage_mult()


func _contact_interval() -> float:
	return maxf(0.1, _base_interval()) / _attack_speed_mult()


func _max_level() -> int:
	if definition != null:
		return maxi(1, definition.max_level)
	return 5


func _base_damage() -> float:
	if definition != null:
		return definition.base_damage
	return 8.0


func _base_interval() -> float:
	if definition != null:
		return maxf(0.1, definition.base_interval)
	return 0.5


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
