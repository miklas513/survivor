extends RefCounted

const RADIUS := 1.5
const STONES := 9
const ROCK := Color(0.34, 0.27, 0.46)
const DARK_ROCK := Color(0.2, 0.15, 0.3)

var _glow: Color


func _init(glow: Color) -> void:
	_glow = glow


func build(builder: RefCounted) -> void:
	builder.add_blob(Vector3(0.0, 0.02, 0.0), Vector3(RADIUS, 0.05, RADIUS), DARK_ROCK, 16)
	for stone in STONES:
		var angle := TAU * stone / STONES
		var place := Vector3(cos(angle), 0.0, sin(angle)) * RADIUS
		var turn := Vector3(0.0, -rad_to_deg(angle), 0.0)
		var color := ROCK if stone % 2 == 0 else DARK_ROCK
		builder.add_tapered_box(place + Vector3.UP * 0.16, Vector3(0.42, 0.36, 0.75), 0.7, color, turn)
		if stone % 3 == 0:
			builder.add_gem(place + Vector3.UP * 0.75, 0.2, 0.9, builder.glowing(_glow), 5)
