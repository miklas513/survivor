extends RefCounted

const SIZE := 1.55
const HIP_HEIGHT := 0.7
const LEG_SWING := 0.45
const NECK_SWING := 0.12
const NECK_PIECES := 5
const NECKS := 3
const SCALE := Color(0.2, 0.46, 0.4)
const DARK_SCALE := Color(0.12, 0.28, 0.3)
const BELLY := Color(0.72, 0.76, 0.42)
const SPINE := Color(0.72, 0.24, 0.42)
const FANG := Color(0.98, 0.95, 0.86)
const VENOM := Color(0.72, 1.0, 0.2)


func build(builder: RefCounted) -> void:
	builder.scale_everything(SIZE)
	for side in [-1.0, 1.0]:
		_add_leg(builder, Vector3(0.56 * side, 0.0, 0.42), LEG_SWING * side)
		_add_leg(builder, Vector3(0.56 * side, 0.0, -0.5), -LEG_SWING * side)
	builder.bob_with_steps()
	_add_body(builder)
	for neck in NECKS:
		_add_neck(builder, neck - 1.0)


func _add_leg(builder: RefCounted, place: Vector3, swing: float) -> void:
	builder.swing_from(HIP_HEIGHT, swing)
	builder.add_blob(place + Vector3.UP * 0.46, Vector3(0.24, 0.36, 0.28), DARK_SCALE, 7)
	builder.add_blob(place + Vector3(0.0, 0.12, 0.08), Vector3(0.24, 0.14, 0.32), SCALE, 6)
	builder.stop_swinging()


func _add_body(builder: RefCounted) -> void:
	builder.add_blob(Vector3(0.0, 0.82, 0.0), Vector3(0.66, 0.5, 0.9), SCALE, 9)
	builder.add_blob(Vector3(0.0, 0.66, 0.36), Vector3(0.5, 0.42, 0.6), BELLY, 8)
	for piece in 4:
		var place := Vector3(0.0, 0.7 - 0.13 * piece, -0.9 - 0.32 * piece)
		var width := 0.38 - 0.08 * piece
		builder.add_blob(place, Vector3(width, width * 0.8, 0.32), DARK_SCALE, 7)
	for spike in 5:
		builder.add_cone(Vector3(0.0, 1.36 - 0.1 * absf(spike - 1.5), 0.36 - 0.34 * spike), 0.1, 0.4, SPINE, Vector3(-24.0, 0.0, 0.0), 4)


func _add_neck(builder: RefCounted, side: float) -> void:
	builder.swing_from(1.1, NECK_SWING * (side + 0.5))
	var tip := Vector3.ZERO
	for piece in NECK_PIECES:
		var share := piece / float(NECK_PIECES - 1)
		tip = Vector3(side * 0.95 * share, 1.05 + 1.25 * share - 0.2 * absf(side) * share, 0.5 + 0.4 * sin(share * PI) + 0.18 * share)
		var width := 0.25 - 0.07 * share
		builder.add_blob(tip, Vector3(width, 0.26, width), SCALE if piece % 2 == 0 else DARK_SCALE, 7)
	_add_head(builder, tip + Vector3(0.0, 0.18, 0.12), side)
	builder.stop_swinging()


func _add_head(builder: RefCounted, place: Vector3, side: float) -> void:
	builder.add_blob(place, Vector3(0.24, 0.2, 0.27), SCALE, 7)
	builder.add_tapered_box(place + Vector3(0.0, 0.0, 0.32), Vector3(0.28, 0.14, 0.36), 0.85, SCALE)
	builder.add_box(place + Vector3(0.0, -0.13, 0.28), Vector3(0.24, 0.08, 0.36), BELLY, Vector3(14.0, 0.0, 0.0))
	builder.add_cone(place + Vector3(0.06 * side, 0.26, -0.16), 0.09, 0.4, SPINE, Vector3(-46.0, 0.0, 0.0), 4)
	for eye in [-1.0, 1.0]:
		builder.add_box(place + Vector3(0.15 * eye, 0.1, 0.18), Vector3(0.09, 0.08, 0.1), builder.glowing(VENOM))
		builder.add_cone(place + Vector3(0.1 * eye, -0.1, 0.46), 0.03, 0.16, FANG, Vector3(180.0, 0.0, 0.0), 4)
