extends RefCounted

const Sculpture := preload("res://tools/sculpt/sculpture.gd")
const Surface := Sculpture.Surface
const SIDES := Sculpture.SIDES
const WOOD := Color(0.50, 0.085, 0.055)
const DARK_WOOD := Color(0.24, 0.035, 0.028)
const LID := Color(0.40, 0.065, 0.045)
const IRON := Color(0.26, 0.25, 0.25)
const BONE := Color(0.92, 0.84, 0.64)
const HOLLOW := Color(0.02, 0.012, 0.010)
const ROPE := Color(0.62, 0.50, 0.32)
const SPARK := Color(1.0, 0.62, 0.16)
const STAVES := 12
const EMBLEMS := 3
const RADIUS := 0.52
const TOP := 1.20
const FUSE_TIP := Vector3(0.37, 1.52, -0.20)
const LID_SKULL := Vector3(-0.03, 1.21, -0.02)


func build(s: Sculpture) -> void:
	s.cell = 0.017
	s.triangles = 1350
	s.texture_size = 512
	_add_staves(s)
	_cut_ends(s)
	s.paint(Surface.METAL, IRON)
	for band: Vector2 in [Vector2(0.10, 0.465), Vector2(0.36, 0.530), Vector2(0.92, 0.530), Vector2(1.17, 0.465)]:
		s.hoop(Vector3(0.0, band.x, 0.0), Vector2(band.y, band.y), 0.042)
	for emblem in EMBLEMS:
		var angle := TAU * emblem / EMBLEMS
		var out := Vector3(sin(angle), 0.0, cos(angle))
		_add_skull(s, out * RADIUS + Vector3.UP * 0.66, out, Vector3.UP, 0.150)
	_add_lid_skull(s)
	_add_fuse(s)


func _add_staves(s: Sculpture) -> void:
	s.paint(Surface.LEATHER, WOOD)
	s.melt(0.05)
	s.limb(Vector3.ZERO, Vector3(0.0, 0.64, 0.0), 0.43, 0.525)
	s.limb(Vector3(0.0, 0.64, 0.0), Vector3(0.0, 1.28, 0.0), 0.525, 0.43)
	s.melt(0.0)
	s.paint(Surface.LEATHER, DARK_WOOD)
	for stave in STAVES:
		var out := Vector3(sin(TAU * stave / STAVES), 0.0, cos(TAU * stave / STAVES))
		s.path([out * 0.425 + Vector3.UP * 0.04, out * 0.515 + Vector3.UP * 0.64, out * 0.425 + Vector3.UP * TOP], [0.020, 0.022, 0.020])


func _cut_ends(s: Sculpture) -> void:
	s.paint(Surface.LEATHER, LID)
	s.carve(func() -> void:
		s.block(Vector3(0.0, TOP + 0.5, 0.0), Vector3(1.6, 1.0, 1.6))
		s.block(Vector3(0.0, -0.5, 0.0), Vector3(1.6, 1.0, 1.6))
	)


func _add_skull(s: Sculpture, face: Vector3, out: Vector3, up: Vector3, radius: float) -> void:
	var across := up.cross(out)
	s.paint(Surface.BONE, BONE)
	s.melt(0.012)
	s.egg(face, Vector3.ONE * radius)
	s.egg(face - up * radius * 0.95 + out * radius * 0.1, Vector3.ONE * radius * 0.56)
	s.melt(0.0)
	s.paint(Surface.VOID, HOLLOW)
	s.carve(func() -> void:
		for side in SIDES:
			s.egg(face + across * radius * 0.46 * side + out * radius * 0.86 - up * radius * 0.10, Vector3.ONE * radius * 0.27)
		s.limb(face + out * radius - up * radius * 0.45, face + out * radius - up * radius * 0.62, radius * 0.09, radius * 0.13)
	)


func _add_lid_skull(s: Sculpture) -> void:
	s.refine(1.6)
	s.paint(Surface.BONE, BONE)
	s.melt(0.02)
	s.egg(LID_SKULL, Vector3(0.235, 0.085, 0.205))
	s.egg(LID_SKULL + Vector3(0.0, 0.0, 0.20), Vector3(0.125, 0.070, 0.110))
	s.melt(0.0)
	s.paint(Surface.VOID, HOLLOW)
	s.carve(func() -> void:
		for side in SIDES:
			s.egg(LID_SKULL + Vector3(0.100 * side, 0.075, 0.045), Vector3(0.068, 0.070, 0.062))
		s.egg(LID_SKULL + Vector3(0.0, 0.080, 0.155), Vector3(0.026, 0.050, 0.040))
	)
	s.refine(1.0)


func _add_fuse(s: Sculpture) -> void:
	s.paint(Surface.LEATHER, ROPE)
	s.path([Vector3(0.27, 1.18, -0.24), Vector3(0.29, 1.34, -0.24), FUSE_TIP], [0.048, 0.044, 0.042])
	s.paint(Surface.GLOW, SPARK)
	s.path([FUSE_TIP, FUSE_TIP + Vector3(-0.01, 0.13, 0.0), FUSE_TIP + Vector3(0.05, 0.32, 0.02)], [0.090, 0.075, 0.012])


func get_shader() -> String:
	return "scenery_sculpted"


func get_look() -> Dictionary:
	return {"brightness": 1.4, "rim_strength": 0.8, "rim_color": Color(1.0, 0.60, 0.40), "eye_glow": 2.0}
