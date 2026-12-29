extends RefCounted

const Sculpture := preload("res://tools/sculpt/sculpture.gd")
const Mineral := preload("res://tools/sculpt/parts/mineral.gd")
const Surface := Sculpture.Surface
const ICE := Color(0.17, 0.36, 0.46)
const ROCK := Color(0.22, 0.23, 0.26)
const SIDE_SHARDS := 4


func build(s: Sculpture) -> void:
	s.cell = 0.014
	s.triangles = 260
	s.texture_size = 128
	Mineral.add_shard(s, Vector3(0.0, 0.05, 0.0), Vector3(0.05, 1.15, 0.03), 0.20, ICE)
	for shard in SIDE_SHARDS:
		var angle := TAU * shard / SIDE_SHARDS + 0.4
		var out := Vector3(cos(angle), 0.0, sin(angle))
		Mineral.add_shard(s, out * 0.08, out * 0.20 + Vector3.UP * (0.42 + 0.14 * (shard % 2)), 0.12, ICE.darkened(0.15), shard == 2)
		s.paint(Surface.FROSTED, ROCK)
		s.boulder(out.rotated(Vector3.UP, 0.7) * 0.18 + Vector3.UP * 0.03, Vector3(0.15, 0.11, 0.12), Vector3(20.0, shard * 60.0, 14.0))


func get_look() -> Dictionary:
	return {"brightness": 1.9, "rim_strength": 1.0, "rim_color": Color(0.66, 0.80, 0.90), "eye_glow": 1.5}
