extends RefCounted

const Sculpture := preload("res://tools/sculpt/sculpture.gd")
const Surface := Sculpture.Surface
const SIDES := Sculpture.SIDES
const NOSE := Color(0.05, 0.04, 0.045)
const HIP_HEIGHT := 0.46
const KNEE_HEIGHT := 0.22
const LEG_SWING := 0.62
const KNEE_BEND := 0.5
const FRONT := 0.23
const BACK := -0.27

var fur := Color.WHITE
var chest := Color.WHITE
var socks := Color.WHITE
var tail_tip := Color.WHITE
var eye := Color(0.95, 0.66, 0.16)
var size := 1.0
var bushiness := 1.0
var ruff := 1.0

var _s: Sculpture


func build(sculpture: Sculpture) -> void:
	_s = sculpture
	_s.cell = 0.0125
	_s.triangles = 1150
	_s.place(Transform3D(Basis.from_scale(Vector3.ONE * size), Vector3.ZERO))
	for side in SIDES:
		_add_front_leg(side)
		_add_back_leg(side)
	_s.bob_with_steps()
	_add_body()
	_add_head()
	_add_tail()
	add_extras()


func add_extras() -> void:
	pass


func _add_front_leg(side: float) -> void:
	_s.swing_from(HIP_HEIGHT * size, LEG_SWING * side, FRONT * size)
	_s.melt(0.025)
	_s.paint(Surface.FUR, fur)
	_s.limb(Vector3(0.085 * side, 0.48, FRONT), Vector3(0.090 * side, 0.26, FRONT - 0.02), 0.070, 0.042)
	_s.paint(Surface.FUR, socks)
	_s.limb(Vector3(0.090 * side, 0.26, FRONT - 0.02), Vector3(0.090 * side, 0.06, FRONT), 0.038, 0.029)
	_s.egg(Vector3(0.090 * side, 0.032, FRONT + 0.030), Vector3(0.040, 0.030, 0.056))
	_s.stop_moving()


func _add_back_leg(side: float) -> void:
	_s.swing_from(HIP_HEIGHT * size, -LEG_SWING * side, BACK * size)
	_s.melt(0.025)
	_s.paint(Surface.FUR, fur)
	_s.limb(Vector3(0.085 * side, 0.47, BACK), Vector3(0.100 * side, 0.29, BACK + 0.05), 0.092, 0.050)
	_s.limb(Vector3(0.100 * side, 0.29, BACK + 0.05), Vector3(0.095 * side, 0.18, BACK - 0.075), 0.044, 0.030)
	_s.paint(Surface.FUR, socks)
	_s.limb(Vector3(0.095 * side, 0.18, BACK - 0.075), Vector3(0.095 * side, 0.05, BACK - 0.03), 0.031, 0.028)
	_s.egg(Vector3(0.095 * side, 0.032, BACK + 0.005), Vector3(0.039, 0.030, 0.054))
	_s.stop_moving()


func _add_body() -> void:
	_s.paint(Surface.FUR, fur)
	_s.melt(0.05)
	_s.egg(Vector3(0.0, 0.52, 0.17), Vector3(0.135, 0.150, 0.20))
	_s.egg(Vector3(0.0, 0.52, -0.08), Vector3(0.112, 0.118, 0.24))
	_s.egg(Vector3(0.0, 0.53, -0.27), Vector3(0.120, 0.132, 0.15))
	_s.limb(Vector3(0.0, 0.57, 0.26), Vector3(0.0, 0.72, 0.39), 0.115 * ruff, 0.088)
	_s.paint(Surface.FUR, chest)
	_s.egg(Vector3(0.0, 0.52, 0.325), Vector3(0.090 * ruff, 0.125 * ruff, 0.070 * ruff), Vector3(-24.0, 0.0, 0.0))
	_s.egg(Vector3(0.0, 0.61, 0.38), Vector3(0.082, 0.090, 0.060), Vector3(-20.0, 0.0, 0.0))


func _add_head() -> void:
	_s.refine(1.5)
	_s.paint(Surface.FUR, fur)
	_s.melt(0.025)
	_s.egg(Vector3(0.0, 0.795, 0.435), Vector3(0.105, 0.092, 0.115))
	_s.limb(Vector3(0.0, 0.79, 0.50), Vector3(0.0, 0.762, 0.655), 0.052, 0.029)
	for side in SIDES:
		_s.limb(Vector3(0.015 * side, 0.832, 0.515), Vector3(0.075 * side, 0.838, 0.470), 0.018, 0.014)
	_s.paint(Surface.FUR, chest)
	_s.limb(Vector3(0.0, 0.750, 0.49), Vector3(0.0, 0.738, 0.640), 0.044, 0.024)
	for side in SIDES:
		_s.egg(Vector3(0.070 * side, 0.750, 0.445), Vector3(0.050, 0.055, 0.060))
	_s.melt(0.008)
	_s.paint(Surface.VOID, NOSE)
	_s.carve(func() -> void:
		for side in SIDES:
			_s.egg(Vector3(0.048 * side, 0.812, 0.532), Vector3(0.022, 0.013, 0.022), Vector3(0.0, 0.0, 16.0 * side))
		_s.block(Vector3(0.0, 0.742, 0.640), Vector3(0.09, 0.007, 0.10))
	)
	_s.melt(0.0)
	_s.egg(Vector3(0.0, 0.782, 0.678), Vector3(0.022, 0.018, 0.020))
	_s.paint(Surface.GLOW, eye)
	for side in SIDES:
		_s.egg(Vector3(0.047 * side, 0.811, 0.517), Vector3(0.013, 0.011, 0.012))
	for side in SIDES:
		_s.paint(Surface.FUR, fur)
		_s.melt(0.012)
		_s.limb(Vector3(0.062 * side, 0.860, 0.405), Vector3(0.090 * side, 1.010, 0.390), 0.046, 0.008, 0.45, Vector3(0.2 * side, 0.0, 1.0))
	_s.melt(0.0)
	_s.refine(1.0)


func _add_tail() -> void:
	var bush := 0.085 * bushiness
	_s.paint(Surface.FUR, fur)
	_s.melt(0.04)
	_s.path([Vector3(0.0, 0.56, -0.38), Vector3(0.0, 0.52, -0.52), Vector3(0.0, 0.44, -0.68)], [0.045, bush * 0.9, bush])
	_s.paint(Surface.FUR, tail_tip)
	_s.path([Vector3(0.0, 0.44, -0.69), Vector3(0.0, 0.42, -0.80), Vector3(0.0, 0.47, -0.92)], [bush * 0.98, bush * 0.7, 0.012])
	_s.melt(0.0)
