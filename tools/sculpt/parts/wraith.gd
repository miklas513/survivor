extends RefCounted

const Sculpture := preload("res://tools/sculpt/sculpture.gd")
const Surface := Sculpture.Surface
const SIDES := Sculpture.SIDES
const SHOULDER_HEIGHT := 1.38
const ARM_SWING := 0.34

var cloth := Color(0.52, 0.62, 0.70)
var shroud := Color(0.34, 0.42, 0.52)
var bone := Color(0.72, 0.76, 0.74)
var hollow := Color(0.02, 0.035, 0.05)
var glow := Color(0.40, 0.92, 1.0)
var size := 1.0
var triangles := 1050


func build(s: Sculpture) -> void:
	s.cell = 0.014 * size
	s.triangles = triangles
	s.scale_everything(size)
	s.bob_with_steps()
	_add_shroud(s)
	_add_hood(s)
	add_face(s)
	for side in SIDES:
		_add_arm(s, side)


func get_shader() -> String:
	return "creature_spirit"


func _add_shroud(s: Sculpture) -> void:
	s.paint(Surface.CLOTH, cloth, 1.5)
	s.melt(0.05)
	s.egg(Vector3(0.0, 1.27, 0.0), Vector3(0.215, 0.215, 0.150))
	s.skirt(Vector3(0.0, 0.40, -0.10), Vector3(0.0, 1.28, 0.0), 0.275, 0.170, 0.72, Vector2(8.0, 0.065))
	s.paint(Surface.CLOTH, shroud, 1.8)
	s.melt(0.02)
	for tatter in 7:
		var angle := TAU * tatter / 7.0
		var out := Vector3(cos(angle) * 0.235, 0.0, sin(angle) * 0.17 - 0.09)
		var low := 0.10 + 0.13 * (tatter % 3)
		s.path(
			[out + Vector3.UP * 0.62, out * 1.08 + Vector3(0.0, 0.40, -0.05), out * 1.05 + Vector3(0.0, low, -0.17)],
			[0.075, 0.062, 0.008], 0.4, Vector3(cos(angle), 0.0, sin(angle))
		)
	s.melt(0.0)


func _add_hood(s: Sculpture) -> void:
	s.paint(Surface.CLOTH, cloth, 1.3)
	s.melt(0.04)
	s.egg(Vector3(0.0, 1.62, 0.02), Vector3(0.165, 0.185, 0.170))
	s.limb(Vector3(0.0, 1.73, -0.05), Vector3(0.0, 1.62, -0.27), 0.115, 0.012)
	s.skirt(Vector3(0.0, 1.27, 0.0), Vector3(0.0, 1.52, 0.01), 0.265, 0.125, 0.75, Vector2(6.0, 0.035))
	s.melt(0.012)
	s.paint(Surface.VOID, hollow)
	s.carve(func() -> void:
		s.egg(Vector3(0.0, 1.595, 0.165), Vector3(0.108, 0.140, 0.120))
	)
	s.melt(0.0)


func add_face(s: Sculpture) -> void:
	s.refine(1.4)
	s.paint(Surface.BONE, bone)
	s.melt(0.02)
	s.egg(Vector3(0.0, 1.635, 0.075), Vector3(0.082, 0.085, 0.080))
	s.egg(Vector3(0.0, 1.545, 0.100), Vector3(0.052, 0.082, 0.050))
	s.melt(0.006)
	s.paint(Surface.VOID, hollow)
	s.carve(func() -> void:
		for side in SIDES:
			s.egg(Vector3(0.036 * side, 1.630, 0.148), Vector3(0.026, 0.032, 0.036), Vector3(0.0, 0.0, -20.0 * side))
		s.egg(Vector3(0.0, 1.520, 0.148), Vector3(0.026, 0.052, 0.036))
	)
	s.melt(0.0)
	s.paint(Surface.GLOW, glow)
	for side in SIDES:
		s.egg(Vector3(0.036 * side, 1.627, 0.126), Vector3(0.013, 0.014, 0.010))
	s.refine(1.0)


func _add_arm(s: Sculpture, side: float) -> void:
	s.swing_from(SHOULDER_HEIGHT, -ARM_SWING * side)
	s.strike_with_arm(side)
	var elbow := Vector3(0.315 * side, 1.16, 0.12)
	var wrist := Vector3(0.265 * side, 1.18, 0.40)
	s.paint(Surface.CLOTH, cloth, 1.6)
	s.melt(0.025)
	s.limb(Vector3(0.20 * side, 1.38, 0.0), elbow, 0.080, 0.070)
	s.strike_with_forearm(side)
	s.limb(elbow, wrist, 0.070, 0.082)
	s.path([elbow, elbow + Vector3(0.02 * side, -0.20, 0.04), elbow + Vector3(0.03 * side, -0.40, -0.02)], [0.070, 0.050, 0.006], 0.5)
	s.melt(0.004)
	s.paint(Surface.BONE, bone)
	var palm := wrist + Vector3(0.0, -0.005, 0.085)
	s.limb(wrist, palm, 0.030, 0.038)
	for finger in 3:
		var spread := 0.036 * (finger - 1)
		s.path([palm + Vector3(spread, 0.0, 0.01), palm + Vector3(spread * 1.6, 0.012, 0.085), palm + Vector3(spread * 1.7, -0.050, 0.145)], [0.017, 0.014, 0.005])
	s.melt(0.0)
	s.stop_moving()
