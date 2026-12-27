extends Area3D
## Fireball projectile: explodes on impact and damages + ignites enemies in a blast radius.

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
	blast_radius = maxf(0.5, radius)
	burn_dps = burn
	burn_duration = burn_time
	_target = target
	_velocity = direction.normalized() * speed
	if _velocity.length_squared() > 0.0001:
		look_at(global_position + _velocity, Vector3.UP)


func _physics_process(delta: float) -> void:
	if _exploded:
		return

	lifetime -= delta
	if lifetime <= 0.0:
		_explode()
		return

	if is_instance_valid(_target):
		var target_alive: bool = true
		if _target.has_method("is_alive"):
			target_alive = bool(_target.call("is_alive"))
		if target_alive:
			var aim := _target.global_position + Vector3(0.0, 0.8, 0.0)
			var desired := aim - global_position
			desired.y = 0.0
			if desired.length_squared() > 0.0001:
				var desired_velocity := desired.normalized() * speed
				_velocity = _velocity.lerp(desired_velocity, clampf(2.0 * delta, 0.0, 1.0))
				if _velocity.length_squared() > 0.0001:
					_velocity = _velocity.normalized() * speed

	global_position += _velocity * delta


func _on_body_entered(_body: Node3D) -> void:
	_explode()


func _explode() -> void:
	if _exploded:
		return
	_exploded = true

	for node in get_tree().get_nodes_in_group("enemies"):
		var enemy := node as Node3D
		if enemy == null or not is_instance_valid(enemy):
			continue
		if enemy.has_method("is_alive") and not bool(enemy.call("is_alive")):
			continue
		var offset := enemy.global_position - global_position
		offset.y = 0.0
		if offset.length() > blast_radius:
			continue
		if enemy.has_method("take_damage"):
			enemy.call("take_damage", damage)
		if enemy.has_method("apply_burn"):
			enemy.call("apply_burn", burn_dps, burn_duration)

	_spawn_visual()
	queue_free()


func _spawn_visual() -> void:
	var scene_root := get_tree().current_scene
	if scene_root == null:
		scene_root = get_tree().root
	if scene_root == null:
		return

	var material := StandardMaterial3D.new()
	material.albedo_color = Color(1.0, 0.45, 0.1, 0.55)
	material.emission_enabled = true
	material.emission = Color(1.0, 0.35, 0.05)
	material.emission_energy_multiplier = 3.0
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA

	var sphere := SphereMesh.new()
	sphere.radius = 0.5
	sphere.height = 1.0
	sphere.radial_segments = 16
	sphere.rings = 8
	sphere.material = material

	var visual := MeshInstance3D.new()
	visual.mesh = sphere
	scene_root.add_child(visual)
	visual.global_position = global_position

	var final_scale := Vector3.ONE * (blast_radius / 0.5)
	var tween := visual.create_tween()
	tween.set_parallel(true)
	tween.tween_property(visual, "scale", final_scale, 0.25)
	tween.tween_property(visual, "transparency", 1.0, 0.25)
	tween.chain().tween_callback(visual.queue_free)
