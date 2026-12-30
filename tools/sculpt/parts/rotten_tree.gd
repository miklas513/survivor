extends RefCounted

const Sculpture := preload("res://tools/sculpt/sculpture.gd")
const Surface := Sculpture.Surface
const SIDES := Sculpture.SIDES
const HOLLOW := Color(0.03, 0.018, 0.010)
const HIP_HEIGHT := 0.82
const KNEE_HEIGHT := 0.42
const SHOULDER_HEIGHT := 1.60
const LEG_SWING := 0.38
const KNEE_BEND := 0.4
const ARM_SWING := 0.30
const BRANCHES: Array[Array] = [
	[Vector3(0.20, 1.86, -0.02), Vector3(0.42, 2.10, -0.06), Vector3(0.52, 2.42, 0.06), 0.085],
	[Vector3(-0.18, 1.88, 0.0), Vector3(-0.30, 2.14, -0.10), Vector3(-0.60, 2.34, -0.06), 0.080],
	[Vector3(0.02, 1.92, -0.12), Vector3(0.06, 2.20, -0.22), Vector3(-0.10, 2.50, -0.28), 0.078],
	[Vector3(-0.05, 1.92, 0.06), Vector3(-0.12, 2.12, 0.14), Vector3(-0.02, 2.30, 0.22), 0.055],
]

var bark := Color(0.50, 0.46, 0.40)
var dark_bark := Color(0.27, 0.23, 0.20)
var moss := Color(0.16, 0.19, 0.07)
var glow := Color(1.0, 0.52, 0.10)
var size := 1.0
var triangles := 1500


func build(s: Sculpture) -> void:
	s.cell = 0.0155 * size
	s.triangles = triangles
	s.scale_everything(size)
	for side in SIDES:
		_add_leg(s, side)
	s.bob_with_steps()
	_add_trunk(s)
	_add_face(s)
	_add_branches(s)
	_add_moss(s)
	add_extras(s)
	for side in SIDES:
		_add_arm(s, side)


func add_extras(_s: Sculpture) -> void:
	pass


func add_hand_extras(_s: Sculpture, _side: float) -> void:
	pass


func _add_leg(s: Sculpture, side: float) -> void:
	s.swing_from(HIP_HEIGHT, LEG_SWING * side)
	s.paint(Surface.BARK, dark_bark, 1.5)
	s.melt(0.05)
	s.limb(Vector3(0.150 * side, 0.86, 0.0), Vector3(0.265 * side, 0.45, 0.07), 0.165, 0.110)
	s.bend_from(KNEE_HEIGHT, KNEE_BEND * side)
	s.egg(Vector3(0.265 * side, 0.44, 0.075), Vector3(0.120, 0.110, 0.115))
	s.limb(Vector3(0.265 * side, 0.42, 0.05), Vector3(0.275 * side, 0.14, -0.01), 0.100, 0.115)
	s.melt(0.025)
	for toe in 4:
		var angle := (-0.95 + 0.62 * toe) + 0.30 * side
		var way := Vector3(sin(angle), 0.0, cos(angle))
		var root := Vector3(0.275 * side, 0.12, 0.0)
		s.path([root, root + way * 0.19 + Vector3.DOWN * 0.030, root + way * 0.36 + Vector3.DOWN * 0.095], [0.072, 0.048, 0.016])
	s.path([Vector3(0.28 * side, 0.11, -0.04), Vector3(0.31 * side, 0.05, -0.20), Vector3(0.29 * side, 0.02, -0.34)], [0.070, 0.046, 0.014])
	s.melt(0.0)
	s.stop_moving()


func _add_trunk(s: Sculpture) -> void:
	s.paint(Surface.BARK, bark, 1.7)
	s.melt(0.07)
	s.path([Vector3(0.0, 0.84, 0.0), Vector3(0.0, 1.22, -0.02), Vector3(0.02, 1.58, 0.0), Vector3(-0.02, 1.90, -0.03)], [0.250, 0.235, 0.325, 0.215])
	s.paint(Surface.BARK, dark_bark, 1.5)
	s.melt(0.035)
	for side in SIDES:
		s.path([Vector3(0.10 * side, 0.78, 0.18), Vector3(0.22 * side, 1.12, 0.15), Vector3(0.24 * side, 1.52, 0.21), Vector3(0.14 * side, 1.86, 0.18)], [0.050, 0.055, 0.060, 0.034])
		s.path([Vector3(0.20 * side, 0.80, -0.12), Vector3(0.08 * side, 1.16, -0.24), Vector3(0.24 * side, 1.62, -0.26)], [0.055, 0.060, 0.045])
	s.melt(0.0)


