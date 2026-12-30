extends "res://tools/sculpt/parts/canine_recipe.gd"

const IRON := Color(0.26, 0.25, 0.26)
const BONE := Color(0.62, 0.53, 0.38)
const EMBER := Color(1.0, 0.44, 0.10)
const PLATES := 7


func _init() -> void:
	fur = Color(0.31, 0.105, 0.060)
	chest = Color(0.16, 0.075, 0.055)
	socks = Color(0.12, 0.09, 0.08)
	tail_tip = Color(0.11, 0.08, 0.08)
	eye = Color(1.0, 0.74, 0.22)
	size = 1.26
	bushiness = 0.30
	ruff = 1.55


func add_extras() -> void:
	_s.triangles = 1400
	_s.paint(Surface.BONE, BONE)
	_s.melt(0.008)
	for plate in PLATES:
		var share := plate / float(PLATES - 1)
		var root := Vector3(0.0, 0.70 - 0.09 * share, 0.27 - 0.62 * share)
		_s.limb(root, root + Vector3(0.0, 0.21 - 0.09 * share, -0.13), 0.044, 0.004)
	for side in SIDES:
		for tooth in 3:
			var place := Vector3((0.022 + 0.007 * tooth) * side, 0.752, 0.650 - 0.042 * tooth)
			_s.limb(place, place + Vector3(0.0, -0.050 + 0.008 * tooth, 0.004), 0.011, 0.002)
	_s.melt(0.0)
	_s.paint(Surface.FLAME, EMBER)
	for side in SIDES:
		for crack in 3:
			var top := Vector3(0.085 * side, 0.625, 0.10 - 0.13 * crack)
			_s.path([top, top + Vector3(0.040 * side, -0.060, 0.020), top + Vector3(0.036 * side, -0.150, -0.010)], [0.008, 0.017, 0.006])
	_add_collar()


func _add_collar() -> void:
	var middle := Vector3(0.0, 0.660, 0.325)
	_s.paint(Surface.METAL, IRON)
	_s.hoop(middle, Vector2(0.138, 0.138), 0.034, Vector3(38.0, 0.0, 0.0))
	var frame := Basis(Vector3.RIGHT, deg_to_rad(38.0))
	for spike in 8:
		var way := frame * Vector3(cos(TAU * spike / 8.0), 0.0, sin(TAU * spike / 8.0))
		_s.limb(middle + way * 0.150, middle + way * 0.265, 0.028, 0.003)
	for link in 4:
		_s.hoop(Vector3(0.115 + 0.018 * link, 0.590 - 0.075 * link, 0.270 - 0.055 * link), Vector2(0.044, 0.044), 0.015, Vector3(90.0, 0.0, 30.0) if link % 2 == 0 else Vector3(0.0, 0.0, 70.0))


func get_look() -> Dictionary:
	return {"brightness": 1.75, "rim_strength": 0.9, "rim_color": Color(0.96, 0.66, 0.42), "eye_glow": 1.9}
