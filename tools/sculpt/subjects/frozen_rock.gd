extends RefCounted

const Sculpture := preload("res://tools/sculpt/sculpture.gd")
const Surface := Sculpture.Surface
const ROCK := Color(0.30, 0.285, 0.275)
const DARK_ROCK := Color(0.215, 0.205, 0.205)
const ICE := Color(0.14, 0.27, 0.35)
const WOOD := Color(0.32, 0.23, 0.15)
const IRON := Color(0.32, 0.32, 0.34)
const FLAG := Color(0.33, 0.07, 0.06)
const SLABS := 12
const SNOW_COVER := 0.62
const TEETH: Array[Array] = [
	[Vector3(-0.30, 0.95, -0.20), Vector3(1.15, 2.30, 1.00), Vector3(8.0, 24.0, -13.0)],
	[Vector3(0.52, 0.72, -0.28), Vector3(0.98, 1.80, 0.92), Vector3(-6.0, -18.0, -17.0)],
	[Vector3(0.12, 0.60, 0.46), Vector3(1.10, 1.45, 0.80), Vector3(15.0, 8.0, -9.0)],
	[Vector3(-0.82, 0.48, 0.34), Vector3(0.80, 1.20, 0.80), Vector3(10.0, 40.0, -8.0)],
	[Vector3(-0.20, 0.50, -0.88), Vector3(1.05, 1.30, 0.66), Vector3(-14.0, 12.0, -6.0)],
]
const ICICLES: Array[Vector4] = [
	Vector4(0.30, 1.12, 0.86, 0.46), Vector4(0.10, 1.16, 0.88, 0.62), Vector4(-0.10, 1.12, 0.87, 0.36),
	Vector4(0.98, 1.20, -0.14, 0.52), Vector4(0.98, 1.16, -0.36, 0.38), Vector4(-0.90, 0.96, 0.72, 0.34)
]


func build(s: Sculpture) -> void:
	s.cell = 0.034
	s.triangles = 1250
	s.texture_size = 512
	for index in TEETH.size():
		s.paint(Surface.FROSTED, ROCK if index % 2 == 0 else DARK_ROCK, SNOW_COVER)
		s.boulder(TEETH[index][0], TEETH[index][1], TEETH[index][2], 0.44)
	for slab in SLABS:
		var angle := TAU * slab / SLABS
		var out := Vector3(cos(angle), 0.0, sin(angle)) * (1.04 + 0.12 * sin(slab * 2.2))
		var tall := 0.36 + 0.26 * sin(slab * 1.7)
		var wide := 0.74 + 0.34 * sin(slab * 2.9)
		s.paint(Surface.FROSTED, DARK_ROCK if slab % 3 == 0 else ROCK, SNOW_COVER)
		s.boulder(out + Vector3.UP * tall * 0.30, Vector3(wide * 1.2, maxf(tall, 0.22), wide * 0.72), Vector3(26.0 * sin(slab * 2.3), slab * 67.0, 24.0 * cos(slab * 1.9)), 0.50)
	s.paint(Surface.MINERAL, ICE)
	for icicle in ICICLES:
		var root := Vector3(icicle.x, icicle.y, icicle.z)
		s.spar(root, root + Vector3.DOWN * icicle.w, 0.130, 0.110, 0.85)
	_add_standard(s)


func get_shader() -> String:
	return "scenery_sculpted"


func get_look() -> Dictionary:
	return {"brightness": 1.55, "rim_strength": 0.7, "rim_color": Color(0.58, 0.66, 0.74)}


func _add_standard(s: Sculpture) -> void:
	var foot := Vector3(-0.98, 0.05, 0.86)
	var top := Vector3(-1.12, 2.48, 0.52)
	s.paint(Surface.BARK, WOOD, 0.8)
	s.limb(foot, top, 0.052, 0.046)
	s.limb(top + Vector3(-0.36, -0.28, 0.02), top + Vector3(0.42, -0.10, 0.03), 0.042, 0.038)
	s.paint(Surface.METAL, IRON)
	s.blade(top - Vector3.UP * 0.05, top + Vector3(-0.02, 0.34, -0.05), 0.120, 0.050, Vector3.BACK, 0.8)
	s.paint(Surface.CLOTH, FLAG, 1.9)
	for strip in 3:
		var root := top + Vector3(-0.22 + 0.22 * strip, -0.25 + 0.05 * strip, 0.05)
		s.path([root, root + Vector3(0.03, -0.42, 0.06), root + Vector3(0.05, -0.78 - 0.16 * (strip % 2), 0.0)], [0.130, 0.125, 0.030], 0.30)
