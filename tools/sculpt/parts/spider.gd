extends RefCounted

const Sculpture := preload("res://tools/sculpt/sculpture.gd")
const Surface := Sculpture.Surface
const SIDES := Sculpture.SIDES
const LEG_PAIRS := 4
const HIP_HEIGHT := 0.48
const LEG_SWING := 0.42
const EYES: Array[Vector3] = [Vector3(0.040, 0.545, 0.470), Vector3(0.095, 0.565, 0.440), Vector3(0.045, 0.605, 0.440), Vector3(0.105, 0.615, 0.395)]

var shell := Color(0.60, 0.55, 0.52)
var joint := Color(0.30, 0.25, 0.30)
var marking := Color(0.42, 0.14, 0.40)
var fang := Color(0.12, 0.09, 0.10)
var glow := Color(0.86, 0.36, 1.0)
var shell_surface := Surface.BONE
var size := 1.0
var triangles := 1350


func build(s: Sculpture) -> void:
	s.cell = 0.0125 * size
	s.triangles = triangles
	s.scale_everything(size)
	for pair in LEG_PAIRS:
		for side in SIDES:
			_add_leg(s, pair, side)
	s.bob_with_steps()
	_add_body(s)
	_add_face(s)
	add_back(s)


func add_back(_s: Sculpture) -> void:
	pass


func _add_leg(s: Sculpture, pair: int, side: float) -> void:
	var turn := 1.0 if pair % 2 == 0 else -1.0
	var ahead: float = [0.95, 0.35, -0.35, -0.95][pair]
	var out := Vector3(cos(ahead) * side, 0.0, sin(ahead))
	var root := Vector3(0.0, HIP_HEIGHT, 0.10) + out * 0.17
	s.swing_from(HIP_HEIGHT, LEG_SWING * side * turn)
	if pair == 0:
		s.strike_with_wing(side)
	var knee := root + out * 0.33 + Vector3.UP * 0.36
	var shin := root + out * 0.66 + Vector3.UP * 0.06
	var foot := root + out * 0.80 - Vector3.UP * (HIP_HEIGHT - 0.01)
	s.melt(0.006)
	s.paint(shell_surface, shell)
	s.path([root, root + out * 0.17 + Vector3.UP * 0.21, knee], [0.046, 0.050, 0.030])
	s.limb(knee, shin, 0.042, 0.026)
	s.paint(Surface.LEATHER, joint)
	s.egg(knee, Vector3.ONE * 0.036)
	s.limb(shin, foot, 0.028, 0.006)
	s.melt(0.0)
	s.limb(knee + Vector3.UP * 0.02, knee + Vector3.UP * 0.12 + out * 0.03, 0.018, 0.003)
	s.stop_moving()


func _add_body(s: Sculpture) -> void:
	s.paint(shell_surface, shell)
	s.melt(0.03)
	s.egg(Vector3(0.0, 0.50, 0.14), Vector3(0.185, 0.125, 0.220))
	s.paint(Surface.LEATHER, joint)
	s.limb(Vector3(0.0, 0.50, -0.02), Vector3(0.0, 0.54, -0.18), 0.070, 0.090)
	s.egg(Vector3(0.0, 0.62, -0.42), Vector3(0.270, 0.235, 0.340), Vector3(-14.0, 0.0, 0.0))
	s.melt(0.012)
	s.paint(shell_surface, shell)
	for plate in 4:
		var share := plate / 3.0
		var place := Vector3(0.0, 0.775 - 0.05 * share * share * 2.0, -0.22 - 0.42 * share)
		s.egg(place, Vector3(0.205 - 0.045 * share, 0.080, 0.105), Vector3(-20.0 - 26.0 * share, 0.0, 0.0))
	s.paint(Surface.SKIN, marking, 0.4)
	for side in SIDES:
		s.limb(Vector3(0.225 * side, 0.62, -0.28), Vector3(0.18 * side, 0.60, -0.62), 0.042, 0.018)
	s.melt(0.0)
	s.paint(Surface.LEATHER, fang)
	s.limb(Vector3(0.0, 0.56, -0.72), Vector3(0.0, 0.60, -0.84), 0.045, 0.006)


func _add_face(s: Sculpture) -> void:
	s.refine(1.4)
	s.paint(shell_surface, shell)
	s.melt(0.02)
	s.egg(Vector3(0.0, 0.53, 0.355), Vector3(0.125, 0.105, 0.120))
	s.paint(Surface.LEATHER, joint)
	for side in SIDES:
		s.path([Vector3(0.055 * side, 0.47, 0.440), Vector3(0.075 * side, 0.41, 0.520), Vector3(0.060 * side, 0.34, 0.530)], [0.044, 0.038, 0.024])
	s.melt(0.0)
	s.paint(Surface.BONE, fang)
	for side in SIDES:
		s.path([Vector3(0.060 * side, 0.35, 0.532), Vector3(0.048 * side, 0.27, 0.540), Vector3(0.022 * side, 0.20, 0.505)], [0.022, 0.016, 0.003])
	s.paint(Surface.GLOW, glow)
	for eye in EYES:
		for side in SIDES:
			s.egg(Vector3(eye.x * side, eye.y, eye.z), Vector3.ONE * (0.017 if eye.y < 0.58 else 0.012))
	s.refine(1.0)
