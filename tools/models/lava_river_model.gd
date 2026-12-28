extends RefCounted

const LENGTH := 20.0
const WIDTH := 2.6
const LAVA := Color(1.0, 0.36, 0.04)
const HOT_LAVA := Color(1.0, 0.72, 0.18)
const CRUST := Color(0.3, 0.1, 0.07)
const RIM := Color(0.24, 0.19, 0.21)
const DARK_RIM := Color(0.15, 0.11, 0.14)
const RIM_LENGTH := 15.4
const RIM_STONES := 18
const STREAKS := 9


func build(builder: RefCounted) -> void:
	builder.add_box(Vector3(0.0, 0.03, 0.0), Vector3(LENGTH, 0.08, WIDTH), builder.glowing(LAVA))
	for streak in STREAKS:
		var x := (LENGTH - 2.0) * (streak / float(STREAKS - 1) - 0.5)
		var z := 0.55 * sin(streak * 1.9)
		builder.add_blob(Vector3(x, 0.08, z), Vector3(1.0, 0.05, 0.22), builder.glowing(HOT_LAVA), 7)
		builder.add_blob(Vector3(x + 1.0, 0.08, -z), Vector3(0.45, 0.07, 0.3), CRUST, 6)
	for stone in RIM_STONES:
		var x := RIM_LENGTH * (stone / float(RIM_STONES - 1) - 0.5)
		for side in [-1.0, 1.0]:
			var size := 0.34 + 0.1 * ((stone * 3 + int(side)) % 4)
			var color := RIM if (stone + int(side)) % 3 == 0 else DARK_RIM
			var place := Vector3(x, 0.08, side * WIDTH * 0.5)
			builder.add_blob(place, Vector3(size * 1.3, size * 0.75, size), color, 6)
