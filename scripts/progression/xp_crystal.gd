extends MagnetPickup

const RARE_MESH: Mesh = preload("res://assets/drawn/shots/xp_star_rare.res")
const RARE_SCALE := 1.5

@export var value: int = 1
@export var lifetime: float = 60.0

var is_rare: bool = false


func make_rare() -> void:
	is_rare = true
	_mesh.scale = Vector3.ONE * RARE_SCALE
	_mesh.mesh = RARE_MESH


func _physics_process(delta: float) -> void:
	lifetime -= delta
	if lifetime <= 0.0:
		queue_free()
		return
	super(delta)


func collect() -> void:
	AudioManager.play_sfx(&"xp_pickup", -8.0, 0.06)
	RunManager.add_xp(float(value))
	queue_free()


func _current_magnet_radius() -> float:
	return _magnet_radius_with_upgrades()
