extends RefCounted

const Sculpture := preload("res://tools/sculpt/sculpture.gd")
const Surface := Sculpture.Surface
const SIDES := Sculpture.SIDES
const SAC := Color(0.29, 0.115, 0.19)
const DARK_SAC := Color(0.14, 0.055, 0.10)
const ROOT := Color(0.24, 0.18, 0.13)
const BONE := Color(0.74, 0.66, 0.48)
const HOLLOW := Color(0.04, 0.03, 0.02)
const VENOM := Color(0.66, 1.0, 0.16)
const SACS: Array[Array] = [
	[Vector3(0.0, 0.66, -0.02), Vector3(0.500, 0.560, 0.480), 1.0],
	[Vector3(0.46, 0.38, 0.22), Vector3(0.270, 0.310, 0.260), 0.55],
	[Vector3(-0.44, 0.34, 0.26), Vector3(0.240, 0.270, 0.230), 0.50],
	[Vector3(-0.32, 0.42, -0.40), Vector3(0.260, 0.310, 0.250), 0.55],
]
const CRACKS := 6
const ROOTS := 8


func build(s: Sculpture) -> void:
	s.cell = 0.020
	s.triangles = 1400
	s.texture_size = 512
	for index in SACS.size():
		_add_sac(s, SACS[index], index)
	_add_roots(s)
	_add_skull(s, Vector3(0.10, 0.16, 0.66), 0.130)


func _add_sac(s: Sculpture, sac: Array, number: int) -> void:
	var middle: Vector3 = sac[0]
	var wide: Vector3 = sac[1]
	var share: float = sac[2]
	var mouth := middle + Vector3.UP * wide.y * 0.96
	s.paint(Surface.SKIN, SAC if number % 2 == 0 else SAC.lerp(DARK_SAC, 0.35), 0.5)
	s.melt(0.05)
	s.egg(middle, wide)
	s.melt(0.02)
	s.paint(Surface.SKIN, DARK_SAC, 0.4)
	s.hoop(mouth - Vector3.UP * 0.02, Vector2(0.200, 0.190) * share, 0.055 * share)
	s.melt(0.010)
	s.paint(Surface.VOID, HOLLOW)
	s.carve(func() -> void:
		s.egg(mouth, Vector3(0.165, 0.130, 0.155) * share)
	)
	s.melt(0.0)
	s.paint(Surface.GLOW, VENOM)
	s.egg(mouth - Vector3.UP * 0.115 * share, Vector3(0.135, 0.050, 0.130) * share)
	var cracks := CRACKS if number == 0 else 4
	for crack in cracks:
		var angle := TAU * crack / cracks + number + 0.3 * sin(crack * 2.3)
		var points: Array[Vector3] = []
		for step in 4:
			var tilt := lerpf(0.42, 1.42 + 0.2 * (crack % 2), step / 3.0)
			var bent := angle + 0.16 * sin(step * 2.6 + crack)
			points.append(middle + Vector3(cos(bent) * sin(tilt), cos(tilt), sin(bent) * sin(tilt)) * wide * 0.985)
		s.paint(Surface.GLOW, VENOM.darkened(0.30))
		s.path(points, [0.006, 0.019 * share, 0.015 * share, 0.004])
		if number == 0:
			s.paint(Surface.BONE, BONE.darkened(0.15))
			var side := angle + PI / cracks
			var root := middle + Vector3(cos(side) * 0.80, 0.55, sin(side) * 0.80) * wide
			s.limb(root, root + Vector3(cos(side) * 0.150, 0.150, sin(side) * 0.150), 0.034, 0.004)


func _add_roots(s: Sculpture) -> void:
	s.paint(Surface.BARK, ROOT, 1.3)
	s.melt(0.03)
	for root in ROOTS:
		var angle := TAU * root / ROOTS + 0.2 * sin(root * 3.0)
		var way := Vector3(cos(angle), 0.0, sin(angle))
		var bend := way.rotated(Vector3.UP, 0.35 * sin(root * 1.7))
		s.path([way * 0.36 + Vector3.UP * 0.20, way * 0.66 + Vector3.UP * 0.07, bend * (0.90 + 0.12 * (root % 3)) - Vector3.UP * 0.02], [0.085, 0.058, 0.014])
	s.melt(0.0)


func _add_skull(s: Sculpture, place: Vector3, wide: float) -> void:
	s.paint(Surface.BONE, BONE)
	s.melt(0.012)
	s.egg(place, Vector3(wide, wide, wide * 1.1))
	s.egg(place + Vector3(0.0, -wide * 0.65, wide * 0.50), Vector3.ONE * wide * 0.60)
	s.melt(0.0)
	s.paint(Surface.VOID, HOLLOW)
	s.carve(func() -> void:
		for side in SIDES:
			s.egg(place + Vector3(wide * 0.42 * side, wide * 0.05, wide * 0.95), Vector3.ONE * wide * 0.30)
	)


func get_shader() -> String:
	return "scenery_sculpted"


func get_look() -> Dictionary:
	return {"brightness": 1.5, "rim_strength": 0.9, "rim_color": Color(0.72, 0.90, 0.40), "eye_glow": 2.2}
