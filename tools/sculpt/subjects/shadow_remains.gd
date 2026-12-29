extends RefCounted

const Sculpture := preload("res://tools/sculpt/sculpture.gd")
const Surface := Sculpture.Surface
const FLESH := Color(0.40, 0.38, 0.40)
const NAIL := Color(0.12, 0.10, 0.12)
const ASH := Color(0.30, 0.29, 0.30)
const HANDS: Array[Vector4] = [
	Vector4(-0.30, 0.10, 0.42, 0.3), Vector4(0.16, 0.26, 0.34, 1.9), Vector4(0.34, -0.20, 0.45, 3.4), Vector4(-0.10, -0.34, 0.30, 4.8), Vector4(0.62, 0.22, 0.26, 2.6)
]


func build(s: Sculpture) -> void:
	s.cell = 0.0125
	s.triangles = 900
	for hand in HANDS:
		_add_hand(s, Vector3(hand.x, 0.0, hand.y), hand.z, hand.w)


func get_shader() -> String:
	return "scenery_sculpted"


func get_look() -> Dictionary:
	return {"brightness": 1.25}


func _add_hand(s: Sculpture, foot: Vector3, tall: float, turn: float) -> void:
	var facing := Vector3(sin(turn), 0.0, cos(turn))
	var across := Vector3(facing.z, 0.0, -facing.x)
	var wrist := foot + Vector3.UP * tall * 0.62 + facing * 0.05
	var palm := wrist + Vector3.UP * 0.075 + facing * 0.02
	s.melt(0.03)
	s.paint(Surface.STONE, ASH, 0.3)
	s.egg(foot, Vector3(0.150, 0.045, 0.140))
	s.paint(Surface.SKIN, FLESH, 0.4)
	s.limb(foot - Vector3.UP * 0.05, wrist, 0.048, 0.034)
	s.egg(palm, Vector3(0.045, 0.055, 0.045))
	s.melt(0.008)
	for finger in 5:
		var spread := across * 0.030 * (finger - 2.0)
		var knuckle := palm + spread + Vector3.UP * (0.045 - 0.010 * absf(finger - 2.0))
		var bend := knuckle + spread * 0.9 + Vector3.UP * 0.065 + facing * 0.012
		var tip := bend + spread * 0.2 + Vector3.UP * 0.030 + facing * 0.055
		s.paint(Surface.SKIN, FLESH, 0.4)
		s.limb(knuckle, bend, 0.017, 0.014)
		s.limb(bend, tip, 0.014, 0.010)
		s.paint(Surface.BONE, NAIL)
		s.limb(tip, tip + facing * 0.022 - Vector3.UP * 0.006, 0.009, 0.002)
	s.melt(0.0)
