extends RefCounted

const Sculpture := preload("res://tools/sculpt/sculpture.gd")
const Surface := Sculpture.Surface
const SIDES := Sculpture.SIDES
const ROCK := Color(0.44, 0.345, 0.255)
const DARK_ROCK := Color(0.31, 0.245, 0.185)
const TOP := Color(0.45, 0.37, 0.28)
const TIMBER := Color(0.42, 0.28, 0.16)
const IRON := Color(0.26, 0.24, 0.23)
const LAMP := Color(1.0, 0.62, 0.20)
const LAYERS := 5
const LUMPS := 7
const LAMP_PLACE := Vector3(0.62, 1.42, 1.32)


func build(s: Sculpture) -> void:
	s.cell = 0.034
	s.triangles = 1250
	s.texture_size = 512
	for layer in LAYERS:
		var wide := 1.36 - 0.10 * layer + 0.10 * sin(layer * 2.6)
		s.paint(Surface.STONE, [DARK_ROCK, ROCK][layer % 2], 0.35)
		s.melt(0.09)
		for lump in LUMPS:
			var angle := TAU * lump / LUMPS + layer * 0.45
			var out := Vector3(cos(angle), 0.0, sin(angle)) * wide * 0.62
			var tall := 0.50 + 0.10 * sin(lump * 1.7 + layer)
			s.block(out + Vector3.UP * (0.20 + 0.44 * layer), Vector3(0.86, tall, 0.86), Vector3(24.0 * sin(lump * 2.3 + layer), lump * 47.0 + layer * 31.0, 20.0 * cos(lump * 1.9 + layer)), 0.78, 0.09)
	s.paint(Surface.STONE, TOP, 0.35)
	s.block(Vector3(0.05, 2.18, 0.0), Vector3(1.30, 0.34, 1.20), Vector3(4.0, 24.0, -3.0), 0.72, 0.07)
	s.block(Vector3(-0.40, 2.32, 0.22), Vector3(0.66, 0.34, 0.60), Vector3(8.0, 60.0, 5.0), 0.65, 0.06)
	s.melt(0.0)
	_add_props(s)
	_add_lamp(s)


func _add_props(s: Sculpture) -> void:
	s.paint(Surface.BARK, TIMBER, 0.9)
	for side in SIDES:
		s.limb(Vector3(0.98 * side, 0.0, 1.22), Vector3(0.88 * side, 1.92, 1.05), 0.105, 0.095)
	s.limb(Vector3(-1.22, 1.86, 1.08), Vector3(1.24, 1.93, 1.06), 0.110, 0.100)
	s.limb(Vector3(-0.92, 1.30, 1.14), Vector3(-0.42, 1.84, 1.10), 0.062, 0.062)
	s.paint(Surface.METAL, IRON)
	for side in SIDES:
		s.hoop(Vector3(0.90 * side, 1.66, 1.07), Vector2(0.125, 0.125), 0.036)


func _add_lamp(s: Sculpture) -> void:
	s.paint(Surface.METAL, IRON)
	s.limb(LAMP_PLACE + Vector3(0.0, 0.42, -0.18), LAMP_PLACE + Vector3.UP * 0.20, 0.032, 0.032)
	s.limb(LAMP_PLACE + Vector3.UP * 0.13, LAMP_PLACE + Vector3.UP * 0.25, 0.135, 0.040)
	s.limb(LAMP_PLACE - Vector3.UP * 0.18, LAMP_PLACE - Vector3.UP * 0.13, 0.115, 0.120)
	for bar in 4:
		var way := Vector3(cos(TAU * bar / 4.0 + 0.5), 0.0, sin(TAU * bar / 4.0 + 0.5)) * 0.105
		s.limb(LAMP_PLACE + way - Vector3.UP * 0.15, LAMP_PLACE + way + Vector3.UP * 0.15, 0.026, 0.026)
	s.paint(Surface.GLOW, LAMP)
	s.egg(LAMP_PLACE, Vector3(0.070, 0.115, 0.070))


func get_shader() -> String:
	return "scenery_sculpted"


func get_look() -> Dictionary:
	return {"brightness": 1.35, "eye_glow": 1.8}
