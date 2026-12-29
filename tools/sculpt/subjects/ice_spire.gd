extends RefCounted

const Sculpture := preload("res://tools/sculpt/sculpture.gd")
const Mineral := preload("res://tools/sculpt/parts/mineral.gd")
const Surface := Sculpture.Surface
const ICE := Color(0.22, 0.38, 0.46)
const ROCK := Color(0.24, 0.25, 0.28)
const WIND := Vector3(0.42, 0.0, -0.20)
const STONES := 9
const SPIRES: Array[Vector4] = [
	Vector4(-0.10, 0.02, 1.72, 0.40), Vector4(0.26, -0.20, 1.16, 0.34), Vector4(-0.36, 0.22, 0.98, 0.32),
	Vector4(0.16, 0.34, 0.76, 0.28), Vector4(-0.30, -0.30, 1.22, 0.30), Vector4(0.48, 0.12, 0.60, 0.26),
	Vector4(-0.06, -0.46, 0.70, 0.24)
]


func build(s: Sculpture) -> void:
	s.cell = 0.020
	s.triangles = 750
	for index in SPIRES.size():
		var spire := SPIRES[index]
		var root := Vector3(spire.x, 0.06, spire.y)
		var way := Vector3.UP * spire.z + WIND * spire.z * (0.75 + 0.15 * (index % 3))
		Mineral.add_shard(s, root, way, spire.w, ICE.darkened(0.12 * (index % 3)), index % 3 == 1)
	for stone in STONES:
		var angle := TAU * stone / STONES + 0.2
		var out := Vector3(cos(angle), 0.0, sin(angle)) * (0.46 + 0.14 * (stone % 3))
		s.paint(Surface.FROSTED if stone % 3 == 0 else Surface.CRAG, ROCK)
		var wide := 0.34 + 0.20 * absf(sin(stone * 1.9))
		s.boulder(out + Vector3.UP * wide * 0.12, Vector3(wide * 1.25, wide * 0.62, wide * 0.80), Vector3(26.0 * sin(stone * 2.0), stone * 71.0, 22.0 * cos(stone * 2.7)), 0.66)


func get_shader() -> String:
	return "scenery_sculpted"


func get_look() -> Dictionary:
	return {"brightness": 1.75, "rim_strength": 0.8, "rim_color": Color(0.60, 0.68, 0.76), "eye_glow": 1.0}
