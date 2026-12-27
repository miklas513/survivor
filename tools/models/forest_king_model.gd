extends RefCounted

const BARK := Color(0.46, 0.31, 0.2)
const DARK_BARK := Color(0.29, 0.19, 0.13)
const MOSS := Color(0.42, 0.66, 0.2)
const LEAF := Color(0.24, 0.52, 0.2)
const GOLD := Color(1.0, 0.76, 0.22)
const EMBER := Color(1.0, 0.45, 0.1)
const HOLLOW := Color(0.1, 0.06, 0.05)

const HIP_HEIGHT := 0.95
const SHOULDER_HEIGHT := 2.2
const LEG_SWING := 0.4
const ARM_SWING := 0.32
const CROWN_SPIKES := 6
const CROWN_RADIUS := 0.4


func build(builder: RefCounted) -> void:
	for side in [-1.0, 1.0]:
		_add_root_leg(builder, side)
	builder.bob_with_steps()
	_add_trunk(builder)
	_add_head(builder)
	_add_crown(builder)
	for side in [-1.0, 1.0]:
		_add_antler(builder, side)
		_add_arm(builder, side)


func _add_root_leg(builder: RefCounted, side: float) -> void:
	builder.swing_from(HIP_HEIGHT, LEG_SWING * side)
	builder.add_tapered_box(Vector3(0.4 * side, 0.55, 0.0), Vector3(0.55, 0.9, 0.55), 0.75, DARK_BARK)
	for toe in [-1.0, 0.0, 1.0]:
		var place := Vector3((0.4 + 0.2 * toe * side) * side, 0.11, 0.36)
		builder.add_box(place, Vector3(0.17, 0.22, 0.5), BARK, Vector3(8.0, 14.0 * toe, 0.0))
	builder.stop_swinging()


func _add_trunk(builder: RefCounted) -> void:
	builder.add_tapered_box(Vector3(0.0, 1.6, 0.0), Vector3(1.05, 1.4, 0.8), 1.35, BARK)
	builder.add_box(Vector3(0.0, 1.65, 0.46), Vector3(0.44, 0.56, 0.1), HOLLOW, Vector3(-9.0, 0.0, 0.0))
	builder.add_blob(Vector3(0.0, 1.65, 0.5), Vector3(0.16, 0.22, 0.1), builder.glowing(EMBER), 6)
	for side in [-1.0, 1.0]:
		builder.add_box(Vector3(0.38 * side, 1.4, 0.44), Vector3(0.12, 0.8, 0.1), DARK_BARK, Vector3(-7.0, 0.0, 6.0 * side))
		builder.add_blob(Vector3(0.78 * side, 2.35, 0.0), Vector3(0.48, 0.3, 0.48), MOSS)
		builder.add_blob(Vector3(0.95 * side, 2.55, -0.12), Vector3(0.28, 0.22, 0.28), LEAF, 6)


func _add_head(builder: RefCounted) -> void:
	builder.add_blob(Vector3(0.0, 2.72, 0.18), Vector3(0.46, 0.44, 0.44), BARK)
	builder.add_tapered_box(Vector3(0.0, 2.3, 0.45), Vector3(0.2, 0.42, 0.14), 2.6, LEAF)
	for side in [-1.0, 1.0]:
		var brow := Vector3(0.19 * side, 2.88, 0.56)
		builder.add_box(brow, Vector3(0.3, 0.09, 0.14), DARK_BARK, Vector3(0.0, 0.0, 18.0 * side))
		builder.add_box(Vector3(0.18 * side, 2.75, 0.56), Vector3(0.18, 0.13, 0.1), builder.glowing(EMBER))


func _add_crown(builder: RefCounted) -> void:
	builder.add_blob(Vector3(0.0, 3.06, 0.14), Vector3(0.44, 0.1, 0.44), GOLD)
	for spike in CROWN_SPIKES:
		var angle := TAU * spike / CROWN_SPIKES
		var place := Vector3(sin(angle) * CROWN_RADIUS, 3.24, cos(angle) * CROWN_RADIUS + 0.14)
		builder.add_cone(place, 0.1, 0.32, GOLD, Vector3.ZERO, 4)


func _add_antler(builder: RefCounted, side: float) -> void:
	builder.add_box(Vector3(0.62 * side, 3.18, 0.0), Vector3(0.13, 0.75, 0.13), DARK_BARK, Vector3(0.0, 0.0, -48.0 * side))
	builder.add_box(Vector3(0.95 * side, 3.62, 0.0), Vector3(0.1, 0.55, 0.1), DARK_BARK, Vector3(0.0, 0.0, -12.0 * side))
	builder.add_box(Vector3(0.68 * side, 3.5, 0.0), Vector3(0.09, 0.45, 0.09), DARK_BARK, Vector3(0.0, 0.0, 10.0 * side))
	builder.add_blob(Vector3(1.0 * side, 3.86, 0.0), Vector3(0.2, 0.16, 0.2), MOSS, 6)
	builder.add_blob(Vector3(0.64 * side, 3.72, 0.0), Vector3(0.16, 0.13, 0.16), LEAF, 6)


func _add_arm(builder: RefCounted, side: float) -> void:
	builder.swing_from(SHOULDER_HEIGHT, -ARM_SWING * side)
	builder.add_box(Vector3(1.0 * side, 1.8, 0.05), Vector3(0.34, 0.85, 0.36), BARK, Vector3(0.0, 0.0, 10.0 * side))
	builder.add_tapered_box(Vector3(1.1 * side, 1.15, 0.22), Vector3(0.5, 0.8, 0.5), 0.75, DARK_BARK, Vector3(-18.0, 0.0, 0.0))
	for claw in [-1.0, 0.0, 1.0]:
		var place := Vector3(1.1 * side + 0.16 * claw, 0.68, 0.46)
		builder.add_cone(place, 0.09, 0.42, BARK, Vector3(155.0, 0.0, 0.0), 4)
	builder.stop_swinging()
