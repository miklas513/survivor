extends RefCounted

const Sculpture := preload("res://tools/sculpt/sculpture.gd")
const Surface := Sculpture.Surface
const SIDES := Sculpture.SIDES
const GAP := 3.0
const HEIGHT_ABOVE_MUD := 4.0
const STEEL := Color(0.80, 0.86, 0.92)
const DARK_STEEL := Color(0.44, 0.47, 0.52)
const BRASS := Color(0.78, 0.55, 0.24)
const LEATHER := Color(0.34, 0.20, 0.12)
const WOOD := Color(0.42, 0.28, 0.17)
const BONE := Color(0.88, 0.86, 0.72)
const HOLLOW := Color(0.02, 0.06, 0.04)
const FIRE := Color(1.0, 0.50, 0.12)
const HOT := Color(1.0, 0.86, 0.45)
const ARCANE := Color(0.68, 0.34, 1.0)
const PALE_ARCANE := Color(0.90, 0.76, 1.0)
const ICE := Color(0.55, 0.86, 1.0)
const RUNE := Color(0.35, 0.85, 1.0)
const LEAF := Color(0.26, 0.50, 0.18)
const SPIRIT := Color(0.66, 1.0, 0.36)
const SOUL := Color(0.30, 0.98, 0.56)
const BLOOD := Color(0.92, 0.10, 0.12)
const ROCK := Color(0.40, 0.30, 0.27)

var groups: Array[Dictionary] = []

var _s: Sculpture


func build(sculpture: Sculpture) -> void:
	_s = sculpture
	_s.cell = 0.02
	_s.texture_size = 512
	_start(&"orbit_blade", 260)
	_add_orbit_blade()
	_start(&"dagger", 160)
	_add_dagger()
	_start(&"axe", 260)
	_add_axe()
	_start(&"fireball", 300)
	_add_fireball()
	_start(&"magic_bolt", 150)
	_add_magic_bolt()
	_start(&"ice_shard", 130)
	_add_ice_shard()
	_start(&"nature_orb", 320)
	_add_nature_orb()
	_start(&"soul_skull", 340)
	_add_soul_skull()
	_start(&"meteor", 340)
	_add_meteor()
	_start(&"xp_crystal", 70)
	_add_xp_crystal()
	_start(&"health_orb", 260)
	_add_health_orb()


static func get_place(index: int) -> Vector3:
	return Vector3((index % 4) * GAP, HEIGHT_ABOVE_MUD + (index / 4) * GAP, 0.0)


func _start(slot: StringName, triangles: int) -> void:
	_s.group = groups.size()
	_s.melt(0.0)
	_s.place(Transform3D(Basis.IDENTITY, get_place(groups.size())))
	groups.append({"slot": slot, "role": Color.WHITE, "triangles": triangles})


func _add_orbit_blade() -> void:
	_s.paint(Surface.METAL, STEEL)
	_s.blade(Vector3(0, 0, -0.26), Vector3(0, 0, 0.70), 0.27, 0.10, Vector3.UP, 0.42)
	_s.paint(Surface.GLOW, RUNE)
	_s.block(Vector3(0, 0, 0.10), Vector3(0.035, 0.50, 0.108), Vector3(90, 0, 0), 0.7, 0.004)
	_s.paint(Surface.METAL, BRASS)
	_s.melt(0.02)
	_s.limb(Vector3(-0.05, 0, -0.29), Vector3(0.05, 0, -0.29), 0.065, 0.065)
	for side in SIDES:
		_s.path([Vector3(0.05 * side, 0, -0.29), Vector3(0.19 * side, 0, -0.28), Vector3(0.24 * side, 0, -0.19)], [0.052, 0.042, 0.024])
	_s.melt(0.0)
	_s.egg(Vector3(0, 0, -0.68), Vector3(0.072, 0.072, 0.072))
	_s.paint(Surface.LEATHER, LEATHER)
	_s.limb(Vector3(0, 0, -0.33), Vector3(0, 0, -0.63), 0.045, 0.048)


func _add_dagger() -> void:
	_s.paint(Surface.METAL, STEEL)
	_s.blade(Vector3(0, 0, 0.06), Vector3(0, 0, -0.60), 0.17, 0.08, Vector3.UP, 0.75)
	_s.paint(Surface.METAL, BRASS)
	_s.limb(Vector3(-0.15, 0, 0.08), Vector3(0.15, 0, 0.08), 0.036, 0.036)
	_s.egg(Vector3(0, 0, 0.37), Vector3(0.05, 0.05, 0.05))
	_s.paint(Surface.LEATHER, LEATHER)
	_s.limb(Vector3(0, 0, 0.1), Vector3(0, 0, 0.34), 0.038, 0.042)


