extends "res://tools/sculpt/parts/crystal_spires.gd"

const SIZE := 0.92


func _init() -> void:
	glass = Color(0.045, 0.23, 0.34)
	edge = Color(0.075, 0.33, 0.44)
	vein = Color(0.45, 0.95, 1.0)
	rock = Color(0.34, 0.26, 0.19)


func build(s: Sculpture) -> void:
	s.scale_everything(SIZE)
	super(s)


func get_look() -> Dictionary:
	return {"brightness": 1.45, "rim_strength": 0.9, "rim_color": Color(0.55, 0.78, 0.86), "eye_glow": 1.2}
