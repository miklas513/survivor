extends RefCounted

const LENGTH := 9.0
const HEIGHT := 1.9
const THICKNESS := 0.9
const COLUMNS := 6
const ROWS := 3
const STONE := Color(0.4, 0.38, 0.5)
const DARK_STONE := Color(0.3, 0.28, 0.4)
const LIGHT_STONE := Color(0.5, 0.48, 0.6)
const BANNER := Color(0.62, 0.1, 0.18)
const GOLD := Color(0.9, 0.7, 0.3)


func build(builder: RefCounted) -> void:
	var colors: Array[Color] = [STONE, DARK_STONE, LIGHT_STONE]
	builder.add_box(Vector3.UP * HEIGHT * 0.5, Vector3(LENGTH, HEIGHT, THICKNESS * 0.82), DARK_STONE)
	var brick := Vector3(LENGTH / COLUMNS - 0.06, HEIGHT / ROWS - 0.06, THICKNESS)
	for row in ROWS:
		for column in COLUMNS:
			var place := Vector3((column + 0.5) * LENGTH / COLUMNS - LENGTH * 0.5, (row + 0.5) * HEIGHT / ROWS, 0.0)
			builder.add_box(place, brick, colors[(row * 2 + column) % colors.size()])
	for merlon in COLUMNS:
		if merlon % 2 == 0:
			var place := Vector3((merlon + 0.5) * LENGTH / COLUMNS - LENGTH * 0.5, HEIGHT + 0.2, 0.0)
			builder.add_box(place, Vector3(0.9, 0.42, THICKNESS), STONE)
	for side in [-1.0, 1.0]:
		builder.add_box(Vector3(LENGTH * 0.5 * side, 1.15, 0.0), Vector3(1.2, 2.3, 1.3), LIGHT_STONE)
		builder.add_tapered_box(Vector3(LENGTH * 0.5 * side, 2.55, 0.0), Vector3(1.3, 0.5, 1.4), 0.4, DARK_STONE)
		builder.add_box(Vector3(0.0, 1.05, 0.48 * side), Vector3(0.9, 1.3, 0.05), BANNER)
		builder.add_box(Vector3(0.0, 1.72, 0.5 * side), Vector3(1.1, 0.09, 0.09), GOLD)
		builder.add_gem(Vector3(0.0, 1.12, 0.51 * side), 0.18, 0.5, GOLD, 4)
