extends "res://tools/sculpt/parts/canine_recipe.gd"

const FROST := Color(0.33, 0.33, 0.35)
const TOOTH := Color(0.72, 0.65, 0.48)
const SCAR := Color(0.34, 0.16, 0.15)
const MANE := 10
const TEETH := 3


func _init() -> void:
	fur = Color(0.215, 0.195, 0.19)
	chest = Color(0.36, 0.32, 0.28)
	socks = Color(0.13, 0.115, 0.11)
	tail_tip = Color(0.17, 0.16, 0.17)
	eye = Color(1.0, 0.78, 0.30)
	size = 1.26
	bushiness = 0.92
	ruff = 1.18


func add_extras() -> void:
	_s.triangles = 1350
	_s.melt(0.0)
	for tuft in MANE:
		var share := tuft / float(MANE - 1)
		for side in SIDES:
			var root := Vector3(0.045 * side, 0.735 - 0.115 * share, 0.330 - 0.560 * share)
			var way := Vector3(0.055 * side, 0.075 - 0.075 * share, -0.150)
			_s.paint(Surface.FUR, FROST if (tuft + int(side)) % 3 == 0 else fur.lightened(0.05 * (tuft % 3)))
			_s.path([root, root + way * 0.6, root + way + Vector3.DOWN * 0.03], [0.038, 0.026, 0.003], 0.6, Vector3.UP)
	for side in SIDES:
		for tuft in 5:
			var root := Vector3(0.112 * side, 0.610 - 0.030 * tuft, 0.300 - 0.045 * tuft)
			_s.paint(Surface.FUR, chest if tuft % 2 == 0 else fur, 1.4)
			_s.path([root, root + Vector3(0.072 * side, -0.080, -0.020), root + Vector3(0.100 * side, -0.190, -0.050)], [0.050, 0.036, 0.003], 0.6)
		for tuft in 4:
			var root := Vector3(0.050 * side, 0.440, 0.160 - 0.100 * tuft)
			_s.paint(Surface.FUR, chest.darkened(0.3))
			_s.limb(root, root + Vector3(0.015 * side, -0.100 - 0.02 * (tuft % 2), -0.030), 0.032, 0.003, 0.6)
	_add_jaws()


func _add_jaws() -> void:
	_s.refine(1.5)
	_s.paint(Surface.SKIN, SCAR, 0.4)
	_s.limb(Vector3(0.020, 0.830, 0.560), Vector3(0.075, 0.785, 0.500), 0.010, 0.006)
	_s.limb(Vector3(0.0, 0.722, 0.520), Vector3(0.0, 0.712, 0.640), 0.030, 0.018)
	_s.paint(Surface.BONE, TOOTH)
	for side in SIDES:
		for tooth in TEETH:
			var place := Vector3((0.020 + 0.008 * tooth) * side, 0.752, 0.655 - 0.040 * tooth)
			_s.limb(place, place + Vector3(0.004 * side, -0.036 + 0.008 * tooth, 0.004), 0.009, 0.002)
	_s.refine(1.0)


func get_look() -> Dictionary:
	return {"brightness": 1.45, "rim_strength": 0.9, "eye_glow": 1.6}
