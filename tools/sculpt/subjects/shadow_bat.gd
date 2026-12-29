extends RefCounted

const Sculpture := preload("res://tools/sculpt/sculpture.gd")
const Surface := Sculpture.Surface
const SIDES := Sculpture.SIDES
const FUR := Color(0.25, 0.16, 0.24)
const SKIN := Color(0.33, 0.19, 0.24)
const MEMBRANE := Color(0.27, 0.12, 0.17)
const HOLLOW := Color(0.05, 0.02, 0.03)
const FANG := Color(0.84, 0.77, 0.62)
const EYE := Color(1.0, 0.45, 0.10)
const FLIGHT_HEIGHT := 1.15
const FLAP := 0.55


func build(s: Sculpture) -> void:
	s.cell = 0.0125
	s.triangles = 950
	s.bob_with_steps()
	_add_body(s)
	_add_head(s)
	s.flap_from(FLIGHT_HEIGHT, FLAP)
	for side in SIDES:
		_add_wing(s, side)
	s.stop_moving()


func get_look() -> Dictionary:
	return {"brightness": 1.7, "rim_strength": 0.8}


func _add_body(s: Sculpture) -> void:
	s.paint(Surface.FUR, FUR)
	s.melt(0.04)
	s.egg(Vector3(0.0, 1.13, -0.04), Vector3(0.155, 0.150, 0.215), Vector3(16.0, 0.0, 0.0))
	s.egg(Vector3(0.0, 1.17, 0.09), Vector3(0.150, 0.130, 0.110))
	s.paint(Surface.SKIN, SKIN)
	s.melt(0.01)
	for side in SIDES:
		s.path([Vector3(0.07 * side, 1.05, -0.16), Vector3(0.08 * side, 0.97, -0.20), Vector3(0.08 * side, 0.92, -0.15)], [0.026, 0.018, 0.005])
	s.melt(0.0)


func _add_head(s: Sculpture) -> void:
	s.refine(1.5)
	s.paint(Surface.FUR, FUR.lightened(0.05))
	s.melt(0.02)
	s.egg(Vector3(0.0, 1.22, 0.21), Vector3(0.112, 0.105, 0.110))
	s.paint(Surface.SKIN, SKIN)
	s.egg(Vector3(0.0, 1.185, 0.295), Vector3(0.058, 0.050, 0.050))
	s.limb(Vector3(0.0, 1.20, 0.335), Vector3(0.0, 1.245, 0.330), 0.024, 0.008)
	for side in SIDES:
		s.limb(Vector3(0.060 * side, 1.29, 0.19), Vector3(0.125 * side, 1.47, 0.15), 0.058, 0.007, 0.42, Vector3(0.2 * side, 0.0, 1.0))
	s.melt(0.006)
	s.paint(Surface.VOID, HOLLOW)
	s.carve(func() -> void:
		for side in SIDES:
			s.egg(Vector3(0.055 * side, 1.248, 0.300), Vector3(0.026, 0.016, 0.026), Vector3(0.0, 0.0, 18.0 * side))
		s.egg(Vector3(0.0, 1.150, 0.325), Vector3(0.042, 0.020, 0.040))
	)
	s.melt(0.0)
	s.paint(Surface.GLOW, EYE)
	for side in SIDES:
		s.egg(Vector3(0.055 * side, 1.246, 0.283), Vector3(0.015, 0.010, 0.012))
	s.paint(Surface.BONE, FANG)
	for side in SIDES:
		s.limb(Vector3(0.022 * side, 1.162, 0.332), Vector3(0.022 * side, 1.105, 0.330), 0.011, 0.003)
	s.refine(1.0)


func _add_wing(s: Sculpture, side: float) -> void:
	var root := Vector3(0.12 * side, 1.18, 0.03)
	var wrist := Vector3(0.50 * side, 1.23, 0.17)
	s.paint(Surface.SKIN, SKIN)
	s.melt(0.012)
	var ends: Array[Vector3] = [
		Vector3(1.02 * side, 1.18, 0.02), Vector3(0.86 * side, 1.15, -0.30), Vector3(0.56 * side, 1.14, -0.40), Vector3(0.20 * side, 1.14, -0.32)
	]
	s.limb(root, wrist, 0.036, 0.026)
	s.limb(wrist, wrist + Vector3(0.0, 0.03, 0.08), 0.016, 0.004)
	for end in ends:
		s.limb(wrist, end, 0.020, 0.006)
	s.paint(Surface.SKIN, MEMBRANE, 0.6)
	s.melt(0.015)
	for index in ends.size() - 1:
		var middle := (ends[index] + ends[index + 1]) * 0.5
		s.limb(wrist, middle.lerp(wrist, 0.16), 0.030, 0.150, 0.09, Vector3.UP)
	s.limb(root, wrist.lerp(ends[3], 0.5), 0.05, 0.12, 0.11, Vector3.UP)
	s.melt(0.0)
