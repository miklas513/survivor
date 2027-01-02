extends RefCounted

const Sculpture := preload("res://tools/sculpt/sculpture.gd")
const CleanMage := preload("res://tools/sculpt/parts/clean_mage.gd")
const Surface := Sculpture.Surface
const SIDES := Sculpture.SIDES
const ROBE := Color("6a2fc0")
const LINING := Color("b3243a")
const GOLD := Color("f0b23c")
const SKIN := Color("cf9468")
const BEARD := Color("ece6dc")
const MOUSTACHE := Color("fffdf8")
const LEATHER := Color("5a3626")
const WOOD := Color("8a5632")
const ARCANE := Color("3fe4ff")
const DARK := Color("1c1430")
const CHEEK := Color("e08468")
const MOUTH := Color("8c2436")


func build(s: Sculpture) -> void:
	s.cell = 0.0125
	s.triangles = 5600
	s.texture_size = 512
	s.scale_everything(CleanMage.SIZE)
	for side in SIDES:
		_add_boot(s, side)
	s.bob_with_steps()
	_add_robe(s)
	_add_belt(s)
	_add_head(s)
	_add_beard(s)
	_add_hat(s)
	for side in SIDES:
		_add_arm(s, side)
	_add_staff(s)


func get_shader() -> String:
	return CleanMage.SHADER


func get_outline() -> String:
	return CleanMage.OUTLINE


func get_bake_look() -> Dictionary:
	return CleanMage.BAKE_LOOK


func _add_boot(s: Sculpture, side: float) -> void:
	s.swing_from(CleanMage.HIP_HEIGHT, CleanMage.LEG_SWING * side)
	s.paint(Surface.VOID, LEATHER)
	s.limb(Vector3(0.16 * side, 0.095, 0.08), Vector3(0.18 * side, 0.09, 0.34), 0.085, 0.10)
	s.stop_moving()


func _add_robe(s: Sculpture) -> void:
	s.drape_from(CleanMage.HIP_HEIGHT, CleanMage.LEG_SWING * 0.6)
	s.paint(Surface.VOID, ROBE)
	s.skirt(Vector3(0.0, 0.12, 0.0), Vector3(0.0, 0.76, 0.0), 0.43, 0.24, 1.0, Vector2.ZERO)
	s.paint(Surface.VOID, GOLD)
	s.hoop(Vector3(0.0, 0.135, 0.0), Vector2(0.428, 0.428), 0.046)
	s.paint(Surface.VOID, LINING)
	s.block(Vector3(0.0, 0.270, 0.432), Vector3(0.24, 0.37, 0.05), Vector3(-17.0, 0.0, 0.0), 0.2)
	s.paint(Surface.VOID, GOLD)
	for side in SIDES:
		s.limb(Vector3(0.125 * side, 0.125, 0.490), Vector3(0.025 * side, 0.45, 0.375), 0.030, 0.024)
	s.stop_moving()
	s.paint(Surface.VOID, ROBE)
	s.egg(Vector3(0.0, 0.70, 0.0), Vector3(0.262, 0.20, 0.235))


func _add_belt(s: Sculpture) -> void:
	s.paint(Surface.VOID, LEATHER)
	s.hoop(Vector3(0.0, 0.49, 0.0), Vector2(0.322, 0.322), 0.045)
	s.paint(Surface.VOID, GOLD)
	s.block(Vector3(0.0, 0.49, 0.375), Vector3(0.15, 0.125, 0.06))
	s.paint(Surface.VOID, DARK)
	s.block(Vector3(0.0, 0.49, 0.398), Vector3(0.075, 0.055, 0.03))


func _add_head(s: Sculpture) -> void:
	s.refine(1.5)
	s.paint(Surface.VOID, SKIN)
	s.egg(Vector3(0.0, 1.06, 0.05), Vector3(0.285, 0.25, 0.265))
	s.egg(Vector3(0.0, 1.025, 0.335), Vector3(0.052, 0.050, 0.058))
	for side in SIDES:
		s.paint(Surface.VOID, SKIN)
		s.egg(Vector3(0.285 * side, 1.05, 0.04), Vector3(0.052, 0.08, 0.05))
		s.paint(Surface.VOID, CHEEK)
		s.egg(Vector3(0.190 * side, 0.995, 0.248), Vector3(0.052, 0.036, 0.032))
		s.paint(Surface.VOID, DARK)
		s.egg(Vector3(0.105 * side, 1.075, 0.288), Vector3(0.047, 0.066, 0.034))
		s.paint(Surface.VOID, MOUSTACHE)
		s.egg(Vector3(0.105 * side + 0.014, 1.100, 0.316), Vector3(0.019, 0.022, 0.012))
		s.path(
			[Vector3(0.045 * side, 1.168, 0.312), Vector3(0.120 * side, 1.200, 0.290), Vector3(0.212 * side, 1.160, 0.240)],
			[0.020, 0.030, 0.014]
		)
	s.refine(1.0)


