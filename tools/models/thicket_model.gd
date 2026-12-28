extends RefCounted

const LENGTH := 4.4
const CLUMPS := 11
const LEAF := Color(0.2, 0.33, 0.17)
const DARK_LEAF := Color(0.13, 0.23, 0.14)
const LIGHT_LEAF := Color(0.29, 0.42, 0.2)
const TWIG := Color(0.5, 0.33, 0.22)
const BERRY := Color(0.95, 0.2, 0.35)


func build(builder: RefCounted) -> void:
	var colors: Array[Color] = [LEAF, DARK_LEAF, LIGHT_LEAF, DARK_LEAF]
	for clump in CLUMPS:
		var x := LENGTH * (clump / float(CLUMPS - 1) - 0.5)
		var side := 0.3 * (1.0 if clump % 2 == 0 else -1.0)
		var height := 0.42 + 0.11 * (clump * 5 % 4)
		var center := Vector3(x, height, side)
		builder.add_blob(center, Vector3(0.55, height, 0.42), colors[clump % colors.size()], 5 + clump % 3)
		_add_thorns(builder, center, height, clump)
		if clump % 2 == 0:
			_add_berries(builder, center, height)


func _add_thorns(builder: RefCounted, center: Vector3, height: float, clump: int) -> void:
	for turn in 4:
		var angle := turn * 1.6 + clump * 1.1
		var direction := Vector3(cos(angle), 0.0, sin(angle))
		var place := center + direction * 0.36 + Vector3.UP * height * 0.75
		var tilt := Vector3(rad_to_deg(sin(angle) * 0.8), 0.0, -rad_to_deg(cos(angle) * 0.8))
		builder.add_cone(place, 0.07, 0.8, TWIG, tilt, 4)


func _add_berries(builder: RefCounted, center: Vector3, height: float) -> void:
	for berry in 3:
		var angle := center.x + berry * 2.1
		var place := center + Vector3(cos(angle) * 0.34, height * 0.72, sin(angle) * 0.34)
		builder.add_blob(place, Vector3.ONE * 0.11, builder.glowing(BERRY), 5)
