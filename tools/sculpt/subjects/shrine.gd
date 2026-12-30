extends RefCounted

const Sculpture := preload("res://tools/sculpt/sculpture.gd")
const Surface := Sculpture.Surface
const SIDES := Sculpture.SIDES
const STONE := Color(0.40, 0.385, 0.37)
const PALE_STONE := Color(0.52, 0.49, 0.43)
const DARK_STONE := Color(0.24, 0.235, 0.24)
const BRONZE := Color(0.66, 0.45, 0.18)
const IRON := Color(0.29, 0.27, 0.26)
const WAX := Color(0.80, 0.72, 0.54)
const HOLLOW := Color(0.02, 0.018, 0.018)
const CANDLE_FLAME := Color(1.0, 0.70, 0.28)
const SLABS := 10
const MOURNERS := 4
const CLAWS := 4
const ALTAR_TOP := 1.20
const CANDLES: Array[Vector3] = [Vector3(0.56, 0.24, 0.30), Vector3(0.44, 0.24, 0.46), Vector3(-0.50, 0.24, 0.40), Vector3(-0.32, 0.24, -0.56), Vector3(0.36, 0.24, -0.54)]


func build(s: Sculpture) -> void:
	s.cell = 0.020
	s.triangles = 1900
	s.texture_size = 512
	_add_steps(s)
	_add_altar(s)
	_add_claws(s)
	for mourner in MOURNERS:
		_add_mourner(s, TAU * (mourner + 0.5) / MOURNERS, mourner)
	for candle in CANDLES.size():
		_add_candle(s, CANDLES[candle], 0.12 + 0.06 * (candle % 3))


func get_shader() -> String:
	return "scenery_sculpted"


func get_look() -> Dictionary:
	return {"brightness": 1.45, "rim_strength": 0.8, "rim_color": Color(0.80, 0.80, 0.84), "eye_glow": 2.4}


func _add_steps(s: Sculpture) -> void:
	s.paint(Surface.STONE, DARK_STONE, 0.3)
	s.egg(Vector3.ZERO, Vector3(1.05, 0.15, 1.05))
	for slab in SLABS:
		var angle := TAU * slab / SLABS
		var out := Vector3(sin(angle), 0.0, cos(angle))
		s.paint(Surface.STONE, STONE.darkened(0.10 * (slab % 3)), 0.32)
		s.boulder(out * (1.02 + 0.03 * sin(slab * 3.1)) + Vector3.UP * 0.065, Vector3(0.60, 0.15 + 0.03 * sin(slab * 2.0), 0.46), Vector3(3.0 * sin(slab * 2.2), rad_to_deg(angle), 3.0 * cos(slab * 1.4)))
	for slab in 7:
		var angle := TAU * slab / 7.0 + 0.2
		var out := Vector3(sin(angle), 0.0, cos(angle))
		s.paint(Surface.STONE, PALE_STONE.darkened(0.08 * (slab % 3)), 0.32)
		s.boulder(out * 0.52 + Vector3.UP * 0.19, Vector3(0.54, 0.15, 0.52), Vector3(2.0 * sin(slab * 1.2), rad_to_deg(angle), 2.0 * cos(slab * 2.4)))


