extends MagnetPickup

const RARE_COLOR := Color(1.0, 0.75, 0.2)
const RARE_SCALE := 1.5

@export var value: int = 1
@export var lifetime: float = 60.0

var is_rare: bool = false


func make_rare() -> void:
	is_rare = true
	_mesh.scale = Vector3.ONE * RARE_SCALE
	var material := _mesh.get_active_material(0).duplicate() as StandardMaterial3D
	material.albedo_color = RARE_COLOR
	material.emission = RARE_COLOR
	_mesh.material_override = material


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
