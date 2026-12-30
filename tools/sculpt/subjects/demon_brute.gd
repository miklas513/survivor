extends "res://tools/sculpt/parts/demon.gd"

const IRON := Color(0.30, 0.29, 0.30)
const RUST := Color(0.30, 0.17, 0.11)
const HIDE := Color(0.23, 0.15, 0.10)
const SCAR := Color(0.40, 0.13, 0.10)


func _init() -> void:
	skin = Color(0.45, 0.375, 0.315)
	limbs = Color(0.33, 0.24, 0.21)
	claws = Color(0.14, 0.11, 0.11)
	horn = Color(0.125, 0.105, 0.100)
	glow = Color(1.0, 0.62, 0.16)
	relief = 0.4
	stoop = 17.0
	size = 1.20
	bulk = 1.55
	triangles = 1500
	leg_swing = 0.45


func add_clothes(s: Sculpture) -> void:
	s.drape_from(HIP_HEIGHT, 0.35)
	s.paint(Surface.LEATHER, HIDE)
	s.skirt(Vector3(0.0, 0.42, 0.0), Vector3(0.0, 0.84, 0.0), 0.300, 0.245, 0.85, Vector2(6.0, 0.050))
	s.stop_moving()
	s.paint(Surface.METAL, RUST)
	s.hoop(Vector3(0.0, 0.84, 0.0), Vector2(0.252, 0.205), 0.034)
	s.paint(Surface.METAL, IRON)
	s.egg(Vector3(0.0, 0.83, 0.215), Vector3(0.085, 0.080, 0.036))


func add_chest(s: Sculpture) -> void:
	s.paint(Surface.METAL, IRON)
	s.melt(0.010)
	s.egg(Vector3(-0.400, 1.340, -0.010), Vector3(0.205, 0.130, 0.200), Vector3(0.0, 0.0, 22.0))
	s.melt(0.0)
	s.paint(Surface.METAL, RUST)
	s.hoop(Vector3(-0.415, 1.300, -0.010), Vector2(0.205, 0.200), 0.022, Vector3(0.0, 0.0, 22.0))
	s.paint(Surface.METAL, IRON)
	for spike in 3:
		var root := Vector3(-0.400 - 0.045 * (spike - 1), 1.440, 0.110 * (spike - 1))
		s.limb(root, root + Vector3(-0.060, 0.200, 0.040 * (spike - 1)), 0.040, 0.004)
	s.paint(Surface.LEATHER, HIDE)
	s.path([Vector3(-0.280, 1.420, 0.130), Vector3(0.020, 1.180, 0.290), Vector3(0.290, 0.960, 0.130)], [0.034, 0.036, 0.034], 0.5, Vector3(0.0, 0.0, 1.0))
	s.path([Vector3(-0.280, 1.420, -0.160), Vector3(0.020, 1.200, -0.260), Vector3(0.290, 0.960, -0.130)], [0.034, 0.036, 0.034], 0.5, Vector3(0.0, 0.0, 1.0))
	s.paint(Surface.SKIN, SCAR, 0.4)
	for scar in 3:
		s.limb(Vector3(0.070 + 0.050 * scar, 1.300, 0.262 - 0.020 * scar), Vector3(0.130 + 0.050 * scar, 1.120, 0.235 - 0.020 * scar), 0.013, 0.007)
	s.paint(Surface.BONE, horn)
	for spine in 4:
		var root := Vector3(0.0, 1.38 - 0.13 * spine, -0.215)
		s.limb(root, root + Vector3(0.0, 0.080, -0.150), 0.044, 0.004)


func _add_horns(s: Sculpture) -> void:
	s.paint(Surface.BONE, horn)
	s.melt(0.008)
	for side in SIDES:
		s.path([Vector3(0.070 * side, 1.530, 0.170), Vector3(0.230 * side, 1.590, 0.130), Vector3(0.350 * side, 1.590, 0.260), Vector3(0.330 * side, 1.650, 0.450)], [0.066, 0.064, 0.046, 0.005])
	s.melt(0.004)
	s.paint(Surface.METAL, IRON)
	s.egg(Vector3(0.0, 1.500, 0.180), Vector3(0.122, 0.088, 0.138))
	s.block(Vector3(0.0, 1.350, 0.300), Vector3(0.150, 0.080, 0.060), Vector3(10.0, 0.0, 0.0), 1.0, 0.01)
	s.melt(0.0)


func get_look() -> Dictionary:
	return {"brightness": 1.7, "rim_strength": 0.9, "rim_color": Color(0.96, 0.70, 0.52), "eye_glow": 1.8}
