extends "res://tools/sculpt/parts/yeti.gd"

const ROPE := Color(0.40, 0.32, 0.20)
const LOG := Color(0.25, 0.18, 0.13)
const IRON := Color(0.34, 0.25, 0.20)
const WEED := Color(0.17, 0.20, 0.08)


func _init() -> void:
	fur = Color(0.34, 0.34, 0.43)
	under_fur = Color(0.20, 0.19, 0.28)
	back_fur = Color(0.17, 0.19, 0.10)
	skin = Color(0.40, 0.36, 0.50)
	claw = Color(0.13, 0.11, 0.10)
	horn = Color(0.50, 0.43, 0.30)
	glow = Color(1.0, 0.70, 0.22)
	size = 1.10
	triangles = 1500
	horn_length = 0.55


func add_clothes(s: Sculpture) -> void:
	s.paint(Surface.LEATHER, ROPE)
	s.hoop(Vector3(0.0, 0.900, -0.01), Vector2(0.255, 0.215), 0.026)
	s.path([Vector3(-0.290, 1.440, 0.110), Vector3(-0.060, 1.180, 0.250), Vector3(0.215, 0.930, 0.190)], [0.022, 0.022, 0.022])
	s.paint(Surface.MOSS, WEED, 1.7)
	for strand: Vector3 in [Vector3(0.0, 0.880, 0.215), Vector3(-0.140, 0.880, 0.170), Vector3(0.130, 0.880, 0.180), Vector3(0.0, 0.880, -0.225)]:
		s.path([strand, strand + Vector3(0.01, -0.20, 0.02 * signf(strand.z)), strand + Vector3(-0.02, -0.42, 0.0)], [0.062, 0.056, 0.010], 0.4)


func add_forearm(s: Sculpture, side: float) -> void:
	if side < 0.0:
		return
	var hand := Vector3(0.545, 0.480, 0.200)
	var way := Vector3(0.05, 0.86, 0.50).normalized()
	s.paint(Surface.BARK, LOG, 1.4)
	s.melt(0.03)
	s.path([hand - way * 0.28, hand + way * 0.16, hand + way * 0.72], [0.046, 0.054, 0.120])
	s.egg(hand + way * 0.78, Vector3(0.132, 0.125, 0.128))
	s.melt(0.0)
	s.paint(Surface.METAL, IRON)
	for spike in 6:
		var angle := TAU * spike / 6.0
		var out := Vector3(cos(angle), 0.0, sin(angle)).rotated(Vector3.RIGHT, 0.52)
		var root := hand + way * (0.62 + 0.14 * (spike % 2)) + out * 0.090
		s.limb(root, root + out * 0.115, 0.022, 0.003)


func get_look() -> Dictionary:
	return {"brightness": 1.55, "rim_strength": 0.8, "rim_color": Color(0.70, 0.72, 0.60), "eye_glow": 1.6}
