extends "res://tools/sculpt/parts/rotten_tree.gd"


func _init() -> void:
	bark = Color(0.60, 0.46, 0.29)
	dark_bark = Color(0.36, 0.26, 0.17)
	moss = Color(0.13, 0.13, 0.07)
	size = 1.0
	triangles = 1700


func get_look() -> Dictionary:
	return {"brightness": 1.6, "rim_strength": 0.7, "rim_color": Color(0.72, 0.74, 0.60), "eye_glow": 1.7}
