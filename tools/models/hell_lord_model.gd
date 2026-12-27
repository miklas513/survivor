extends "res://tools/models/demon_model.gd"

const SKIN := Color(0.56, 0.1, 0.1)
const DARK_SKIN := Color(0.3, 0.05, 0.09)
const LAVA := Color(1.0, 0.55, 0.12)
const GOLD := Color(1.0, 0.76, 0.26)
const SIZE := 1.85
const BULK := 1.35
const WING_LENGTH := 1.3
const CROWN_SPIKES := 6


func _init() -> void:
	super(SKIN, DARK_SKIN, LAVA, SIZE, BULK, WING_LENGTH)


func build(builder: RefCounted) -> void:
	super(builder)
	for index in CROWN_SPIKES:
		var angle := TAU * index / CROWN_SPIKES
		var place := Vector3(sin(angle) * 0.17, 1.96, 0.08 + cos(angle) * 0.17)
		builder.add_cone(place, 0.05, 0.24, GOLD, Vector3.ZERO, 4)
	builder.swing_from(SHOULDER_HEIGHT, -ARM_SWING)
	builder.add_box(Vector3(0.72, 0.62, 0.36), Vector3(0.09, 0.09, 0.5), HORN)
	builder.add_box(Vector3(0.72, 0.62, 0.62), Vector3(0.46, 0.1, 0.1), GOLD)
	builder.add_tapered_box(Vector3(0.72, 0.66, 1.3), Vector3(0.26, 1.35, 0.08), 0.3, builder.glowing(LAVA), Vector3(86.0, 0.0, 0.0))
	builder.stop_swinging()
