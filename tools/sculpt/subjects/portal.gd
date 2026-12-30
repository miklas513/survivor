extends RefCounted

const Sculpture := preload("res://tools/sculpt/sculpture.gd")
const Surface := Sculpture.Surface
const SIDES := Sculpture.SIDES
const ROCK := Color(0.36, 0.33, 0.35)
const DARK_ROCK := Color(0.20, 0.18, 0.20)
const BONE := Color(0.78, 0.70, 0.52)
const OLD_BONE := Color(0.50, 0.42, 0.30)
const IRON := Color(0.30, 0.27, 0.26)
const SHARD := Color(0.40, 0.13, 0.52)
const HOLLOW := Color(0.02, 0.012, 0.018)
const RUNE := Color(0.78, 0.32, 1.0)
const MIDDLE := Vector3(0.0, 1.35, 0.0)
const RADIUS := 1.06
const STONES := 13
const CLAWS: Array[Array] = [
	[Vector3(0.92, 0.10, 0.10), Vector3(1.52, 0.95, 0.12), Vector3(1.50, 1.85, 0.10), Vector3(0.98, 2.62, 0.16)],
	[Vector3(-0.92, 0.10, -0.06), Vector3(-1.46, 0.90, -0.08), Vector3(-1.52, 1.62, -0.04), Vector3(-1.20, 2.26, 0.08)],
]


func build(s: Sculpture) -> void:
	s.cell = 0.024
	s.triangles = 1900
	s.texture_size = 512
	_add_ring(s)
	_add_foot(s)
	for claw: Array in CLAWS:
		_add_claw(s, claw)
	_add_skull(s, MIDDLE + Vector3(0.0, RADIUS + 0.06, 0.14), 0.235, 14.0)
	_add_skull(s, Vector3(0.74, 0.26, 0.52), 0.155, -10.0)
	_add_skull(s, Vector3(-0.58, 0.22, 0.60), 0.140, 12.0)
	_add_shards(s)


func get_look() -> Dictionary:
	return {"brightness": 1.65, "rim_strength": 0.9, "rim_color": Color(0.72, 0.62, 0.86), "eye_glow": 1.7}


func _add_ring(s: Sculpture) -> void:
	s.paint(Surface.CRAG, DARK_ROCK)
	s.hoop(MIDDLE, Vector2(RADIUS + 0.02, RADIUS + 0.02), 0.115, Vector3(90.0, 0.0, 0.0))
	for stone in STONES:
		var angle := TAU * stone / STONES + 0.07 * sin(stone * 2.7)
		var out := Vector3(sin(angle), cos(angle), 0.0)
		var wide := 0.40 + 0.11 * sin(stone * 4.1)
		var tall := 0.36 + 0.10 * sin(stone * 2.3 + 1.0)
		s.paint(Surface.CRAG, ROCK if stone % 3 != 1 else DARK_ROCK.lightened(0.06))
		s.boulder(MIDDLE + out * (RADIUS + 0.03 * sin(stone * 5.0)), Vector3(wide, tall, 0.44 + 0.07 * sin(stone * 1.9)), Vector3(4.0 * sin(stone * 3.0), 5.0 * cos(stone * 2.0), -rad_to_deg(angle) + 7.0 * sin(stone * 6.0)))
		if stone % 2 == 0 and absf(angle - PI) > 0.7:
			s.paint(Surface.GLOW, RUNE.darkened(0.15))
			var spot := MIDDLE + out * (RADIUS + 0.02) + Vector3.BACK * 0.225
			var across := Vector3(out.y, -out.x, 0.0)
			s.limb(spot - out * 0.09, spot + out * 0.09, 0.016, 0.012)
			s.limb(spot + out * 0.02, spot + across * 0.075 + out * 0.085, 0.013, 0.009)


