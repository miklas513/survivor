extends "res://tools/models/ghost_model.gd"

const SIZE := 2.0
const SHROUD := Color(0.17, 0.12, 0.27)
const DARK_SHROUD := Color(0.1, 0.07, 0.17)
const RIFT := Color(0.8, 0.35, 1.0)
const METAL := Color(0.4, 0.38, 0.52)
const CROWN_SPIKES := 7
const BLADE_COUNT := 4


func _init() -> void:
	super(SHROUD, DARK_SHROUD, RIFT, SIZE)


func build(builder: RefCounted) -> void:
	super(builder)
	for spike in CROWN_SPIKES:
		var angle := TAU * spike / CROWN_SPIKES
		var place := Vector3(sin(angle) * 0.27, 2.0, 0.02 + cos(angle) * 0.27)
		builder.add_cone(place, 0.06, 0.46, METAL, Vector3(cos(angle) * 12.0, 0.0, -sin(angle) * 12.0), 4)
	builder.add_gem(Vector3(0.0, 1.16, 0.3), 0.13, 0.36, builder.glowing(RIFT), 5)
	for side in [-1.0, 1.0]:
		builder.add_blob(Vector3(0.44 * side, 1.44, 0.0), Vector3(0.26, 0.17, 0.27), METAL, 6)
		builder.add_cone(Vector3(0.56 * side, 1.68, 0.0), 0.09, 0.46, METAL, Vector3(0.0, 0.0, -30.0 * side), 4)
		builder.flap_from(1.4, 0.12)
		for blade in BLADE_COUNT:
			var turn := -34.0 - 26.0 * blade
			var direction := Vector3.UP.rotated(Vector3.BACK, deg_to_rad(turn * side))
			builder.add_cone(Vector3(0.0, 1.3, -0.4) + direction * 0.95, 0.09, 0.95, builder.glowing(RIFT), Vector3(0.0, 0.0, turn * side), 4)
		builder.stop_flapping()