func _add_axe() -> void:
	_s.paint(Surface.BARK, WOOD, 0.4)
	_s.limb(Vector3(0, 0, -0.45), Vector3(0, 0, 0.64), 0.045, 0.05)
	_s.paint(Surface.LEATHER, LEATHER)
	_s.limb(Vector3(0, 0, 0.35), Vector3(0, 0, 0.60), 0.060, 0.062)
	_s.paint(Surface.METAL, DARK_STEEL)
	_s.block(Vector3(0, 0, -0.32), Vector3(0.17, 0.15, 0.22), Vector3.ZERO, 1.0, 0.02)
	for side in SIDES:
		_s.paint(Surface.METAL, DARK_STEEL)
		_s.block(Vector3(0.23 * side, 0, -0.32), Vector3(0.07, 0.34, 0.24), Vector3(0, 0, -90 * side), 1.7, 0.01)
		_s.paint(Surface.METAL, STEEL)
		_s.path([Vector3(0.36 * side, 0, -0.61), Vector3(0.45 * side, 0, -0.42), Vector3(0.45 * side, 0, -0.22), Vector3(0.36 * side, 0, -0.03)], [0.012, 0.065, 0.065, 0.012], 0.45, Vector3.UP)


func _add_fireball() -> void:
	_s.melt(0.06)
	_s.paint(Surface.FLAME, HOT)
	_s.egg(Vector3(0, 0, -0.08), Vector3(0.24, 0.23, 0.25))
	_s.paint(Surface.FLAME, FIRE)
	for tongue in 6:
		var angle := TAU * tongue / 6.0
		var out := Vector3(cos(angle), sin(angle), 0.0)
		var side := Vector3(-out.y, out.x, 0.0)
		var tail := 0.52 + 0.20 * (tongue % 2)
		_s.path([out * 0.15 + Vector3(0, 0, 0.02), out * 0.21 + side * 0.05 + Vector3(0, 0, 0.26), out * 0.12 + side * 0.10 + Vector3(0, 0, tail)], [0.13, 0.085, 0.012])
	_s.limb(Vector3(0, 0, 0.1), Vector3(0, 0, 0.78), 0.17, 0.015)


func _add_magic_bolt() -> void:
	_s.paint(Surface.CRYSTAL, PALE_ARCANE)
	_s.blade(Vector3(0, 0, 0.0), Vector3(0, 0, -0.42), 0.27, 0.27, Vector3.UP, 1.0)
	_s.paint(Surface.CRYSTAL, ARCANE)
	_s.blade(Vector3(0, 0, -0.02), Vector3(0, 0, 0.78), 0.25, 0.25, Vector3.UP, 1.0)
	for side in SIDES:
		_s.blade(Vector3(0.09 * side, 0, 0.0), Vector3(0.16 * side, 0, 0.44), 0.11, 0.09, Vector3.UP, 1.0)


func _add_ice_shard() -> void:
	_s.paint(Surface.CRYSTAL, Color(0.86, 0.96, 1.0))
	_s.blade(Vector3(0, 0, 0.0), Vector3(0, 0, -0.64), 0.27, 0.24, Vector3.UP, 0.9)
	_s.paint(Surface.CRYSTAL, ICE)
	_s.blade(Vector3(0, 0, -0.02), Vector3(0, 0, 0.36), 0.26, 0.24, Vector3.UP, 1.0)
	for side in SIDES:
		_s.blade(Vector3(0.07 * side, 0, 0.18), Vector3(0.20 * side, 0, -0.18), 0.13, 0.12, Vector3.UP, 1.0)


func _add_nature_orb() -> void:
	_s.paint(Surface.GLOW, SPIRIT)
	_s.egg(Vector3.ZERO, Vector3(0.24, 0.24, 0.24))
	_s.paint(Surface.BARK, WOOD, 0.6)
	_s.melt(0.02)
	for turn in 3:
		var tilt := Vector3(0, 60 * turn, 62)
		_s.hoop(Vector3.ZERO, Vector2(0.27, 0.27), 0.035, tilt)
	_s.paint(Surface.MOSS, LEAF)
	for leaf in 6:
		var angle := TAU * leaf / 6.0
		var out := Vector3(cos(angle), sin(angle), 0.0)
		var side := Vector3(-out.y, out.x, 0.0)
		_s.limb(out * 0.27, out * 0.42 + side * 0.14, 0.09, 0.015, 0.4, Vector3.BACK)


