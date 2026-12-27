extends "res://tools/models/skeleton_model.gd"

const SCALE := 1.4
const GOLD := Color(0.98, 0.74, 0.2)
const DARK_GOLD := Color(0.72, 0.48, 0.12)
const CAPE := Color(0.72, 0.13, 0.12)
const STEEL := Color(0.78, 0.82, 0.86)
const CROWN_SPIKES := 7
const CROWN_RADIUS := 0.25


func build(builder: RefCounted) -> void:
	builder.scale_everything(SCALE)
	bone = Color(0.95, 0.88, 0.68)
	eye = Color(1.0, 0.72, 0.15)
	cloth = CAPE
	super(builder)


func _add_equipment(builder: RefCounted) -> void:
	_add_crown(builder)
	_add_armor(builder)
	_add_shield(builder)
	_add_greatsword(builder)


func _add_crown(builder: RefCounted) -> void:
	builder.add_blob(Vector3(0.0, 1.69, 0.0), Vector3(0.29, 0.07, 0.29), GOLD)
	for spike in CROWN_SPIKES:
		var angle := TAU * spike / CROWN_SPIKES
		var place := Vector3(sin(angle) * CROWN_RADIUS, 1.79, cos(angle) * CROWN_RADIUS)
		builder.add_cone(place, 0.07, 0.2, GOLD, Vector3.ZERO, 4)


func _add_armor(builder: RefCounted) -> void:
	builder.add_tapered_box(Vector3(0.0, 0.76, -0.24), Vector3(0.78, 0.9, 0.06), 0.65, CAPE, Vector3(12.0, 0.0, 0.0))
	builder.add_box(Vector3(0.0, 0.7, 0.0), Vector3(0.46, 0.09, 0.32), DARK_GOLD)
	for side in [-1.0, 1.0]:
		builder.add_blob(Vector3(0.38 * side, 1.18, 0.0), Vector3(0.21, 0.14, 0.2), GOLD, 6)


func _add_shield(builder: RefCounted) -> void:
	builder.swing_from(SHOULDER_HEIGHT, ARM_SWING * 0.5)
	builder.add_box(Vector3(-0.42, 0.86, 0.4), Vector3(0.52, 0.62, 0.07), DARK_GOLD)
	builder.add_box(Vector3(-0.42, 0.86, 0.43), Vector3(0.42, 0.52, 0.06), CAPE)
	builder.add_blob(Vector3(-0.42, 0.86, 0.47), Vector3(0.1, 0.1, 0.05), GOLD, 6)
	builder.stop_swinging()


func _add_greatsword(builder: RefCounted) -> void:
	builder.swing_from(SHOULDER_HEIGHT, -ARM_SWING)
	var tilt := Vector3(40.0, 0.0, 0.0)
	builder.add_box(Vector3(0.38, 0.8, 0.3), Vector3(0.07, 0.3, 0.07), GRIP, tilt)
	builder.add_box(Vector3(0.38, 0.93, 0.41), Vector3(0.34, 0.07, 0.1), GOLD, tilt)
	builder.add_tapered_box(Vector3(0.38, 1.27, 0.7), Vector3(0.18, 0.84, 0.05), 0.55, STEEL, tilt)
	builder.stop_swinging()
