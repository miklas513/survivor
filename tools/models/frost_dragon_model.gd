extends RefCounted

const SCALES := Color(0.4, 0.68, 0.92)
const DARK_SCALES := Color(0.22, 0.4, 0.72)
const BELLY := Color(0.86, 0.95, 1.0)
const ICE := Color(0.62, 1.0, 1.0)
const HORN := Color(0.92, 0.96, 1.0)
const SIZE := 1.7
const HIP_HEIGHT := 0.72
const LEG_SWING := 0.5
const WING_HEIGHT := 1.35
const WING_FLAP := 0.3
const WING_BONES := 4
const TAIL_PARTS := 5


func build(builder: RefCounted) -> void:
	builder.scale_everything(SIZE)
	for side in [-1.0, 1.0]:
		_add_leg(builder, Vector3(0.4 * side, 0.0, 0.42), LEG_SWING * side)
		_add_leg(builder, Vector3(0.42 * side, 0.0, -0.5), -LEG_SWING * side)
	builder.bob_with_steps()
	_add_body(builder)
	_add_head(builder)
	_add_tail(builder)
	builder.flap_from(WING_HEIGHT, WING_FLAP)
	for side in [-1.0, 1.0]:
		_add_wing(builder, side)
	builder.stop_flapping()


func _add_leg(builder: RefCounted, place: Vector3, swing: float) -> void:
	builder.swing_from(HIP_HEIGHT, swing)
	builder.add_blob(place + Vector3.UP * 0.5, Vector3(0.2, 0.32, 0.26), DARK_SCALES, 6)
	builder.add_box(place + Vector3(0.0, 0.12, 0.08), Vector3(0.24, 0.24, 0.36), SCALES)
	for claw in [-1.0, 0.0, 1.0]:
		builder.add_cone(place + Vector3(0.08 * claw, 0.06, 0.32), 0.035, 0.16, HORN, Vector3(90.0, 0.0, 0.0), 4)
	builder.stop_swinging()


func _add_body(builder: RefCounted) -> void:
	builder.add_blob(Vector3(0.0, 0.88, 0.2), Vector3(0.46, 0.42, 0.56), SCALES, 8)
	builder.add_blob(Vector3(0.0, 0.84, -0.44), Vector3(0.42, 0.37, 0.52), DARK_SCALES, 8)
	builder.add_blob(Vector3(0.0, 0.72, 0.26), Vector3(0.34, 0.32, 0.5), BELLY, 7)
	for spike in 5:
		var place := Vector3(0.0, 1.34 - 0.04 * spike, 0.42 - 0.3 * spike)
		builder.add_cone(place, 0.1, 0.42 - 0.04 * spike, builder.glowing(ICE), Vector3(-24.0, 0.0, 0.0), 4)


func _add_head(builder: RefCounted) -> void:
	builder.add_tapered_box(Vector3(0.0, 1.32, 0.78), Vector3(0.36, 0.72, 0.36), 0.75, SCALES, Vector3(38.0, 0.0, 0.0))
	builder.add_blob(Vector3(0.0, 1.66, 1.04), Vector3(0.27, 0.23, 0.3), SCALES, 7)
	builder.add_tapered_box(Vector3(0.0, 1.6, 1.36), Vector3(0.32, 0.2, 0.42), 0.85, DARK_SCALES)
	builder.add_box(Vector3(0.0, 1.46, 1.3), Vector3(0.26, 0.09, 0.4), BELLY)
	for side in [-1.0, 1.0]:
		builder.add_box(Vector3(0.17 * side, 1.74, 1.24), Vector3(0.1, 0.08, 0.12), builder.glowing(ICE))
		builder.add_cone(Vector3(0.2 * side, 1.96, 0.86), 0.08, 0.56, HORN, Vector3(-48.0, 0.0, -18.0 * side), 5)
		builder.add_cone(Vector3(0.1 * side, 1.46, 1.52), 0.03, 0.14, HORN, Vector3(180.0, 0.0, 0.0), 4)


func _add_tail(builder: RefCounted) -> void:
	for part in TAIL_PARTS:
		var width := 0.28 - 0.045 * part
		var place := Vector3(0.0, 0.76 - 0.07 * part, -0.95 - 0.3 * part)
		builder.add_blob(place, Vector3(width, width, 0.26), SCALES if part % 2 == 0 else DARK_SCALES, 6)
	builder.add_gem(Vector3(0.0, 0.5, -2.4), 0.14, 0.44, builder.glowing(ICE), 4)


func _add_wing(builder: RefCounted, side: float) -> void:
	builder.add_box(Vector3(0.94 * side, 1.42, 0.24), Vector3(1.4, 0.09, 0.1), DARK_SCALES)
	for bone in WING_BONES:
		var length := 1.05 - 0.17 * bone
		var place := Vector3((0.44 + 0.33 * bone) * side, 1.41, 0.24 - length * 0.5)
		var color := BELLY if bone % 2 == 0 else SCALES
		builder.add_tapered_box(place, Vector3(0.34, length, 0.045), 1.0, color, Vector3(-90.0, 0.0, 0.0))
		var tip := place - Vector3(0.0, 0.0, length * 0.5 + 0.1)
		builder.add_cone(tip, 0.16, 0.24, color, Vector3(-90.0, 0.0, 0.0), 4)
