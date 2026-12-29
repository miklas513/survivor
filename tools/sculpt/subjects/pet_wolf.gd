extends "res://tools/sculpt/parts/canine_recipe.gd"

const SCARF := Color(0.55, 0.08, 0.07)


func _init() -> void:
	fur = Color(0.46, 0.46, 0.48)
	chest = Color(0.74, 0.72, 0.68)
	socks = Color(0.66, 0.64, 0.60)
	tail_tip = Color(0.24, 0.24, 0.26)
	size = 1.32
	bushiness = 1.0
	ruff = 1.18


func add_extras() -> void:
	_s.paint(Surface.CLOTH, SCARF, 1.2)
	_s.hoop(Vector3(0.0, 0.640, 0.325), Vector2(0.104, 0.104), 0.040, Vector3(48.0, 0.0, 0.0))
	_s.melt(0.015)
	_s.path([Vector3(0.10, 0.62, 0.37), Vector3(0.13, 0.50, 0.40), Vector3(0.12, 0.40, 0.39)], [0.032, 0.036, 0.012], 0.5)
	_s.melt(0.0)
