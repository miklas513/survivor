extends RefCounted

const StoneBuilder := preload("res://tools/models/stone_builder.gd")
const Cell := StoneBuilder.Cell
const SIDES: Array[float] = [-1.0, 1.0]
const HALF := 0.55
const AXLE := Vector3(0.0, 1.35, -0.25)
const SPOON := Vector3(0.0, 2.55, 1.05)


func build(builder: StoneBuilder) -> void:
	for side in SIDES:
		var x := HALF * side
		builder.add_rod(Cell.BANNER, Vector3(x, 0.42, -1.15), Vector3(x, 0.42, 1.15), 0.15, 0.15)
		builder.add_rod(Cell.BANNER, Vector3(x, 0.45, -0.95), AXLE + Vector3(x, 0.12, 0.0), 0.11, 0.11)
		builder.add_rod(Cell.BANNER, Vector3(x, 0.45, 0.65), AXLE + Vector3(x, 0.12, 0.0), 0.11, 0.11)
		_add_wheel(builder, Vector3(0.82 * side, 0.50, -0.75))
		_add_wheel(builder, Vector3(0.82 * side, 0.50, 0.75))
	for z: float in [-1.0, 0.95]:
		builder.add_rod(Cell.BANNER, Vector3(-HALF, 0.46, z), Vector3(HALF, 0.46, z), 0.13, 0.13)
	builder.add_rod(Cell.IRON, AXLE - Vector3.RIGHT * 0.75, AXLE + Vector3.RIGHT * 0.75, 0.10, 0.10)
	builder.add_rod(Cell.BANNER, AXLE - (SPOON - AXLE) * 0.40, SPOON, 0.14, 0.10)
	builder.add_block(AXLE - (SPOON - AXLE) * 0.48, Vector3(0.75, 0.62, 0.62), Vector3(20.0, 0.0, 0.0), 0.9, 0.10)
	builder.add_block(SPOON + Vector3.UP * 0.18, Vector3(0.46, 0.42, 0.46), Vector3(12.0, 30.0, 8.0), 1.25, 0.12)
	builder.add_rod(Cell.IRON, SPOON - Vector3.UP * 0.10, SPOON + Vector3.UP * 0.06, 0.20, 0.34)


func _add_wheel(builder: StoneBuilder, middle: Vector3) -> void:
	for spoke in 4:
		var way := Vector3.UP.rotated(Vector3.RIGHT, PI * spoke / 4.0) * 0.40
		builder.add_rod(Cell.BANNER, middle - way, middle + way, 0.13, 0.13)
	builder.add_rod(Cell.IRON, middle - Vector3.RIGHT * 0.14, middle + Vector3.RIGHT * 0.14, 0.12, 0.12)
