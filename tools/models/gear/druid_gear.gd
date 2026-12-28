extends "res://tools/models/gear/hero_gear.gd"

const LEAVES := 8


func _init() -> void:
	hand = Vector3(0.35, 0.75, 0.2)
	cuff = Vector3(0.35, 0.83, 0.14)
	cuff_size = Vector3(0.26, 0.07, 0.28)
	shoulder = Vector3(0.36, 1.2, 0.0)
	shoulder_radii = Vector3(0.2, 0.13, 0.22)
	plate = Vector3(0.0, 0.95, 0.19)
	plate_size = Vector3(0.32, 0.26, 0.08)
	necklace = Vector3(0.0, 1.27, 0.0)
	necklace_radii = Vector2(0.33, 0.29)
	pendant = Vector3(0.0, 1.07, 0.33)


func add_helmet(builder: RefCounted) -> void:
	builder.bob_with_steps()
	add_ring(builder, Vector3(0.0, 1.65, 0.02), Vector2(0.36, 0.36), TRIM)
	for index in LEAVES:
		var angle := TAU * (index + 0.5) / LEAVES
		var place := Vector3(sin(angle) * 0.35, 1.69, cos(angle) * 0.35 + 0.02)
		builder.add_cone(place, 0.08, 0.24, PLATE, Vector3(52.0, rad_to_deg(angle), 0.0), 4)
	builder.add_gem(Vector3(0.0, 1.66, 0.4), 0.07, 0.18, GEM, 4)


func add_weapon(builder: RefCounted) -> void:
	hold_staff(builder)
	builder.add_box(Vector3(0.39, 1.58, 0.33), Vector3(0.17, 0.09, 0.17), TRIM)
	for side in SIDES:
		builder.add_cone(Vector3(0.39 + 0.2 * side, 1.7, 0.34), 0.09, 0.36, PLATE, Vector3(0.0, 0.0, -42.0 * side), 4)
	builder.add_box(Vector3(0.39, 1.12, 0.29), Vector3(0.12, 0.2, 0.12), PLATE, Vector3(5.0, 0.0, 0.0))
	builder.stop_swinging()
