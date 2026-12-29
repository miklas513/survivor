extends "res://tools/sculpt/parts/spider.gd"


func _init() -> void:
	shell = Color(0.66, 0.60, 0.54)
	joint = Color(0.26, 0.20, 0.25)
	marking = Color(0.50, 0.14, 0.42)
	size = 1.04


func add_back(s: Sculpture) -> void:
	s.paint(Surface.GLOW, glow)
	s.path([Vector3(0.0, 0.850, -0.26), Vector3(0.02, 0.852, -0.37), Vector3(-0.015, 0.822, -0.50)], [0.004, 0.017, 0.004])


func get_look() -> Dictionary:
	return {"brightness": 1.35, "eye_glow": 1.6}
