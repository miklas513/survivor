extends "res://tools/sculpt/parts/spider.gd"

const Mineral := preload("res://tools/sculpt/parts/mineral.gd")
const SHARD := Color(0.085, 0.315, 0.450)


func _init() -> void:
	shell = Color(0.31, 0.35, 0.40)
	joint = Color(0.14, 0.16, 0.20)
	marking = Color(0.17, 0.27, 0.33)
	fang = Color(0.62, 0.56, 0.46)
	glow = Color(0.50, 0.95, 1.0)
	size = 1.0


func add_back(s: Sculpture) -> void:
	for shard: Array in [
		[Vector3(0.01, 0.78, -0.36), Vector3(0.04, 0.40, -0.10), 0.135, false],
		[Vector3(-0.13, 0.75, -0.28), Vector3(-0.20, 0.20, 0.04), 0.095, true],
		[Vector3(0.14, 0.75, -0.44), Vector3(0.21, 0.26, -0.12), 0.105, false],
		[Vector3(-0.07, 0.73, -0.58), Vector3(-0.10, 0.16, -0.22), 0.090, true],
	]:
		Mineral.add_growth(s, shard[0], shard[1], shard[2], SHARD, joint, 1, shard[3])


func get_look() -> Dictionary:
	return {"brightness": 1.5, "rim_strength": 0.9, "eye_glow": 1.5}
