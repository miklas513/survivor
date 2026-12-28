extends Node3D

const RING_INNER_RATIO := 0.7
const FULL_CIRCLE := 360.0
const FLOOR_HEIGHT := 0.15

@export var pulse_interval: float = 0.8
@export var radius: float = 3.2
@export var ring_color: Color = Color(0.55, 0.88, 1.0, 0.3)

var _until_pulse: float = 0.0


func _physics_process(delta: float) -> void:
	if not RunManager.run_active:
		return
	_until_pulse -= delta
	if _until_pulse > 0.0:
		return
	_until_pulse = pulse_interval
	for enemy in EnemyTargeting.find_in_radius(get_tree(), global_position, radius):
		enemy.call("apply_chill", 1)
	_show_ring()


func _show_ring() -> void:
	var ring := WeaponEffects.sector(RING_INNER_RATIO, FULL_CIRCLE, ring_color)
	ring.position.y = FLOOR_HEIGHT
	ring.scale = Vector3.ONE * radius
	ring.grow_from = 0.6
	ring.duration = pulse_interval
	add_child(ring)
