extends AutoWeapon

const DAMAGE_BONUS_PER_LEVEL := 0.15
const PLAYER_PROJECTILES_LAYER := 4
const ENEMIES_LAYER := 3
const BLADE_MESH: Mesh = preload("res://assets/models/orbit_blade.res")
const BLADE_MATERIAL: Material = preload("res://assets/materials/projectile.tres")

@export var definition: WeaponDefinition
@export var base_orbit_radius: float = 2.2
@export var orbit_radius_per_level: float = 0.2
@export var base_orbit_speed: float = 2.4
@export var orbit_speed_per_level: float = 0.25
@export var blade_hit_radius: float = 0.5

var _unlocked: bool = false
var _orbit_angle: float = 0.0
var _blades: Array[Area3D] = []
var _hit_cooldowns: Dictionary = {}


func _ready() -> void:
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
	_weapon_level = mini(_weapon_level + 1, definition.max_level)
	unlock()
	return _weapon_level


func get_blade_count() -> int:
	return _blades.size()


func _physics_process(delta: float) -> void:
	if not RunManager.run_active:
		return

	_tick_hit_cooldowns(delta)
	_orbit_angle = wrapf(_orbit_angle + _orbit_speed() * delta, 0.0, TAU)
	for i in _blades.size():
		_place_blade(i)
		_damage_overlapping_enemies(_blades[i])


func _place_blade(index: int) -> void:
	var angle := _orbit_angle + TAU * float(index) / float(_blades.size())
	_blades[index].position = Vector3(cos(angle), 0.0, sin(angle)) * _orbit_radius()
	_blades[index].rotation.y = -angle


func _tick_hit_cooldowns(delta: float) -> void:
	for enemy_id in _hit_cooldowns.keys():
		_hit_cooldowns[enemy_id] -= delta
		if _hit_cooldowns[enemy_id] <= 0.0:
			_hit_cooldowns.erase(enemy_id)


func _damage_overlapping_enemies(blade: Area3D) -> void:
	for body in blade.get_overlapping_bodies():
		if not body.is_in_group("enemies") or not EnemyTargeting.is_alive(body):
			continue
		var enemy_id := body.get_instance_id()
		if _hit_cooldowns.has(enemy_id):
			continue
		_hit_cooldowns[enemy_id] = _hit_interval()
		if body.has_method("take_damage"):
			body.call("take_damage", _damage())


func _rebuild_blades() -> void:
	for blade in _blades:
		blade.queue_free()
	_blades.clear()

	for i in _weapon_level:
		var blade := _create_blade()
		blade.name = "Blade%d" % (i + 1)
		add_child(blade)
		_blades.append(blade)


func _create_blade() -> Area3D:
	var blade := Area3D.new()
	blade.collision_layer = 0
	blade.collision_mask = 0
	blade.set_collision_layer_value(PLAYER_PROJECTILES_LAYER, true)
	blade.set_collision_mask_value(ENEMIES_LAYER, true)
	blade.add_child(_create_blade_shape())
	blade.add_child(_create_blade_visual())
	return blade


func _create_blade_shape() -> CollisionShape3D:
	var sphere := SphereShape3D.new()
	sphere.radius = blade_hit_radius
	var collision_shape := CollisionShape3D.new()
	collision_shape.shape = sphere
	return collision_shape


func _create_blade_visual() -> MeshInstance3D:
	var visual := MeshInstance3D.new()
	visual.mesh = BLADE_MESH
	visual.material_override = BLADE_MATERIAL
	return visual


func _orbit_radius() -> float:
	return base_orbit_radius + _level_bonus(orbit_radius_per_level)


func _orbit_speed() -> float:
	return base_orbit_speed + _level_bonus(orbit_speed_per_level)


func _damage() -> float:
	return definition.base_damage * (1.0 + _level_bonus(DAMAGE_BONUS_PER_LEVEL)) * _damage_mult()


func _hit_interval() -> float:
	return definition.base_interval / _attack_speed_mult()
