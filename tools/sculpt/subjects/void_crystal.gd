extends RefCounted

const Sculpture := preload("res://tools/sculpt/sculpture.gd")
const Surface := Sculpture.Surface
const GLASS := Color(0.15, 0.14, 0.18)
const EDGE := Color(0.25, 0.23, 0.29)
const VEIN := Color(0.74, 0.30, 1.0)
const ROCK := Color(0.30, 0.29, 0.31)
const SPIRES: Array[Array] = [
	[Vector3(0.0, 0.0, 0.0), Vector3(0.10, 2.15, -0.06), 0.36],
	[Vector3(-0.30, 0.0, 0.10), Vector3(-0.66, 1.40, 0.20), 0.27],
	[Vector3(0.34, 0.0, 0.06), Vector3(0.74, 1.18, 0.16), 0.25],
	[Vector3(0.06, 0.0, 0.34), Vector3(0.16, 0.92, 0.72), 0.23],
	[Vector3(-0.08, 0.0, -0.34), Vector3(-0.26, 1.10, -0.68), 0.25],
]


func build(s: Sculpture) -> void:
	s.cell = 0.022
	s.triangles = 620
	for index in SPIRES.size():
		var root: Vector3 = SPIRES[index][0]
		var tip: Vector3 = SPIRES[index][1]
		var wide: float = SPIRES[index][2]
		var facing := Vector3(sin(index * 1.3), 0.0, cos(index * 1.3))
		s.paint(Surface.CRYSTAL, GLASS if index % 2 == 0 else EDGE)
		s.blade(root - (tip - root) * 0.08, tip, wide * 1.7, wide * 1.2, facing, 0.55)
		s.paint(Surface.GLOW, VEIN)
		var across := (tip - root).cross(facing).normalized()
		s.path(
			[root.lerp(tip, 0.12) + facing * wide * 0.56, root.lerp(tip, 0.32) + facing * wide * 0.60 + across * 0.03, root.lerp(tip, 0.55) + facing * wide * 0.52],
			[0.026, 0.018, 0.004]
		)
	s.paint(Surface.STONE, ROCK, 0.35)
	for rock in 7:
		var way := Vector3(cos(rock * 0.9), 0.0, sin(rock * 0.9)) * (0.52 + 0.10 * (rock % 2))
		s.block(way + Vector3.UP * 0.08, Vector3(0.34, 0.24, 0.28), Vector3(16.0 * sin(rock * 2.0), rock * 50.0, 12.0), 0.8, 0.02)


func get_shader() -> String:
	return "scenery_sculpted"


func get_look() -> Dictionary:
	return {"brightness": 1.5, "rim_strength": 0.8, "rim_color": Color(0.58, 0.54, 0.70), "eye_glow": 1.5}
