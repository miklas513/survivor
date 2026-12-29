extends "res://tools/sculpt/parts/armored_knight.gd"


func _init() -> void:
	steel = Color(0.40, 0.42, 0.50)
	trim = Color(0.20, 0.19, 0.24)
	cloth = Color(0.16, 0.13, 0.22)
	glow = Color(1.0, 0.17, 0.12)


func get_look() -> Dictionary:
	return {"brightness": 1.5}
