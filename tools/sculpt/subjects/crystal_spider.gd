extends "res://tools/sculpt/parts/spider.gd"

const SHARD := Color(0.06, 0.33, 0.44)


func _init() -> void:
	shell = Color(0.30, 0.38, 0.46)
	joint = Color(0.14, 0.16, 0.20)
	marking = Color(0.16, 0.40, 0.50)
	fang = Color(0.62, 0.56, 0.46)
	glow = Color(0.50, 0.95, 1.0)
	size = 1.0


func add_back(s: Sculpture) -> void:
	s.paint(Surface.CRYSTAL, SHARD)
	for shard: Array in [
		[Vector3(0.0, 0.76, -0.36), Vector3(0.02, 0.42, -0.10), 0.15],
		[Vector3(-0.11, 0.74, -0.30), Vector3(-0.17, 0.27, 0.02), 0.11],
		[Vector3(0.12, 0.74, -0.44), Vector3(0.18, 0.28, -0.10), 0.11],
		[Vector3(-0.05, 0.72, -0.56), Vector3(-0.08, 0.26, -0.24), 0.10],
	]:
		s.blade(shard[0], shard[0] + shard[1], shard[2], shard[2] * 0.75, Vector3.BACK, 0.45)


func get_look() -> Dictionary:
	return {"brightness": 1.5, "rim_strength": 0.9, "eye_glow": 1.5}