func _add_face(s: Sculpture) -> void:
	s.refine(1.35)
	s.paint(Surface.BARK, bark.lightened(0.05), 1.2)
	s.melt(0.030)
	for side in SIDES:
		s.limb(Vector3(0.020 * side, 1.640, 0.360), Vector3(0.215 * side, 1.730, 0.260), 0.045, 0.036)
	s.path([Vector3(0.0, 1.660, 0.320), Vector3(0.02, 1.560, 0.415), Vector3(0.01, 1.500, 0.350)], [0.045, 0.048, 0.030])
	s.melt(0.010)
	s.paint(Surface.VOID, HOLLOW)
	s.carve(func() -> void:
		for side in SIDES:
			s.egg(Vector3(0.118 * side, 1.615, 0.330), Vector3(0.068, 0.044, 0.100), Vector3(0.0, 0.0, 24.0 * side))
		s.egg(Vector3(0.0, 1.345, 0.280), Vector3(0.150, 0.082, 0.160))
	)
	s.melt(0.0)
	s.paint(Surface.GLOW, glow)
	for side in SIDES:
		s.egg(Vector3(0.112 * side, 1.618, 0.292), Vector3(0.036, 0.024, 0.030))
	s.paint(Surface.BARK, bark.lightened(0.18), 0.7)
	for tooth in 5:
		var across := 0.056 * (tooth - 2)
		s.limb(Vector3(across, 1.430, 0.290), Vector3(across * 0.9, 1.345 - 0.022 * (tooth % 2), 0.300), 0.026, 0.004)
	for tooth in 4:
		var across := 0.062 * (tooth - 1.5)
		s.limb(Vector3(across, 1.260, 0.265), Vector3(across * 0.9, 1.340, 0.290), 0.026, 0.004)
	s.refine(1.0)


func _add_branches(s: Sculpture) -> void:
	s.paint(Surface.BARK, bark.darkened(0.12), 1.3)
	s.melt(0.022)
	for index in BRANCHES.size():
		var branch := BRANCHES[index]
		var root: Vector3 = branch[0]
		var bend: Vector3 = branch[1]
		var tip: Vector3 = branch[2]
		var wide: float = branch[3]
		s.path([root, bend, tip], [wide, wide * 0.62, 0.010])
		var fork := bend.lerp(tip, 0.25)
		var out := Vector3(bend.x, 0.0, bend.z).normalized()
		s.path([fork, fork + out * 0.17 + Vector3.UP * 0.07, fork + out * 0.24 + Vector3.UP * 0.25], [wide * 0.50, wide * 0.36, 0.007])
	s.melt(0.0)


func _add_moss(s: Sculpture) -> void:
	s.paint(Surface.MOSS, moss, 2.0)
	s.melt(0.04)
	for side in SIDES:
		s.egg(Vector3(0.300 * side, 1.760, -0.02), Vector3(0.175, 0.085, 0.185), Vector3(0.0, 0.0, -24.0 * side))
	s.egg(Vector3(0.0, 1.840, -0.14), Vector3(0.220, 0.085, 0.150))
	s.melt(0.012)
	for strand: Array in [
		[Vector3(0.40, 1.72, 0.10), 0.44, 0.070], [Vector3(-0.41, 1.70, 0.07), 0.60, 0.075], [Vector3(0.36, 1.72, -0.16), 0.70, 0.085],
		[Vector3(-0.30, 1.74, -0.20), 0.78, 0.090], [Vector3(0.02, 1.80, -0.27), 0.95, 0.105], [Vector3(-0.44, 2.26, -0.08), 0.46, 0.045],
		[Vector3(0.45, 2.18, -0.02), 0.40, 0.045],
	]:
		var root: Vector3 = strand[0]
		var length: float = strand[1]
		s.path([root, root + Vector3(root.x * 0.10, -length * 0.5, root.z * 0.12), root + Vector3(root.x * 0.05, -length, root.z * 0.20)], [strand[2], float(strand[2]) * 0.74, 0.008], 0.42, Vector3(root.x, 0.0, root.z))
	s.melt(0.0)


func _add_arm(s: Sculpture, side: float) -> void:
	s.swing_from(SHOULDER_HEIGHT, -ARM_SWING * side)
	var elbow := Vector3(0.600 * side, 1.19, -0.05)
	var wrist := Vector3(0.610 * side, 0.72, 0.17)
	s.paint(Surface.BARK, bark, 1.6)
	s.melt(0.045)
	s.limb(Vector3(0.300 * side, 1.62, 0.0), elbow, 0.125, 0.082)
	s.egg(elbow, Vector3(0.100, 0.100, 0.100))
	s.limb(elbow, wrist, 0.082, 0.105)
	s.paint(Surface.BARK, dark_bark, 1.4)
	s.melt(0.020)
	s.limb(Vector3(0.42 * side, 1.52, 0.08), wrist + Vector3(-0.03 * side, 0.06, 0.07), 0.036, 0.032)
	s.limb(elbow, elbow + Vector3(0.11 * side, 0.17, -0.13), 0.050, 0.008)
	for claw in 4:
		var spread := (claw - 1.5) * 0.064
		var knuckle := wrist + Vector3(spread, -0.07, 0.03 + 0.02 * (claw % 2))
		var bend := knuckle + Vector3(spread * 0.5, -0.135, 0.075)
		s.path([knuckle, bend, bend + Vector3(-spread * 0.3, -0.150, -0.01)], [0.046, 0.034, 0.007])
	s.melt(0.0)
	add_hand_extras(s, side)
	s.stop_moving()
