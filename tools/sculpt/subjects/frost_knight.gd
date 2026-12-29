extends "res://tools/sculpt/parts/armored_knight.gd"

const Mineral := preload("res://tools/sculpt/parts/mineral.gd")
const ICE := Color(0.11, 0.28, 0.38)
const PELT := Color(0.34, 0.25, 0.18)
const DARK_PELT := Color(0.20, 0.15, 0.12)
const DEAD_SKIN := Color(0.40, 0.45, 0.48)
const BEARD := Color(0.34, 0.33, 0.33)
const ANTLER := Color(0.48, 0.41, 0.31)
const WOOD := Color(0.31, 0.22, 0.15)
const TUFTS := 13
const PLANKS := 5


func _init() -> void:
	steel = Color(0.29, 0.31, 0.35)
	trim = Color(0.17, 0.17, 0.19)
	cloth = Color(0.12, 0.17, 0.24)
	glow = Color(0.55, 0.92, 1.0)
	size = 1.27
	triangles = 1900


func build(s: Sculpture) -> void:
	super(s)
	s.texture_size = 512


func add_head(s: Sculpture) -> void:
	_add_pelt(s)
	s.refine(1.4)
	s.paint(Surface.SKIN, DEAD_SKIN, 0.4)
	s.melt(0.015)
	s.egg(Vector3(0.0, 1.690, 0.040), Vector3(0.095, 0.120, 0.110))
	s.egg(Vector3(0.0, 1.600, 0.075), Vector3(0.062, 0.060, 0.062))
	s.melt(0.004)
	s.paint(Surface.VOID, HOLLOW)
	s.carve(func() -> void:
		for side in SIDES:
			s.egg(Vector3(0.040 * side, 1.690, 0.140), Vector3(0.028, 0.022, 0.034))
		s.egg(Vector3(0.0, 1.600, 0.135), Vector3(0.030, 0.014, 0.022))
	)
	s.melt(0.0)
	s.paint(Surface.GLOW, glow)
	for side in SIDES:
		s.egg(Vector3(0.040 * side, 1.689, 0.122), Vector3(0.013, 0.010, 0.010))
	s.paint(Surface.METAL, steel)
	s.egg(Vector3(0.0, 1.765, 0.025), Vector3(0.125, 0.115, 0.135))
	s.limb(Vector3(0.0, 1.780, 0.150), Vector3(0.0, 1.650, 0.172), 0.020, 0.014)
	for side in SIDES:
		s.block(Vector3(0.098 * side, 1.640, 0.055), Vector3(0.026, 0.150, 0.105), Vector3(0.0, 0.0, -5.0 * side), 1.1)
	s.paint(Surface.METAL, trim)
	s.hoop(Vector3(0.0, 1.735, 0.028), Vector2(0.128, 0.138), 0.018)
	for tuft in 5:
		var across := 0.030 * (tuft - 2)
		s.paint(Surface.FUR, BEARD.darkened(0.22 * (tuft % 2)), 1.5)
		s.path([Vector3(across, 1.585, 0.115), Vector3(across * 1.2, 1.470, 0.185), Vector3(across * 0.8, 1.330 + 0.03 * absf(tuft - 2), 0.200)], [0.028, 0.026, 0.004], 0.7)
	_add_antlers(s)
	s.refine(1.0)


func add_weapons(s: Sculpture) -> void:
	_add_round_shield(s)
	_add_spear(s)


func _add_antlers(s: Sculpture) -> void:
	s.paint(Surface.BONE, ANTLER)
	s.melt(0.006)
	for side in SIDES:
		var root := Vector3(0.105 * side, 1.810, 0.010)
		var fork := root + Vector3(0.150 * side, 0.090, -0.030)
		var top := root + Vector3(0.235 * side, 0.270, -0.010)
		s.path([root, fork, top, top + Vector3(0.015 * side, 0.150, 0.050)], [0.034, 0.030, 0.023, 0.004])
		s.limb(fork, fork + Vector3(0.030 * side, 0.140, 0.090), 0.023, 0.004)
		if side > 0.0:
			s.limb(top, top + Vector3(0.110 * side, 0.080, -0.030), 0.019, 0.004)
	s.melt(0.0)


