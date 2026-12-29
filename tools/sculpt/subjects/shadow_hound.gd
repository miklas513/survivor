extends "res://tools/sculpt/parts/canine_recipe.gd"

const BONE := Color(0.72, 0.66, 0.52)
const HOLLOW := Color(0.02, 0.015, 0.02)
const SPINES := 7
const SPURS: Array[Vector3] = [Vector3(0.150, 0.60, 0.20), Vector3(0.155, 0.53, 0.13), Vector3(0.150, 0.58, -0.30)]


func _init() -> void:
	fur = Color(0.17, 0.15, 0.19)
	chest = Color(0.22, 0.18, 0.22)
	socks = Color(0.11, 0.10, 0.12)
	tail_tip = Color(0.30, 0.26, 0.34)
	eye = Color(1.0, 0.30, 0.12)
	size = 1.24
	bushiness = 0.6
	ruff = 1.15


func add_extras() -> void:
	_s.triangles = 1300
	_add_mask()
	_s.paint(Surface.BONE, BONE)
	_s.melt(0.01)
	for spine in SPINES:
		var share := spine / float(SPINES - 1)
		var root := Vector3(0.0, 0.68 - 0.06 * share, 0.20 - 0.56 * share)
		_s.limb(root, root + Vector3(0.0, 0.15 - 0.07 * share, -0.10), 0.026, 0.004)
	for rib in 4:
		for side in SIDES:
			var top := Vector3(0.075 * side, 0.60, 0.10 - 0.085 * rib)
			_s.path([top, top + Vector3(0.055 * side, -0.08, 0.01), top + Vector3(0.03 * side, -0.18, 0.03)], [0.013, 0.015, 0.006])
	_s.melt(0.0)
	for side in SIDES:
		for spur in SPURS:
			var root := Vector3(0.09 * side, spur.y, spur.z)
			_s.path([root, root + Vector3(0.085 * side, 0.05, -0.02), root + Vector3(spur.x * side, 0.10, -0.10)], [0.034, 0.026, 0.004])


func _add_mask() -> void:
	_s.refine(1.6)
	_s.paint(Surface.BONE, BONE)
	_s.melt(0.02)
	_s.egg(Vector3(0.0, 0.815, 0.470), Vector3(0.094, 0.074, 0.092))
	_s.limb(Vector3(0.0, 0.80, 0.52), Vector3(0.0, 0.775, 0.690), 0.054, 0.030)
	_s.melt(0.004)
	_s.paint(Surface.VOID, HOLLOW)
	_s.carve(func() -> void:
		for side in SIDES:
			_s.egg(Vector3(0.056 * side, 0.822, 0.550), Vector3(0.028, 0.020, 0.032), Vector3(0.0, 0.0, 20.0 * side))
			_s.egg(Vector3(0.012 * side, 0.795, 0.712), Vector3(0.008, 0.012, 0.020))
	)
	_s.melt(0.0)
	_s.paint(Surface.GLOW, eye)
	for side in SIDES:
		_s.egg(Vector3(0.053 * side, 0.822, 0.536), Vector3(0.010, 0.008, 0.010))
	_s.paint(Surface.BONE, BONE)
	for side in SIDES:
		for tooth in 3:
			var place := Vector3((0.024 + 0.008 * tooth) * side, 0.760, 0.690 - 0.045 * tooth)
			_s.limb(place, place + Vector3(0.0, -0.045 + 0.008 * tooth, 0.004), 0.010, 0.002)
		_s.path([Vector3(0.060 * side, 0.87, 0.42), Vector3(0.10 * side, 0.97, 0.34), Vector3(0.085 * side, 1.07, 0.24)], [0.026, 0.020, 0.004])
	_s.refine(1.0)


func get_look() -> Dictionary:
	return {"brightness": 1.75, "rim_strength": 1.1, "eye_glow": 1.6}
