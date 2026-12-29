extends RefCounted

const Sculpture := preload("res://tools/sculpt/sculpture.gd")
const Surface := Sculpture.Surface
const SIDES := Sculpture.SIDES
const BONE := Color(0.60, 0.52, 0.38)
const HOLLOW := Color(0.03, 0.02, 0.02)
const WAX := Color(0.66, 0.54, 0.36)
const FLAME := Color(1.0, 0.62, 0.20)
const IRON := Color(0.34, 0.32, 0.33)
const SKULLS: Array[Vector3] = [Vector3(-0.22, 0.0, 0.12), Vector3(0.06, 0.02, 0.24), Vector3(0.24, 0.0, -0.02), Vector3(-0.02, 0.15, 0.04)]
const CANDLES: Array[Vector3] = [
	Vector3(-0.42, 0.20, -0.06), Vector3(-0.32, 0.29, -0.20), Vector3(0.40, 0.24, 0.20), Vector3(0.10, 0.34, -0.22), Vector3(0.48, 0.13, 0.06)
]


func build(s: Sculpture) -> void:
	s.cell = 0.012
	s.triangles = 950
	for index in SKULLS.size():
		s.place(Transform3D(Basis(Vector3.UP, 0.9 * index - 1.1), SKULLS[index]))
		_add_skull(s)
	s.reset_place()
	for candle in CANDLES:
		_add_candle(s, Vector3(candle.x, 0.0, candle.z), candle.y)
	s.paint(Surface.BONE, BONE)
	s.limb(Vector3(-0.5, 0.03, 0.34), Vector3(-0.08, 0.05, 0.46), 0.026, 0.022)
	s.limb(Vector3(0.18, 0.03, 0.44), Vector3(0.56, 0.04, 0.30), 0.024, 0.022)
	s.paint(Surface.METAL, IRON)
	s.blade(Vector3(-0.30, 0.05, -0.42), Vector3(0.62, 0.05, -0.30), 0.085, 0.030, Vector3.UP, 0.25)
	s.limb(Vector3(-0.34, 0.05, -0.54), Vector3(-0.30, 0.05, -0.30), 0.022, 0.022)
	s.limb(Vector3(-0.30, 0.05, -0.42), Vector3(-0.50, 0.05, -0.445), 0.020, 0.024)


func get_shader() -> String:
	return "scenery_sculpted"


func get_look() -> Dictionary:
	return {"eye_glow": 1.8, "brightness": 1.2}


func _add_skull(s: Sculpture) -> void:
	s.paint(Surface.BONE, BONE)
	s.melt(0.02)
	s.egg(Vector3(0.0, 0.125, -0.02), Vector3(0.095, 0.095, 0.115))
	s.block(Vector3(0.0, 0.055, 0.075), Vector3(0.095, 0.075, 0.075), Vector3.ZERO, 1.2, 0.02)
	s.melt(0.004)
	s.paint(Surface.VOID, HOLLOW)
	s.carve(func() -> void:
		for side in SIDES:
			s.egg(Vector3(0.038 * side, 0.108, 0.105), Vector3(0.026, 0.026, 0.045))
		s.egg(Vector3(0.0, 0.070, 0.120), Vector3(0.010, 0.018, 0.03))
	)
	s.melt(0.0)


func _add_candle(s: Sculpture, foot: Vector3, tall: float) -> void:
	s.paint(Surface.BONE, WAX, 0.4)
	s.melt(0.012)
	s.egg(foot + Vector3(0.0, 0.008, 0.0), Vector3(0.075, 0.022, 0.070))
	s.limb(foot, foot + Vector3.UP * tall, 0.036, 0.030)
	s.melt(0.0)
	s.paint(Surface.GLOW, FLAME)
	s.limb(foot + Vector3.UP * (tall + 0.02), foot + Vector3.UP * (tall + 0.10), 0.020, 0.003)