func _add_foot(s: Sculpture) -> void:
	for slab in 9:
		var angle := TAU * slab / 9.0 + 0.3
		var away := Vector3(cos(angle) * 0.86, 0.09 + 0.03 * sin(slab * 3.0), sin(angle) * 0.42)
		s.paint(Surface.CRAG, ROCK if slab % 2 == 0 else DARK_ROCK)
		s.boulder(away, Vector3(0.56, 0.24 + 0.06 * sin(slab * 2.0), 0.46), Vector3(5.0 * sin(slab * 1.7), slab * 47.0, 6.0 * cos(slab * 2.9)))
	s.paint(Surface.BONE, OLD_BONE)
	for bone in 5:
		var angle := 0.5 + bone * 0.62
		var place := Vector3(cos(angle) * 1.02, 0.22, sin(angle) * 0.62)
		var way := Vector3(cos(bone * 2.4), 0.12, sin(bone * 2.4)) * 0.19
		s.limb(place - way, place + way, 0.030, 0.026)
		s.egg(place + way, Vector3(0.046, 0.036, 0.046))


func _add_claw(s: Sculpture, claw: Array) -> void:
	var line: Array[Vector3] = []
	line.assign(claw)
	s.paint(Surface.BONE, OLD_BONE)
	s.melt(0.02)
	s.path(line, [0.150, 0.125, 0.090, 0.008])
	s.melt(0.0)
	s.paint(Surface.METAL, IRON)
	for step in 2:
		var place := line[1].lerp(line[2], 0.15 + 0.45 * step)
		s.hoop(place, Vector2(0.128 - 0.014 * step, 0.128 - 0.014 * step), 0.034, Vector3(0.0, 0.0, 4.0))
	s.paint(Surface.BONE, OLD_BONE.darkened(0.2))
	for thorn in 3:
		var root := line[thorn].lerp(line[thorn + 1], 0.55)
		var out := Vector3(signf(root.x), 0.35, 0.10)
		s.limb(root, root + out * 0.25, 0.050, 0.005)


func _add_skull(s: Sculpture, face: Vector3, wide: float, tilt: float) -> void:
	s.place(Transform3D(Basis.from_euler(Vector3(-12.0, tilt, tilt * 0.6) * PI / 180.0), face))
	s.refine(1.3)
	s.paint(Surface.BONE, BONE)
	s.melt(0.02)
	s.egg(Vector3(0.0, wide * 0.18, -wide * 0.10), Vector3(wide * 0.92, wide * 0.90, wide))
	s.egg(Vector3(0.0, -wide * 0.55, wide * 0.42), Vector3(wide * 0.56, wide * 0.48, wide * 0.44))
	s.melt(0.0)
	s.paint(Surface.VOID, HOLLOW)
	s.carve(func() -> void:
		for side in SIDES:
			s.egg(Vector3(wide * 0.40 * side, wide * 0.02, wide * 0.84), Vector3(wide * 0.27, wide * 0.24, wide * 0.32))
		s.egg(Vector3(0.0, -wide * 0.36, wide * 0.90), Vector3(wide * 0.10, wide * 0.17, wide * 0.20))
	)
	s.paint(Surface.BONE, OLD_BONE)
	for side in SIDES:
		s.path([Vector3(wide * 0.72 * side, wide * 0.55, 0.0), Vector3(wide * 1.25 * side, wide * 0.80, wide * 0.05), Vector3(wide * 1.45 * side, wide * 1.45, wide * 0.20)], [wide * 0.22, wide * 0.17, 0.006])
	s.refine(1.0)
	s.reset_place()


func _add_shards(s: Sculpture) -> void:
	s.paint(Surface.MINERAL, SHARD)
	for shard: Array in [
		[Vector3(1.12, 0.12, 0.34), Vector3(0.24, 0.56, 0.16), 0.19, false],
		[Vector3(1.30, 0.08, 0.12), Vector3(0.30, 0.30, 0.02), 0.14, true],
		[Vector3(-1.10, 0.10, 0.30), Vector3(-0.22, 0.44, 0.20), 0.17, true],
		[Vector3(-0.86, 0.10, -0.42), Vector3(-0.16, 0.50, -0.20), 0.16, false],
		[Vector3(0.62, 0.10, -0.46), Vector3(0.14, 0.40, -0.18), 0.15, false],
	]:
		var root: Vector3 = shard[0]
		var way: Vector3 = shard[1]
		s.spar(root - way * 0.15, root + way, shard[2], float(shard[2]) * 0.8, 0.34, shard[3])
