extends "res://tools/models/mummy_model.gd"

const SIZE := 1.75
const GOLD := Color(1.0, 0.76, 0.24)
const BLUE := Color(0.13, 0.32, 0.72)
const SOUL := Color(0.3, 1.0, 0.86)


func _init() -> void:
	super(SOUL, SIZE)


func build(builder: RefCounted) -> void:
	super(builder)
	_add_headdress(builder)
	builder.add_tapered_box(Vector3(0.0, 0.62, 0.0), Vector3(0.68, 0.36, 0.5), 0.86, GOLD)
	builder.add_tapered_box(Vector3(0.0, 0.52, 0.25), Vector3(0.2, 0.5, 0.05), 1.0, BLUE)
	builder.add_blob(Vector3(0.0, 1.46, 0.0), Vector3(0.46, 0.12, 0.38), GOLD, 9)
	builder.add_blob(Vector3(0.0, 1.38, 0.04), Vector3(0.4, 0.09, 0.36), BLUE, 9)
	builder.add_gem(Vector3(0.0, 1.32, 0.38), 0.09, 0.24, builder.glowing(SOUL), 4)
	builder.add_tapered_box(Vector3(0.0, 0.84, -0.27), Vector3(0.9, 1.2, 0.06), 0.62, BLUE, Vector3(9.0, 0.0, 0.0))
	_add_staff(builder)


func _add_headdress(builder: RefCounted) -> void:
	builder.add_blob(Vector3(0.0, 1.92, -0.03), Vector3(0.34, 0.2, 0.33), GOLD, 8)
	builder.add_cone(Vector3(0.0, 2.1, 0.26), 0.07, 0.34, builder.glowing(SOUL), Vector3(18.0, 0.0, 0.0), 4)
	for side in [-1.0, 1.0]:
		for band in 4:
			var color := BLUE if band % 2 == 0 else GOLD
			builder.add_box(Vector3((0.3 + 0.035 * band) * side, 1.84 - 0.14 * band, 0.02), Vector3(0.14, 0.13, 0.32), color)
	builder.add_box(Vector3(0.0, 1.46, 0.27), Vector3(0.09, 0.3, 0.09), GOLD)


func _add_staff(builder: RefCounted) -> void:
	builder.swing_from(SHOULDER_HEIGHT, ARM_SWING)
	builder.add_box(Vector3(0.42, 1.2, 0.76), Vector3(0.07, 2.1, 0.07), GOLD, Vector3(4.0, 0.0, 0.0))
	builder.add_blob(Vector3(0.42, 2.34, 0.84), Vector3(0.2, 0.2, 0.06), GOLD, 8)
	builder.add_gem(Vector3(0.42, 2.34, 0.86), 0.13, 0.32, builder.glowing(SOUL), 6)
	builder.stop_swinging()
