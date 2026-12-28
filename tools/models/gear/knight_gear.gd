extends "res://tools/models/gear/hero_gear.gd"

const SWORD_TILT := Vector3(28.0, 0.0, -10.0)


func _init() -> void:
	hip_height = 0.55
	shoulder_height = 1.15
	leg_swing = 0.65
	arm_swing = 0.4
	foot = Vector3(0.17, 0.1, 0.07)
	foot_size = Vector3(0.29, 0.21, 0.47)
	hand = Vector3(0.45, 0.72, 0.18)
	hand_size = Vector3(0.22, 0.19, 0.22)
	cuff = Vector3(0.45, 0.86, 0.1)
	cuff_size = Vector3(0.25, 0.08, 0.27)
	shoulder = Vector3(0.46, 1.2, 0.0)
	shoulder_radii = Vector3(0.24, 0.18, 0.27)
	plate = Vector3(0.0, 1.0, 0.27)
	plate_size = Vector3(0.42, 0.3, 0.07)
	necklace = Vector3(0.0, 1.24, 0.0)
	necklace_radii = Vector2(0.38, 0.33)
	pendant = Vector3(0.0, 1.05, 0.34)


func add_helmet(builder: RefCounted) -> void:
	builder.bob_with_steps()
	builder.add_box(Vector3(0.0, 1.63, 0.02), Vector3(0.54, 0.08, 0.56), TRIM)
	builder.add_tapered_box(Vector3(0.0, 1.88, -0.06), Vector3(0.15, 0.3, 0.66), 0.75, PLATE, Vector3(-8.0, 0.0, 0.0))
	builder.add_gem(Vector3(0.0, 1.66, 0.31), 0.07, 0.19, GEM, 4)
	for side in SIDES:
		builder.add_tapered_box(Vector3(0.31 * side, 1.76, -0.06), Vector3(0.05, 0.32, 0.24), 0.45, TRIM, Vector3(-24.0, 0.0, -16.0 * side))


func add_weapon(builder: RefCounted) -> void:
	builder.bob_with_steps()
	builder.swing_from(shoulder_height, -arm_swing)
	builder.add_box(Vector3(0.55, 1.2, 0.45), Vector3(0.08, 0.84, 0.1), PLATE, SWORD_TILT)
	builder.add_box(Vector3(0.47, 0.79, 0.225), Vector3(0.42, 0.1, 0.14), TRIM, SWORD_TILT)
	builder.add_gem(Vector3(0.475, 0.8, 0.3), 0.06, 0.16, GEM, 4)
	builder.stop_swinging()