func _add_altar(s: Sculpture) -> void:
	s.paint(Surface.STONE, STONE, 0.3)
	s.block(Vector3(0.0, 0.66, 0.0), Vector3(0.52, 0.84, 0.52), Vector3.ZERO, 0.80, 0.02)
	s.paint(Surface.STONE, PALE_STONE, 0.3)
	s.boulder(Vector3(0.0, 0.32, 0.0), Vector3(0.68, 0.20, 0.68), Vector3(0.0, 3.0, 0.0))
	s.boulder(Vector3(0.0, ALTAR_TOP - 0.07, 0.0), Vector3(0.70, 0.17, 0.70), Vector3(0.0, -4.0, 0.0))
	s.paint(Surface.METAL, BRONZE)
	for band: float in [0.46, 0.98]:
		s.block(Vector3(0.0, band, 0.0), Vector3(0.52, 0.055, 0.52), Vector3.ZERO, 0.98, 0.008)
	for face in 4:
		var turn := Basis(Vector3.UP, TAU * face / 4.0)
		s.place(Transform3D(turn, turn * Vector3(0.0, 0.74, 0.235)))
		s.paint(Surface.BONE, PALE_STONE)
		s.egg(Vector3(0.0, 0.03, 0.0), Vector3(0.115, 0.125, 0.085))
		s.egg(Vector3(0.0, -0.09, 0.02), Vector3(0.070, 0.070, 0.060))
		s.paint(Surface.VOID, HOLLOW)
		s.carve(func() -> void:
			for side in SIDES:
				s.egg(Vector3(0.045 * side, 0.015, 0.085), Vector3(0.032, 0.034, 0.045))
		)
	s.reset_place()


func _add_claws(s: Sculpture) -> void:
	s.paint(Surface.METAL, IRON)
	s.hoop(Vector3(0.0, ALTAR_TOP + 0.03, 0.0), Vector2(0.24, 0.24), 0.045)
	for claw in CLAWS:
		var angle := TAU * claw / CLAWS
		var out := Vector3(sin(angle), 0.0, cos(angle))
		s.path([out * 0.22 + Vector3.UP * ALTAR_TOP, out * 0.40 + Vector3.UP * 1.50, out * 0.36 + Vector3.UP * 1.80, out * 0.17 + Vector3.UP * 2.02], [0.052, 0.046, 0.036, 0.005])
		s.limb(out * 0.40 + Vector3.UP * 1.50, out * 0.53 + Vector3.UP * 1.60, 0.030, 0.004)


func _add_mourner(s: Sculpture, angle: float, number: int) -> void:
	var out := Vector3(sin(angle), 0.0, cos(angle))
	s.place(Transform3D(Basis(Vector3.UP, angle), out * 0.90 + Vector3.UP * 0.10))
	s.paint(Surface.STONE, STONE.lerp(PALE_STONE, 0.25 * number), 0.3)
	s.melt(0.03)
	s.limb(Vector3(0.0, 0.02, 0.0), Vector3(0.0, 0.62, -0.02), 0.200, 0.125, 0.85)
	s.egg(Vector3(0.0, 0.66, -0.01), Vector3(0.170, 0.095, 0.120))
	if number != 2:
		s.egg(Vector3(0.0, 0.84, 0.05), Vector3(0.105, 0.135, 0.120), Vector3(18.0, 0.0, 0.0))
	s.melt(0.008)
	for side in SIDES:
		s.limb(Vector3(0.150 * side, 0.60, 0.02), Vector3(0.030 * side, 0.44, 0.165), 0.055, 0.042)
	s.melt(0.0)
	if number != 2:
		s.paint(Surface.VOID, HOLLOW)
		s.carve(func() -> void:
			s.egg(Vector3(0.0, 0.815, 0.165), Vector3(0.062, 0.088, 0.085), Vector3(18.0, 0.0, 0.0))
		)
	s.paint(Surface.STONE, DARK_STONE, 0.3)
	for fold in 3:
		var place := 0.085 * (fold - 1)
		s.limb(Vector3(place * 1.5, 0.02, 0.165 - absf(place) * 0.5), Vector3(place * 0.7, 0.40, 0.125), 0.022, 0.010)
	s.reset_place()


func _add_candle(s: Sculpture, place: Vector3, tall: float) -> void:
	s.paint(Surface.BONE, WAX, 0.4)
	s.limb(place, place + Vector3.UP * tall, 0.052, 0.038)
	s.paint(Surface.GLOW, CANDLE_FLAME)
	s.limb(place + Vector3.UP * (tall + 0.05), place + Vector3.UP * (tall + 0.14), 0.024, 0.004)