func _add_pelt(s: Sculpture) -> void:
	s.paint(Surface.FUR, PELT, 1.5)
	s.melt(0.03)
	for side in SIDES:
		s.limb(Vector3(0.080 * side, 1.500, -0.080), Vector3(0.330 * side, 1.495, -0.020), 0.095, 0.110, 0.9)
	s.egg(Vector3(0.0, 1.450, -0.150), Vector3(0.230, 0.130, 0.080))
	s.melt(0.0)
	for tuft in TUFTS:
		var angle := PI * 1.30 * (tuft / float(TUFTS - 1)) + PI * 0.85
		var out := Vector3(cos(angle) * 0.360, 0.0, sin(angle) * 0.190 - 0.03)
		s.paint(Surface.FUR, PELT if tuft % 2 == 0 else DARK_PELT, 1.4)
		var root := Vector3(out.x, 1.490, out.z)
		s.path([root, root + Vector3(out.x * 0.16, -0.130, out.z * 0.2), root + Vector3(out.x * 0.14, -0.290 - 0.05 * (tuft % 3), out.z * 0.3)], [0.068, 0.055, 0.005], 0.5, out)


func _add_round_shield(s: Sculpture) -> void:
	s.swing_from(SHOULDER_HEIGHT, arm_swing * 0.35)
	var middle := Vector3(-0.430, 1.050, 0.320)
	var frame := Transform3D(Basis(Vector3.UP, deg_to_rad(-16.0)) * Basis(Vector3.RIGHT, deg_to_rad(-8.0)), middle)
	for plank in PLANKS:
		var across := 0.098 * (plank - 2)
		var tall := 2.0 * sqrt(maxf(0.0, 0.066 - across * across))
		s.paint(Surface.BARK, WOOD.darkened(0.12 * (plank % 2)), 0.8)
		_place_block(s, frame, Vector3(across, 0.012 * (plank % 2), 0.0), Vector3(0.094, tall, 0.040))
	s.paint(Surface.METAL, trim)
	s.hoop(middle, Vector2(0.255, 0.255), 0.021, Vector3(82.0, -16.0, 0.0))
	s.egg(frame * Vector3(0.0, 0.0, 0.028), Vector3(0.072, 0.072, 0.045))
	s.paint(Surface.METAL, steel)
	_place_block(s, frame, Vector3(0.0, 0.0, 0.026), Vector3(0.490, 0.030, 0.018))
	s.stop_moving()


func _place_block(s: Sculpture, frame: Transform3D, center: Vector3, size_of_block: Vector3) -> void:
	s.block(frame * center, size_of_block, frame.basis.get_euler() * 180.0 / PI)


func _add_spear(s: Sculpture) -> void:
	s.swing_from(SHOULDER_HEIGHT, -arm_swing * 0.6)
	var way := Vector3(0.030, 1.0, 0.150).normalized()
	s.paint(Surface.BARK, WOOD, 0.8)
	s.limb(HAND - way * 0.82, HAND + way * 0.86, 0.023, 0.021)
	s.paint(Surface.METAL, trim)
	s.limb(HAND + way * 0.74, HAND + way * 0.90, 0.032, 0.038)
	for shard: Array in [[0.86, Vector3(0.012, 0.460, 0.070), 0.125, false], [0.80, Vector3(0.130, 0.170, 0.010), 0.062, false], [0.80, Vector3(-0.120, 0.150, 0.030), 0.058, true]]:
		Mineral.add_shard(s, HAND + way * float(shard[0]), shard[1], shard[2], ICE, shard[3])
	s.stop_moving()


func get_look() -> Dictionary:
	return {"brightness": 1.7, "rim_strength": 1.0, "rim_color": Color(0.62, 0.74, 0.86), "eye_glow": 1.7}
