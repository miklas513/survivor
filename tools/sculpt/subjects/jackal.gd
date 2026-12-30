extends "res://tools/sculpt/parts/canine_recipe.gd"

const GOLD := Color(0.56, 0.38, 0.13)
const LINEN := Color(0.50, 0.46, 0.38)
const RIB := Color(0.13, 0.11, 0.12)


func _init() -> void:
	fur = Color(0.072, 0.064, 0.068)
	chest = Color(0.13, 0.10, 0.10)
	socks = Color(0.050, 0.045, 0.055)
	tail_tip = Color(0.045, 0.040, 0.050)
	eye = Color(1.0, 0.62, 0.14)
	size = 1.14
	bushiness = 0.55
	ruff = 0.80


func add_extras() -> void:
	_s.triangles = 1350
	_s.paint(Surface.FUR, fur)
	_s.melt(0.012)
	for side in SIDES:
		_s.limb(Vector3(0.066 * side, 0.850, 0.410), Vector3(0.165 * side, 1.150, 0.370), 0.062, 0.006, 0.42, Vector3(0.3 * side, 0.0, 1.0))
	_s.melt(0.006)
	_s.paint(Surface.SKIN, RIB, 0.5)
	for side in SIDES:
		for rib in 4:
			var depth := 0.10 - 0.075 * rib
			_s.path([Vector3(0.050 * side, 0.640, depth), Vector3(0.128 * side, 0.545, depth + 0.010), Vector3(0.090 * side, 0.440, depth + 0.040)], [0.012, 0.017, 0.008])
	_s.melt(0.0)
	_s.paint(Surface.METAL, GOLD)
	_s.hoop(Vector3(0.0, 0.660, 0.335), Vector2(0.112, 0.112), 0.026, Vector3(38.0, 0.0, 0.0))
	_s.hoop(Vector3(0.0, 0.620, 0.300), Vector2(0.126, 0.126), 0.019, Vector3(38.0, 0.0, 0.0))
	for side in SIDES:
		_s.hoop(Vector3(0.098 * side, 0.955, 0.392), Vector2(0.044, 0.030), 0.012, Vector3(0.0, 0.0, -14.0 * side))
	_s.paint(Surface.CLOTH, LINEN, 1.4)
	_s.path([Vector3(0.050, 0.655, -0.05), Vector3(0.165, 0.560, -0.12), Vector3(0.250, 0.380, -0.22)], [0.040, 0.038, 0.010], 0.42, Vector3(1.0, 0.0, 0.0))
	_s.path([Vector3(-0.050, 0.665, 0.04), Vector3(-0.165, 0.570, 0.00), Vector3(-0.250, 0.420, -0.10)], [0.038, 0.034, 0.010], 0.42, Vector3(-1.0, 0.0, 0.0))
	_s.hoop(Vector3(0.0, 0.530, -0.09), Vector2(0.122, 0.128), 0.020, Vector3(80.0, 0.0, 0.0))


func get_look() -> Dictionary:
	return {"brightness": 1.9, "rim_strength": 1.2, "rim_color": Color(0.78, 0.68, 0.62), "eye_glow": 1.8}
