extends RefCounted

const Sculpture := preload("res://tools/sculpt/sculpture.gd")
const Surface := Sculpture.Surface
const SIDES := Sculpture.SIDES
const ICE := Color(0.22, 0.39, 0.48)
const DEEP_ICE := Color(0.15, 0.28, 0.36)
const ROCK := Color(0.23, 0.24, 0.27)
const SNOW := Color(0.62, 0.65, 0.69)
const STEEL := Color(0.40, 0.41, 0.44)
const CLOTH := Color(0.30, 0.07, 0.06)
const BONE := Color(0.60, 0.55, 0.44)
const HOLLOW := Color(0.02, 0.02, 0.025)
const WOOD := Color(0.32, 0.23, 0.15)
const AMBER := Color(1.0, 0.62, 0.20)
const STONES := 9
const SLABS: Array[Array] = [
	[Vector3(-0.26, 0.0, -0.18), Vector3(-0.10, 2.52, -0.10), 0.86, false],
	[Vector3(0.30, 0.0, -0.16), Vector3(0.12, 1.96, -0.06), 0.78, true],
	[Vector3(-0.30, 0.0, 0.26), Vector3(-0.10, 1.72, -0.06), 0.66, true],
	[Vector3(0.24, 0.0, 0.28), Vector3(0.06, 1.24, -0.04), 0.62, false],
	[Vector3(0.62, 0.0, 0.02), Vector3(0.20, 0.92, 0.04), 0.36, false],
	[Vector3(-0.66, 0.0, -0.04), Vector3(-0.22, 0.78, 0.10), 0.38, true],
	[Vector3(0.02, 0.0, -0.62), Vector3(0.02, 1.06, -0.24), 0.40, false],
]


func build(s: Sculpture) -> void:
	s.cell = 0.022
	s.triangles = 1500
	for index in SLABS.size():
		var slab := SLABS[index]
		s.paint(Surface.MINERAL, ICE if index % 2 == 0 else DEEP_ICE)
		s.spar(slab[0], slab[0] + slab[1], slab[2], float(slab[2]) * 0.86, 0.24, slab[3])
	for stone in STONES:
		var angle := TAU * stone / STONES
		var out := Vector3(cos(angle), 0.0, sin(angle)) * (0.70 + 0.10 * (stone % 2))
		s.paint(Surface.FROSTED if stone % 3 == 0 else Surface.CRAG, ROCK)
		var wide := 0.34 + 0.18 * absf(sin(stone * 1.9))
		s.boulder(out + Vector3.UP * wide * 0.12, Vector3(wide * 1.25, wide * 0.62, wide * 0.80), Vector3(24.0 * sin(stone * 2.0), stone * 71.0, 20.0 * cos(stone * 2.7)), 0.66)
	_add_dead_knight(s)
	_add_lantern(s, Vector3(0.52, 0.98, 0.50))


func get_shader() -> String:
	return "scenery_sculpted"


func get_look() -> Dictionary:
	return {"brightness": 1.75, "rim_strength": 0.8, "rim_color": Color(0.60, 0.70, 0.78), "eye_glow": 1.7}


func _add_dead_knight(s: Sculpture) -> void:
	s.paint(Surface.CLOTH, CLOTH, 1.9)
	s.path([Vector3(0.02, 1.30, 0.44), Vector3(0.0, 0.92, 0.66), Vector3(0.03, 0.44, 0.78)], [0.20, 0.23, 0.10], 0.4)
	s.paint(Surface.METAL, STEEL)
	s.egg(Vector3(0.0, 1.40, 0.44), Vector3(0.27, 0.22, 0.20))
	for side in SIDES:
		s.egg(Vector3(0.27 * side, 1.48, 0.42), Vector3(0.14, 0.11, 0.14))
	s.path([Vector3(0.29, 1.46, 0.44), Vector3(0.46, 1.32, 0.60), Vector3(0.52, 1.30, 0.62)], [0.075, 0.065, 0.055])
	s.path([Vector3(-0.29, 1.46, 0.44), Vector3(-0.44, 1.66, 0.62), Vector3(-0.38, 1.94, 0.72)], [0.075, 0.062, 0.050])
	s.paint(Surface.BONE, BONE)
	for finger in 4:
		var root := Vector3(-0.41 + 0.028 * finger, 1.96, 0.73)
		s.path([root, root + Vector3(-0.02 + 0.014 * finger, 0.09, 0.02), root + Vector3(-0.02 + 0.016 * finger, 0.13, 0.08)], [0.020, 0.016, 0.008])
	s.melt(0.012)
	s.egg(Vector3(0.02, 1.71, 0.56), Vector3(0.108, 0.118, 0.120))
	s.egg(Vector3(0.03, 1.61, 0.62), Vector3(0.066, 0.062, 0.066))
	s.melt(0.003)
	s.paint(Surface.VOID, HOLLOW)
	s.carve(func() -> void:
		for side in SIDES:
			s.egg(Vector3(0.025 + 0.045 * side, 1.705, 0.675), Vector3(0.032, 0.032, 0.040))
		s.egg(Vector3(0.03, 1.600, 0.685), Vector3(0.036, 0.022, 0.026))
	)
	s.melt(0.0)
	s.paint(Surface.METAL, STEEL.darkened(0.2))
	s.egg(Vector3(0.02, 1.785, 0.535), Vector3(0.135, 0.100, 0.145))
	s.hoop(Vector3(0.02, 1.755, 0.540), Vector2(0.150, 0.160), 0.024)
	s.blade(Vector3(-0.62, 0.30, 0.52), Vector3(-0.36, 1.32, 0.66), 0.090, 0.032, Vector3(0.3, 0.0, 1.0), 0.0)
	s.paint(Surface.SNOW, SNOW)
	s.melt(0.02)
	s.egg(Vector3(-0.27, 1.585, 0.41), Vector3(0.13, 0.035, 0.12))
	s.egg(Vector3(0.0, 1.885, 0.50), Vector3(0.10, 0.030, 0.11))
	s.melt(0.0)


func _add_lantern(s: Sculpture, place: Vector3) -> void:
	s.paint(Surface.METAL, WOOD.darkened(0.3))
	s.limb(place + Vector3.UP * 0.30, place + Vector3.UP * 0.16, 0.022, 0.022)
	s.limb(place + Vector3.UP * 0.11, place + Vector3.UP * 0.19, 0.105, 0.035)
	s.limb(place - Vector3.UP * 0.15, place - Vector3.UP * 0.11, 0.090, 0.095)
	for bar in 4:
		var angle := TAU * bar / 4.0 + 0.4
		var out := Vector3(cos(angle), 0.0, sin(angle)) * 0.085
		s.limb(place + out - Vector3.UP * 0.12, place + out + Vector3.UP * 0.12, 0.022, 0.022)
	s.paint(Surface.GLOW, AMBER)
	s.egg(place, Vector3(0.055, 0.090, 0.055))
