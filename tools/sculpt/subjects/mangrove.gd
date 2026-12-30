extends RefCounted

const Sculpture := preload("res://tools/sculpt/sculpture.gd")
const Surface := Sculpture.Surface
const SIDES := Sculpture.SIDES
const BARK := Color(0.23, 0.175, 0.125)
const DARK_BARK := Color(0.15, 0.115, 0.09)
const MOSS := Color(0.25, 0.26, 0.17)
const ROPE := Color(0.44, 0.36, 0.23)
const BONE := Color(0.70, 0.62, 0.46)
const HOLLOW := Color(0.02, 0.015, 0.01)
const STILTS := 8
const BOUGHS: Array[Array] = [
	[Vector3(0.62, 2.55, 0.20), Vector3(1.30, 2.86, 0.42), Vector3(1.72, 3.26, 0.40)],
	[Vector3(-0.54, 2.66, 0.26), Vector3(-1.12, 3.06, 0.62), Vector3(-1.66, 3.10, 0.90)],
	[Vector3(-0.30, 2.80, -0.40), Vector3(-0.62, 3.30, -0.92), Vector3(-0.60, 3.80, -1.24)],
	[Vector3(0.36, 2.86, -0.30), Vector3(0.80, 3.44, -0.66), Vector3(1.24, 3.74, -0.80)],
]
const STRANDS: Array[Array] = [
	[Vector3(0.90, 2.66, 0.28), 1.05], [Vector3(1.38, 2.90, 0.42), 1.20], [Vector3(-0.84, 2.84, 0.44), 1.15], [Vector3(-1.34, 3.06, 0.74), 1.25],
	[Vector3(-0.50, 3.08, -0.70), 1.15], [Vector3(0.72, 3.30, -0.58), 1.30], [Vector3(0.40, 2.64, 0.20), 0.80],
]


func build(s: Sculpture) -> void:
	s.cell = 0.030
	s.triangles = 1200
	s.texture_size = 512
	_add_trunk(s)
	_add_boughs(s)
	_add_moss(s)
	_add_hanged_skull(s)


func _add_trunk(s: Sculpture) -> void:
	s.paint(Surface.BARK, BARK, 1.7)
	s.melt(0.08)
	s.path([Vector3(0.0, 0.72, 0.0), Vector3(0.10, 1.30, 0.04), Vector3(-0.06, 1.90, -0.02), Vector3(0.02, 2.50, 0.0)], [0.330, 0.250, 0.235, 0.280])
	s.paint(Surface.BARK, DARK_BARK, 1.5)
	s.melt(0.04)
	s.path([Vector3(0.26, 0.80, 0.14), Vector3(0.08, 1.35, 0.27), Vector3(-0.22, 1.85, 0.16), Vector3(-0.10, 2.45, 0.24)], [0.090, 0.085, 0.080, 0.070])
	for stilt in STILTS:
		var angle := TAU * stilt / STILTS + 0.22 * sin(stilt * 2.7)
		var way := Vector3(cos(angle), 0.0, sin(angle))
		var bend := way.rotated(Vector3.UP, 0.30 * sin(stilt * 1.9))
		s.paint(Surface.BARK, DARK_BARK if stilt % 2 == 0 else BARK, 1.4)
		s.path([way * 0.12 + Vector3.UP * (0.86 + 0.20 * (stilt % 3)), way * 0.46 + Vector3.UP * (0.62 + 0.08 * (stilt % 2)), bend * 0.70 + Vector3.UP * 0.20, bend * (0.86 + 0.12 * (stilt % 3)) - Vector3.UP * 0.04], [0.110, 0.088, 0.066, 0.044])
	s.melt(0.03)
	s.paint(Surface.VOID, HOLLOW)
	s.carve(func() -> void:
		s.egg(Vector3(0.02, 1.56, 0.30), Vector3(0.090, 0.210, 0.150))
	)
	s.melt(0.0)


func _add_boughs(s: Sculpture) -> void:
	s.paint(Surface.BARK, BARK, 1.5)
	s.melt(0.04)
	for bough in BOUGHS:
		var bend: Vector3 = bough[0]
		var arm: Vector3 = bough[1]
		var tip: Vector3 = bough[2]
		s.path([Vector3(0.02, 2.34, 0.0), bend, arm, tip], [0.170, 0.110, 0.072, 0.014])
		var fork := bend.lerp(arm, 0.6)
		var out := Vector3(-arm.z, 0.9, arm.x).normalized()
		s.path([fork, fork + out * 0.34, fork + out * 0.62 + Vector3.UP * 0.16], [0.060, 0.042, 0.010])
	s.melt(0.0)


func _add_moss(s: Sculpture) -> void:
	s.paint(Surface.MOSS, MOSS, 1.9)
	s.melt(0.015)
	for strand in STRANDS:
		var root: Vector3 = strand[0]
		var length: float = strand[1]
		var across := Vector3(root.z, 0.0, -root.x).normalized() * 0.10
		s.path([root + Vector3.UP * 0.06, root - Vector3.UP * length * 0.45 + across * 0.3, root - Vector3.UP * length], [0.105, 0.085, 0.008], 0.36, Vector3(root.x, 0.0, root.z))
		s.path([root + across, root + across * 1.7 - Vector3.UP * length * 0.62], [0.080, 0.010], 0.4, Vector3(root.x, 0.0, root.z))
	s.melt(0.0)


func _add_hanged_skull(s: Sculpture) -> void:
	var place := Vector3(1.06, 1.42, 0.58)
	s.paint(Surface.LEATHER, ROPE)
	s.limb(place + Vector3.UP * 0.12, Vector3(1.10, 2.78, 0.38), 0.022, 0.022)
	s.paint(Surface.BONE, BONE)
	s.melt(0.012)
	s.egg(place, Vector3(0.115, 0.120, 0.130))
	s.egg(place + Vector3(0.0, -0.115, 0.040), Vector3(0.074, 0.070, 0.078))
	s.melt(0.004)
	s.paint(Surface.VOID, HOLLOW)
	s.carve(func() -> void:
		for side in SIDES:
			s.egg(place + Vector3(0.048 * side, -0.005, 0.118), Vector3(0.036, 0.036, 0.046))
	)


func get_shader() -> String:
	return "scenery_sculpted"


func get_look() -> Dictionary:
	return {"brightness": 1.5, "rim_strength": 0.7, "rim_color": Color(0.72, 0.76, 0.52)}
