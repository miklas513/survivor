extends "res://tools/models/spider_model.gd"

const SHELL := Color(0.42, 0.2, 0.5)
const DARK_SHELL := Color(0.24, 0.12, 0.34)
const CRYSTAL := Color(1.0, 0.45, 0.85)
const GOLD := Color(1.0, 0.78, 0.28)
const SIZE := 2.5
const CROWN_SPIKES := 5


func _init() -> void:
	super(SHELL, DARK_SHELL, CRYSTAL, SIZE)


func build(builder: RefCounted) -> void:
	super(builder)
	builder.add_blob(Vector3(0.0, 0.74, 0.28), Vector3(0.24, 0.06, 0.22), GOLD, 8)
	for index in CROWN_SPIKES:
		var angle := TAU * index / CROWN_SPIKES
		var place := Vector3(sin(angle) * 0.18, 0.86, 0.28 + cos(angle) * 0.16)
		builder.add_cone(place, 0.05, 0.24, GOLD, Vector3.ZERO, 4)
	for side in [-1.0, 1.0]:
		var tilt := Vector3(-30.0, 0.0, -48.0 * side)
		builder.add_cone(Vector3(0.36 * side, 0.92, -0.5), 0.12, 0.6, builder.glowing(CRYSTAL), tilt, 5)
