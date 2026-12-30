extends RefCounted

const Sculpture := preload("res://tools/sculpt/sculpture.gd")
const Surface := Sculpture.Surface
const SIDES := Sculpture.SIDES
const PLANK := Color(0.40, 0.33, 0.24)
const DARK_PLANK := Color(0.19, 0.155, 0.12)
const RIB := Color(0.38, 0.31, 0.23)
const MOSS := Color(0.20, 0.23, 0.08)
const BONE := Color(0.66, 0.59, 0.44)
const IRON := Color(0.30, 0.21, 0.16)
const HOLLOW := Color(0.02, 0.018, 0.012)
const LEAN := Vector3(5.0, 0.0, 13.0)
const STATIONS: Array[Vector2] = [Vector2(-1.35, 0.30), Vector2(-0.70, 0.50), Vector2(0.10, 0.54), Vector2(0.80, 0.40), Vector2(1.42, 0.05)]
const STRAKES := 4
const RIBS := 4


func build(s: Sculpture) -> void:
	s.cell = 0.021
	s.triangles = 1100
	s.texture_size = 512
	s.place(Transform3D(Basis.from_euler(LEAN * PI / 180.0), Vector3(0.0, -0.02, 0.0)).scaled(Vector3.ONE * 1.15))
	for side in SIDES:
		_add_hull(s, side)
	_add_inside(s)
	s.reset_place()
	_add_oar(s)


func _add_hull(s: Sculpture, side: float) -> void:
	for strake in STRAKES:
		s.paint(Surface.BARK, PLANK if strake % 2 == 0 else DARK_PLANK, 0.8)
		var share := 0.58 + 0.14 * strake
		var height := 0.03 + 0.125 * strake
		for index in STATIONS.size() - 1:
			if strake == 3 and side > 0.0 and index == 1:
				continue
			var from := STATIONS[index]
			var to := STATIONS[index + 1]
			s.limb(Vector3(from.y * share * side, height, from.x), Vector3(to.y * share * side, height + 0.02 * index, to.x), 0.092, 0.092, 0.48, Vector3(side, -0.35, 0.0))


func _add_inside(s: Sculpture) -> void:
	s.paint(Surface.BARK, DARK_PLANK, 0.8)
	s.limb(Vector3(0.0, 0.02, -1.30), Vector3(0.0, 0.04, 1.40), 0.24, 0.10, 0.22, Vector3.UP)
	s.limb(Vector3(0.0, 0.0, 1.34), Vector3(0.0, 0.52, 1.56), 0.075, 0.050)
	s.paint(Surface.BARK, RIB, 0.7)
	for rib in RIBS:
		var place := -0.95 + 0.55 * rib
		for side in SIDES:
			var wide := 0.50 if rib in [1, 2] else 0.42
			s.path([Vector3(0.05 * side, 0.07, place), Vector3(wide * 0.72 * side, 0.12, place), Vector3(wide * side, 0.40 + 0.05 * (rib % 2), place)], [0.036, 0.036, 0.026])
	s.limb(Vector3(-0.48, 0.30, -0.42), Vector3(0.48, 0.30, -0.38), 0.105, 0.105, 0.30, Vector3.UP)
	s.paint(Surface.MOSS, MOSS, 1.7)
	s.melt(0.03)
	for pad: Vector4 in [Vector4(0.34, 0.34, 0.62, 0.17), Vector4(-0.46, 0.34, -0.80, 0.15), Vector4(-0.20, 0.09, 0.40, 0.18)]:
		s.egg(Vector3(pad.x, pad.y, pad.z), Vector3(pad.w * 0.7, 0.045, pad.w * 1.4))
	s.paint(Surface.BONE, BONE)
	s.melt(0.012)
	s.egg(Vector3(0.05, 0.16, 0.15), Vector3(0.095, 0.092, 0.105))
	s.egg(Vector3(0.05, 0.10, 0.24), Vector3(0.060, 0.055, 0.058))
	s.melt(0.0)
	s.paint(Surface.VOID, HOLLOW)
	s.carve(func() -> void:
		for side in SIDES:
			s.egg(Vector3(0.05 + 0.040 * side, 0.185, 0.245), Vector3.ONE * 0.030)
	)
	s.paint(Surface.BONE, BONE.darkened(0.15))
	for rib in 4:
		var place := -0.02 - 0.085 * rib
		s.path([Vector3(-0.02, 0.085, place), Vector3(0.12, 0.17, place), Vector3(0.20, 0.09, place + 0.02)], [0.018, 0.018, 0.010])


func _add_oar(s: Sculpture) -> void:
	s.paint(Surface.BARK, RIB, 0.7)
	s.limb(Vector3(-0.86, 0.03, 1.10), Vector3(-0.95, 0.10, -0.60), 0.032, 0.030)
	s.limb(Vector3(-0.84, 0.0, 1.56), Vector3(-0.86, 0.05, 1.06), 0.095, 0.055, 0.35, Vector3.UP)


func get_shader() -> String:
	return "scenery_sculpted"


func get_look() -> Dictionary:
	return {"brightness": 1.25, "rim_strength": 0.5, "rim_color": Color(0.70, 0.74, 0.54)}
