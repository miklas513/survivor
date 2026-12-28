extends RefCounted

const LENGTH := 3.2
const COLUMNS := 3
const SANDSTONE := Color(0.82, 0.66, 0.42)
const DARK_SANDSTONE := Color(0.6, 0.46, 0.3)
const LIGHT_SANDSTONE := Color(0.92, 0.78, 0.54)
const LAPIS := Color(0.14, 0.34, 0.72)
const COURSES: Array[int] = [4, 3, 1]
const COURSE_HEIGHT := 0.55


func build(builder: RefCounted) -> void:
	var colors: Array[Color] = [SANDSTONE, DARK_SANDSTONE, LIGHT_SANDSTONE]
	var width := LENGTH / COLUMNS
	for column in COLUMNS:
		var x := (column + 0.5) * width - LENGTH * 0.5
		for course in COURSES[column]:
			var place := Vector3(x, (course + 0.5) * COURSE_HEIGHT, 0.0)
			var size := Vector3(width - 0.05, COURSE_HEIGHT - 0.05, 0.94)
			builder.add_box(place, size, colors[(course * 2 + column) % colors.size()])
	for side in [-1.0, 1.0]:
		builder.add_box(Vector3(-0.53, 1.2, 0.48 * side), Vector3(2.0, 0.2, 0.06), LAPIS)
		builder.add_blob(Vector3(1.1, 0.12, 0.7 * side), Vector3(0.36, 0.26, 0.26), DARK_SANDSTONE, 5)
