extends Area3D

const HOMING_STRENGTH := 2.0
const MIN_STEERING_LENGTH_SQUARED := 0.0001
const MIN_BLAST_RADIUS := 0.5
const EXPLOSION_COLOR := Color(1.0, 0.45, 0.1, 0.55)
const EXPLOSION_GLOW_COLOR := Color(1.0, 0.35, 0.05)
const EXPLOSION_GLOW_ENERGY := 3.0
const EXPLOSION_MESH_RADIUS := 0.5
const EXPLOSION_DURATION := 0.25

@export var speed: float = 14.0
@export var lifetime: float = 3.0

var damage: float = 18.0
var blast_radius: float = 2.8
var burn_dps: float = 3.6
var burn_duration: float = 3.0

var _velocity: Vector3 = Vector3.ZERO
var _target: Node3D = null
var _exploded: bool = false


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func setup(
	direction: Vector3,
	dmg: float,
	radius: float,
	burn: float,
	burn_time: float,
	target: Node3D = null
) -> void:
	damage = dmg
	blast_radius = maxf(MIN_BLAST_RADIUS, radius)
	burn_dps = burn
	burn_duration = burn_time
	_target = target
	_velocity = direction.normalized() * speed
	if _velocity.length_squared() > MIN_STEERING_LENGTH_SQUARED:
		look_at(global_position + _velocity, Vector3.UP)


func _physics_process(delta: float) -> void:
	if _exploded:
		return

	lifetime -= delta
	if lifetime <= 0.0:
		_explode()
		return

	_steer_towards_target(delta)
	global_position += _velocity * delta


func _steer_towards_target(delta: float) -> void:
	if not EnemyTargeting.is_alive(_target):
		return
	var to_target := _target.global_position - global_position
	to_target.y = 0.0
	if to_target.length_squared() <= MIN_STEERING_LENGTH_SQUARED:
		return
	var desired_velocity := to_target.normalized() * speed
	_velocity = _velocity.lerp(desired_velocity, clampf(HOMING_STRENGTH * delta, 0.0, 1.0))
	if _velocity.length_squared() > MIN_STEERING_LENGTH_SQUARED:
		_velocity = _velocity.normalized() * speed


func _on_body_entered(_body: Node3D) -> void:
	_explode()


func _explode() -> void:
	if _exploded:
		return
	_exploded = true

	for enemy in EnemyTargeting.get_living_enemies(get_tree()):
		if _is_in_blast_radius(enemy):
			_hit_enemy(enemy)

	_spawn_explosion_visual()
	queue_free()


func _is_in_blast_radius(enemy: Node3D) -> bool:
	var offset := enemy.global_position - global_position
	offset.y = 0.0
	return offset.length() <= blast_radius


func _hit_enemy(enemy: Node3D) -> void:
	if enemy.has_method("take_damage"):
		enemy.call("take_damage", damage)
	if enemy.has_method("apply_burn"):
		enemy.call("apply_burn", burn_dps, burn_duration)


func _spawn_explosion_visual() -> void:
	var visual := MeshInstance3D.new()
	visual.mesh = _create_explosion_mesh()
	get_parent().add_child(visual)
	visual.global_position = global_position

	var final_scale := Vector3.ONE * (blast_radius / EXPLOSION_MESH_RADIUS)
	var tween := visual.create_tween()
	tween.set_parallel(true)
	tween.tween_property(visual, "scale", final_scale, EXPLOSION_DURATION)
	tween.tween_property(visual, "transparency", 1.0, EXPLOSION_DURATION)
	tween.chain().tween_callback(visual.queue_free)


func _create_explosion_mesh() -> SphereMesh:
	var material := StandardMaterial3D.new()
	material.albedo_color = EXPLOSION_COLOR
	material.emission_enabled = true
	material.emission = EXPLOSION_GLOW_COLOR
	material.emission_energy_multiplier = EXPLOSION_GLOW_ENERGY
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA

	var sphere := SphereMesh.new()
	sphere.radius = EXPLOSION_MESH_RADIUS
	sphere.height = EXPLOSION_MESH_RADIUS * 2.0
	sphere.radial_segments = 16
	sphere.rings = 8
	sphere.material = material
	return sphere
