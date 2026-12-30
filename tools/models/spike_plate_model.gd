extends RefCounted

const StoneBuilder := preload("res://tools/models/stone_builder.gd")
const Cell := StoneBuilder.Cell
const GRATE := 3.1
const FRAME := 0.33
const STONES := 4
const STONE_HEIGHT := 0.13
const GRATE_COLOR := Color(1.15, 1.10, 1.05)

var _random := RandomNumberGenerator.new()


func build(builder: StoneBuilder) -> void:
	_random.seed = 77
	builder.add_flat_card(Cell.CARPET, Vector3(0.0, 0.055, 0.0), Vector2.ONE * (GRATE + 0.06), 0.0, GRATE_COLOR)
	var reach := GRATE * 0.5 + FRAME * 0.5
	var length := (GRATE + FRAME) / STONES
	for side in 4:
		var turn := Basis(Vector3.UP, TAU * side / 4.0)
		for stone in STONES:
			var along := (stone + 0.5) * length - (GRATE + FRAME) * 0.5 - FRAME * 0.5 + FRAME * 0.5
			var place := turn * Vector3(along, STONE_HEIGHT * 0.45, reach)
			var tilt := Vector3(_random.randf_range(-2.0, 2.0), 90.0 * side + _random.randf_range(-1.5, 1.5), _random.randf_range(-2.0, 2.0))
			builder.add_block(place, Vector3(length - 0.03, STONE_HEIGHT, FRAME + 0.04), tilt, _random.randf_range(1.05, 1.35), 0.03, 0.97)
		builder.add_block(turn * Vector3(reach, STONE_HEIGHT * 0.6, reach), Vector3(0.40, STONE_HEIGHT * 1.5, 0.40), Vector3(0.0, 90.0 * side, 0.0), 1.25, 0.04, 0.92)