func _add_soul_skull() -> void:
	_s.paint(Surface.BONE, BONE)
	_s.melt(0.04)
	_s.egg(Vector3(0, 0.06, -0.06), Vector3(0.22, 0.20, 0.24))
	_s.block(Vector3(0, -0.08, -0.17), Vector3(0.22, 0.14, 0.16), Vector3.ZERO, 1.2, 0.03)
	_s.melt(0.01)
	_s.block(Vector3(0, -0.20, -0.14), Vector3(0.18, 0.07, 0.17), Vector3(-12, 0, 0), 1.1, 0.02)
	_s.paint(Surface.VOID, HOLLOW)
	_s.carve(func() -> void:
		for side in SIDES:
			_s.egg(Vector3(0.09 * side, 0.04, -0.27), Vector3(0.062, 0.058, 0.09))
		_s.egg(Vector3(0, -0.06, -0.27), Vector3(0.03, 0.04, 0.05))
	)
	_s.melt(0.0)
	_s.paint(Surface.GLOW, SOUL)
	for side in SIDES:
		_s.egg(Vector3(0.09 * side, 0.04, -0.235), Vector3(0.032, 0.03, 0.03))
	_s.paint(Surface.FLAME, SOUL)
	_s.melt(0.05)
	for tongue in 5:
		var across := (tongue - 2) * 0.085
		_s.path([Vector3(across, 0.12, 0.08), Vector3(across * 1.5, 0.18, 0.36), Vector3(across * 1.1, 0.13, 0.66 - absf(across))], [0.11, 0.07, 0.012])


func _add_meteor() -> void:
	_s.paint(Surface.STONE, ROCK, 1.4)
	_s.melt(0.08)
	_s.block(Vector3.ZERO, Vector3(0.95, 0.85, 0.95), Vector3(20, 30, 10), 0.8, 0.2)
	_s.block(Vector3(0.12, 0.1, -0.1), Vector3(0.8, 0.8, 0.7), Vector3(-25, 60, 30), 0.8, 0.15)
	_s.paint(Surface.FLAME, FIRE)
	_s.egg(Vector3(0.02, -0.08, 0.02), Vector3(0.52, 0.45, 0.52))
	for tongue in 5:
		var angle := TAU * tongue / 5.0
		var out := Vector3(cos(angle), 0, sin(angle)) * 0.32
		_s.path([out, out * 1.1 + Vector3(0.12, 0.6, -0.12), out * 0.6 + Vector3(0.32, 1.15 + 0.15 * (tongue % 2), -0.32)], [0.24, 0.14, 0.02])


func _add_xp_crystal() -> void:
	_s.paint(Surface.CRYSTAL, Color.WHITE)
	_s.blade(Vector3(0, -0.06, 0), Vector3(0, 0.42, 0), 0.38, 0.30, Vector3.BACK, 0.75)
	_s.blade(Vector3(0, -0.05, 0), Vector3(0, -0.40, 0), 0.38, 0.30, Vector3.BACK, 1.0)
	_s.blade(Vector3(0.09, -0.24, 0.05), Vector3(0.22, 0.16, 0.12), 0.14, 0.12, Vector3.BACK, 0.8)


func _add_health_orb() -> void:
	_s.paint(Surface.CRYSTAL, BLOOD)
	_s.melt(0.05)
	for side in SIDES:
		_s.limb(Vector3(0.115 * side, 0.12, 0), Vector3(0, -0.17, 0), 0.155, 0.045, 0.8)
	_s.melt(0.0)
	_s.paint(Surface.METAL, BRASS)
	for side in SIDES:
		_s.path([Vector3(0, 0.12, 0.02), Vector3(0.14 * side, 0.29, 0), Vector3(0.28 * side, 0.15, 0), Vector3(0.18 * side, -0.05, 0), Vector3(0, -0.24, 0)], [0.022, 0.024, 0.024, 0.024, 0.028])
	_s.limb(Vector3(0, -0.22, 0), Vector3(0, -0.31, 0), 0.03, 0.008)
