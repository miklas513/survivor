extends RefCounted

const LENGTH := 11.0
const BOULDERS := 8
const ROCK := Color(0.36, 0.33, 0.44)
const DARK_ROCK := Color(0.26, 0.24, 0.34)
const LIGHT_ROCK := Color(0.46, 0.43, 0.54)
const TOP := Color(0.2, 0.18, 0.27)
const TIMBER := Color(0.6, 0.42, 0.24)
const LAMP := Color(1.0, 0.75, 0.3)


func build(builder: RefCounted) -> void:
	var colors: Array[Color] = [ROCK, DARK_ROCK, LIGHT_ROCK]
	builder.add_tapered_box(Vector3(0.0, 0.55, 0.0), Vector3(LENGTH - 0.4, 1.1, 2.1), 0.9, DARK_ROCK)
	for boulder in BOULDERS:
		var x := (LENGTH - 1.6) * (boulder / float(BOULDERS - 1) - 0.5)
		var tall := 1.1 + 0.15 * (boulder * 3 % 4)
		var turn := Vector3(0.0, boulder * 37.0, 0.0)
		var size := Vector3(1.75, tall, 1.75)
		builder.add_tapered_box(Vector3(x, tall * 0.5, 0.0), size, 0.72, colors[boulder % 3], turn)
		builder.add_tapered_box(Vector3(x, tall + 0.05, 0.0), Vector3(1.24, 0.2, 1.24), 0.7, TOP, turn)
	for side in [-1.0, 1.0]:
		var end: float = side * (LENGTH * 0.5 - 0.35)
		for edge in [-0.95, 0.95]:
			builder.add_box(Vector3(end, 0.8, edge), Vector3(0.3, 1.6, 0.3), TIMBER)
		builder.add_box(Vector3(end, 1.7, 0.0), Vector3(0.36, 0.3, 2.5), TIMBER)
		builder.add_gem(Vector3(end + side * 0.3, 1.3, 0.0), 0.16, 0.45, builder.glowing(LAMP), 5)
