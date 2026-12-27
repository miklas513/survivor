extends "res://tools/models/skeleton_model.gd"

const SCALE := 1.58
const IRON := Color(0.27, 0.25, 0.36)
const DARK_IRON := Color(0.16, 0.14, 0.22)
const HORN := Color(0.88, 0.8, 0.62)
const CAPE := Color(0.4, 0.14, 0.58)
const RUNE := Color(0.78, 0.3, 1.0)
const AXE_EDGE := Color(0.72, 0.7, 0.82)


func build(builder: RefCounted) -> void:
	builder.scale_everything(SCALE)
	bone = Color(0.78, 0.72, 0.62)
	shaded_bone = Color(0.58, 0.52, 0.44)
	eye = RUNE
	cloth = CAPE
	super(builder)


func _add_equipment(builder: RefCounted) -> void:
	_add_horned_helmet(builder)
	_add_armor(builder)
	_add_axe(builder)


func _add_horned_helmet(builder: RefCounted) -> void:
	builder.add_blob(Vector3(0.0, 1.61, -0.03), Vector3(0.34, 0.24, 0.35), IRON)
	builder.add_box(Vector3(0.0, 1.55, 0.31), Vector3(0.07, 0.2, 0.07), DARK_IRON)
	for side in [-1.0, 1.0]:
		var root := Vector3(0.4 * side, 1.66, 0.0)
		builder.add_box(root, Vector3(0.24, 0.14, 0.14), HORN, Vector3(0.0, 0.0, 20.0 * side))
		var tip := Vector3(0.53 * side, 1.83, 0.02)
		builder.add_cone(tip, 0.09, 0.32, HORN, Vector3(0.0, 0.0, -8.0 * side), 5)


func _add_armor(builder: RefCounted) -> void:
	builder.add_tapered_box(Vector3(0.0, 0.72, -0.26), Vector3(0.95, 1.0, 0.06), 0.65, CAPE, Vector3(14.0, 0.0, 0.0))
	builder.add_tapered_box(Vector3(0.0, 0.99, 0.02), Vector3(0.46, 0.38, 0.38), 1.2, IRON)
	builder.add_box(Vector3(0.0, 1.0, 0.22), Vector3(0.12, 0.12, 0.05), builder.glowing(RUNE), Vector3(0.0, 0.0, 45.0))
	builder.add_box(Vector3(0.0, 0.7, 0.0), Vector3(0.5, 0.1, 0.34), DARK_IRON)
	for side in [-1.0, 1.0]:
		builder.add_blob(Vector3(0.44 * side, 1.2, 0.0), Vector3(0.26, 0.17, 0.25), IRON, 6)
		var spike := Vector3(0.52 * side, 1.4, 0.0)
		builder.add_cone(spike, 0.08, 0.24, HORN, Vector3(0.0, 0.0, -25.0 * side), 4)


func _add_axe(builder: RefCounted) -> void:
	builder.swing_from(SHOULDER_HEIGHT, -ARM_SWING * 0.6)
	var tilt := Vector3(25.0, 0.0, 0.0)
	builder.add_box(Vector3(0.42, 0.98, 0.4), Vector3(0.07, 1.25, 0.07), GRIP, tilt)
	builder.add_box(Vector3(0.42, 1.43, 0.61), Vector3(0.3, 0.26, 0.1), DARK_IRON, tilt)
	for side in [-1.0, 1.0]:
		var edge := Vector3(0.42 + 0.22 * side, 1.43, 0.61)
		var turn := Vector3(25.0, 0.0, 90.0 * side)
		builder.add_tapered_box(edge, Vector3(0.52, 0.2, 0.05), 0.55, AXE_EDGE, turn)
	builder.stop_swinging()
