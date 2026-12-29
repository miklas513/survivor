extends RefCounted

const Sculpture := preload("res://tools/sculpt/sculpture.gd")
const Surface := Sculpture.Surface
const SIDES := Sculpture.SIDES
const COAT := Color(0.19, 0.17, 0.155)
const HOOD := Color(0.20, 0.22, 0.25)
const FLESH := Color(0.42, 0.47, 0.51)
const SNOW := Color(0.56, 0.59, 0.63)
const LEATHER := Color(0.24, 0.17, 0.12)
const WOOD := Color(0.33, 0.24, 0.16)
const IRON := Color(0.33, 0.33, 0.35)
const FLAG := Color(0.32, 0.07, 0.06)
const HOLLOW := Color(0.03, 0.03, 0.04)
const DRIFTS: Array[Vector4] = [Vector4(-0.50, 0.10, 0.44, 0.30), Vector4(0.10, -0.26, 0.60, 0.26), Vector4(0.62, 0.14, 0.40, 0.30), Vector4(-0.05, 0.30, 0.30, 0.18), Vector4(-0.10, 0.02, 0.20, 0.12)]


func build(s: Sculpture) -> void:
	s.cell = 0.015
	s.triangles = 1100
	s.paint(Surface.CLOTH, COAT, 1.7)
	s.melt(0.03)
	s.limb(Vector3(-0.32, 0.13, -0.02), Vector3(0.16, 0.13, 0.02), 0.165, 0.150)
	s.path([Vector3(0.14, 0.12, 0.08), Vector3(0.46, 0.20, 0.24), Vector3(0.60, 0.05, 0.42)], [0.115, 0.090, 0.075])
	s.path([Vector3(0.14, 0.10, -0.06), Vector3(0.52, 0.09, -0.08), Vector3(0.88, 0.06, -0.02)], [0.110, 0.085, 0.070])
	s.path([Vector3(-0.28, 0.20, 0.10), Vector3(-0.36, 0.18, 0.36), Vector3(-0.52, 0.12, 0.58)], [0.080, 0.066, 0.056])
	s.paint(Surface.CLOTH, HOOD, 1.5)
	s.egg(Vector3(-0.54, 0.17, -0.06), Vector3(0.150, 0.135, 0.145))
	s.melt(0.006)
	s.paint(Surface.SKIN, FLESH, 0.4)
	s.egg(Vector3(-0.60, 0.205, 0.015), Vector3(0.085, 0.080, 0.090))
	s.paint(Surface.VOID, HOLLOW)
	s.carve(func() -> void:
		for side in SIDES:
			s.egg(Vector3(-0.612 + 0.034 * side, 0.262, 0.062 + 0.012 * side), Vector3(0.022, 0.024, 0.022))
		s.egg(Vector3(-0.585, 0.225, 0.105), Vector3(0.026, 0.024, 0.020))
	)
	s.melt(0.004)
	s.paint(Surface.SKIN, FLESH, 0.4)
	for finger in 4:
		var root := Vector3(-0.56 + 0.028 * finger, 0.12, 0.62)
		s.path([root, root + Vector3(-0.02, 0.05, 0.05), root + Vector3(-0.03, 0.02, 0.10)], [0.019, 0.015, 0.008])
	s.melt(0.0)
	s.paint(Surface.LEATHER, LEATHER)
	for boot: Array in [[Vector3(0.60, 0.07, 0.42), Vector3(0.70, 0.06, 0.52)], [Vector3(0.88, 0.07, -0.02), Vector3(0.96, 0.15, 0.0)]]:
		s.limb(boot[0], boot[1], 0.078, 0.052)
	s.limb(Vector3(-0.10, 0.27, -0.10), Vector3(0.10, 0.25, -0.16), 0.110, 0.105)
	s.paint(Surface.SNOW, SNOW)
	s.melt(0.05)
	for drift in DRIFTS:
		s.egg(Vector3(drift.x, 0.0 if drift.w > 0.13 else 0.255, drift.y - 0.10), Vector3(drift.z, 0.105 if drift.w > 0.13 else 0.050, drift.w))
	s.melt(0.0)
	_add_standard(s)


func get_shader() -> String:
	return "scenery_sculpted"


func get_look() -> Dictionary:
	return {"brightness": 1.3}


func _add_standard(s: Sculpture) -> void:
	s.paint(Surface.BARK, WOOD, 0.8)
	s.limb(Vector3(-0.96, 0.02, -0.34), Vector3(0.52, 0.42, -0.54), 0.026, 0.024)
	s.paint(Surface.METAL, IRON)
	s.blade(Vector3(-0.92, 0.03, -0.33), Vector3(-1.24, -0.03, -0.29), 0.085, 0.034, Vector3.UP, 0.8)
	s.paint(Surface.CLOTH, FLAG, 1.9)
	s.path([Vector3(0.34, 0.36, -0.52), Vector3(0.46, 0.16, -0.70), Vector3(0.44, 0.045, -0.98)], [0.130, 0.170, 0.060], 0.18, Vector3(0.1, 1.0, 0.4))
