extends RefCounted

const LENGTH := 9.6
const COLUMNS := 8
const ROWS := 3
const STONE := Color(0.62, 0.55, 0.56)
const DARK_STONE := Color(0.48, 0.42, 0.45)
const PALE_STONE := Color(0.74, 0.67, 0.64)
const CRACK := Color(1.0, 0.6, 0.25)
const MISSING_TOP: Array[int] = [2, 5, 6]


func build(builder: RefCounted) -> void:
	var colors: Array[Color] = [STONE, PALE_STONE, DARK_STONE]
	var size := Vector3(LENGTH / COLUMNS, 0.62, 0.92)
	for column in COLUMNS:
		var x := (column + 0.5) * size.x - LENGTH * 0.5
		for row in ROWS:
			if row == ROWS - 1 and column in MISSING_TOP:
				continue
			var lean := Vector3(0.0, 4.0 * ((column + row) % 3 - 1), 3.0 * ((column * 2 + row) % 3 - 1))
			var place := Vector3(x, (row + 0.5) * size.y, 0.06 * ((column + row) % 3 - 1))
			builder.add_box(place, size - Vector3.ONE * 0.08, colors[(column + row * 2) % 3], lean)
	for side in [-1.0, 1.0]:
		_add_crack(builder, Vector3(-1.4, 0.95, 0.5 * side))
		_add_crack(builder, Vector3(2.2, 0.8, 0.5 * side))
		for stone in 4:
			var place := Vector3(-3.6 + stone * 2.3, 0.12, (0.75 + 0.1 * (stone % 2)) * side)
			builder.add_blob(place, Vector3(0.26, 0.2, 0.22), colors[stone % 3], 5)


func _add_crack(builder: RefCounted, center: Vector3) -> void:
	var glow: Color = builder.glowing(CRACK)
	builder.add_box(center + Vector3(0.0, 0.4, 0.0), Vector3(0.1, 0.62, 0.1), glow, Vector3(0.0, 0.0, 28.0))
	builder.add_box(center, Vector3(0.1, 0.5, 0.1), glow, Vector3(0.0, 0.0, -35.0))
	builder.add_box(center - Vector3(0.0, 0.4, 0.0), Vector3(0.1, 0.55, 0.1), glow, Vector3(0.0, 0.0, 22.0))
	builder.add_box(center + Vector3(0.3, 0.1, 0.0), Vector3(0.08, 0.5, 0.1), glow, Vector3(0.0, 0.0, -70.0))
