extends "res://tools/models/gear/hero_gear.gd"

const SPIKES := 5
const SPIKE_SPREAD := 0.62


func _init() -> void:
	shoulder_height = 1.14
	arm_swing = 0.4
	hand = Vector3(0.38, 0.73, 0.2)
	cuff = Vector3(0.38, 0.83, 0.13)
	cuff_size = Vector3(0.31, 0.07, 0.32)
	shoulder = Vector3(0.36, 1.2, 0.0)
	shoulder_radii = Vector3(0.23, 0.13, 0.25)
	plate = Vector3(0.0, 1.0, 0.18)
	necklace = Vector3(0.0, 1.2, 0.02)
	necklace_radii = Vector2(0.33, 0.29)
	pendant = Vector3(0.0, 1.03, 0.29)


func add_helmet(builder: RefCounted) -> void:
	builder.bob_with_steps()
	add_ring(builder, Vector3(0.0, 1.66, -0.02), Vector2(0.34, 0.34), PLATE)
	for index in SPIKES:
		var angle := (index - (SPIKES - 1) * 0.5) * SPIKE_SPREAD
		var place := Vector3(sin(angle) * 0.3, 1.78, cos(angle) * 0.3 - 0.02)
		builder.add_cone(place, 0.055, 0.28, TRIM, Vector3(0.0, 0.0, -rad_to_deg(angle) * 0.25), 4)
	builder.add_gem(Vector3(0.0, 1.66, 0.33), 0.07, 0.17, GEM, 4)


func add_weapon(builder: RefCounted) -> void:
	hold_staff(builder)
	builder.add_box(Vector3(0.42, 1.8, 0.33), Vector3(0.17, 0.18, 0.17), TRIM)
	builder.add_box(Vector3(0.24, 1.95, 0.33), Vector3(0.42, 0.09, 0.08), PLATE, Vector3(0.0, 0.0, -8.0))
	builder.add_cone(Vector3(0.63, 1.84, 0.33), 0.08, 0.3, PLATE, Vector3(0.0, 0.0, -98.0), 4)
	builder.add_box(Vector3(0.42, 1.12, 0.28), Vector3(0.1, 0.22, 0.1), PLATE, Vector3(4.0, 0.0, 0.0))
	builder.stop_swinging()
