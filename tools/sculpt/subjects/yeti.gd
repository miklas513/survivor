extends "res://tools/sculpt/parts/yeti.gd"

const BLOOD := Color(0.20, 0.035, 0.030)


func _init() -> void:
	size = 1.06
	triangles = 1450
	claw = BLOOD.lerp(claw, 0.5)


func get_look() -> Dictionary:
	return {"brightness": 1.45, "rim_strength": 0.8, "eye_glow": 1.6}