func _add_beard(s: Sculpture) -> void:
	s.paint(Surface.VOID, BEARD)
	s.melt(0.05)
	s.path(
		[Vector3(0.0, 0.955, 0.17), Vector3(0.0, 0.83, 0.26), Vector3(0.0, 0.69, 0.345), Vector3(0.01, 0.52, 0.415)],
		[0.215, 0.185, 0.115, 0.014], 0.55
	)
	s.melt(0.0)
	s.paint(Surface.VOID, MOUTH)
	s.egg(Vector3(0.0, 0.905, 0.345), Vector3(0.078, 0.048, 0.040))
	s.paint(Surface.VOID, MOUSTACHE)
	for side in SIDES:
		s.path(
			[Vector3(0.012 * side, 0.975, 0.360), Vector3(0.11 * side, 0.945, 0.350), Vector3(0.205 * side, 0.965, 0.305), Vector3(0.262 * side, 1.030, 0.255)],
			[0.038, 0.044, 0.030, 0.012]
		)


func _add_hat(s: Sculpture) -> void:
	var up := CleanMage.get_hat_up()
	var base := CleanMage.HAT
	s.paint(Surface.VOID, ROBE)
	s.melt(0.025)
	s.skirt(base - up * 0.012, base + up * 0.050, 0.455, 0.28, 1.0, Vector2.ZERO)
	s.hoop(base + up * 0.002, Vector2(0.455, 0.455), 0.021, CleanMage.HAT_TILT)
	s.melt(0.03)
	var tip := Curve3D.new()
	tip.add_point(base + Vector3(0.0, 0.05, -0.02), Vector3.ZERO, Vector3(-0.01, 0.20, -0.05))
	tip.add_point(base + Vector3(-0.15, 0.50, -0.13), Vector3(0.05, -0.12, 0.02), Vector3(-0.06, 0.12, -0.02))
	tip.add_point(base + Vector3(-0.44, 0.56, -0.14), Vector3(0.10, 0.07, 0.0))
	_add_curve(s, tip, 12, 0.268, 0.020)
	s.melt(0.0)
	s.paint(Surface.VOID, GOLD)
	s.hoop(base + up * 0.085, Vector2(0.266, 0.266), 0.040, CleanMage.HAT_TILT)
	s.paint(Surface.GLOW, ARCANE)
	s.egg(base + Vector3(0.0, 0.185, 0.262), Vector3(0.055, 0.075, 0.040))


func _add_arm(s: Sculpture, side: float) -> void:
	var share := CleanMage.STAFF_ARM_SHARE if side > 0.0 else 1.0
	var elbow := CleanMage.get_elbow(side)
	var wrist := CleanMage.get_wrist(side)
	var along := (CleanMage.get_hand(side) - wrist).normalized()
	s.swing_from(CleanMage.SHOULDER_HEIGHT, -CleanMage.ARM_SWING * side * share)
	s.paint(Surface.VOID, ROBE)
	s.limb(CleanMage.get_shoulder(side), elbow, 0.10, 0.105)
	s.limb(elbow, wrist, 0.105, 0.118)
	s.paint(Surface.VOID, GOLD)
	s.hoop(wrist + along * 0.03, Vector2.ONE * 0.112, 0.036, CleanMage.get_cuff_turn(side))
	s.paint(Surface.VOID, SKIN)
	s.egg(CleanMage.get_hand(side), Vector3.ONE * 0.092)
	s.stop_moving()


func _add_staff(s: Sculpture) -> void:
	var top := CleanMage.STAFF_TOP
	s.swing_from(CleanMage.SHOULDER_HEIGHT, -CleanMage.ARM_SWING * CleanMage.STAFF_ARM_SHARE)
	s.paint(Surface.VOID, WOOD)
	s.limb(CleanMage.STAFF_BOTTOM, top, 0.040, 0.050)
	s.refine(1.7)
	var crook := Curve3D.new()
	crook.add_point(top, Vector3.ZERO, Vector3(0.02, 0.15, 0.0))
	crook.add_point(top + Vector3(0.145, 0.25, -0.02), Vector3(-0.08, 0.0, 0.0), Vector3(0.08, 0.0, 0.0))
	crook.add_point(top + Vector3(0.265, 0.12, -0.02), Vector3(0.01, 0.07, 0.0))
	_add_curve(s, crook, 10, 0.050, 0.026)
	s.paint(Surface.GLOW, ARCANE)
	s.egg(top + Vector3(0.145, 0.095, 0.0), Vector3.ONE * 0.088)
	s.refine(1.0)
	s.stop_moving()


func _add_curve(s: Sculpture, curve: Curve3D, steps: int, width: float, tip_width: float) -> void:
	var points: Array[Vector3] = []
	var radii: Array[float] = []
	for step in steps + 1:
		var share := step / float(steps)
		points.append(curve.sample_baked(curve.get_baked_length() * share))
		radii.append(lerpf(width, tip_width, share))
	s.path(points, radii)
