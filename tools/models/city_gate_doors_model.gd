extends RefCounted

const StoneBuilder := preload("res://tools/models/stone_builder.gd")
const Cell := StoneBuilder.Cell
const SIDES: Array[float] = [-1.0, 1.0]
const PLANKS := 10
const HALF_WIDTH := 2.55
const HEIGHT := 3.35
const BANDS: Array[float] = [0.55, 1.55, 2.6]

var _random := RandomNumberGenerator.new()


func build(builder: StoneBuilder) -> void:
	_random.seed = 17
	var step := HALF_WIDTH * 2.0 / PLANKS
	for plank in PLANKS:
		var x := -HALF_WIDTH + step * (plank + 0.5)
		var tone := Color.WHITE * _random.randf_range(0.72, 1.0)
		tone.a = 1.0
		builder.add_rod(Cell.BANNER, Vector3(x, 0.0, 0.0), Vector3(x, HEIGHT, 0.0), step * 0.70, step * 0.70, tone)
	for band in BANDS:
		for side in SIDES:
			var from := Vector3(0.12 * side, band, 0.34)
			builder.add_rod(Cell.IRON, from, from + Vector3(2.35 * side, 0.0, 0.0), 0.075, 0.075)
	for side in SIDES:
		builder.add_rod(Cell.IRON, Vector3(0.35 * side, 1.25, 0.42), Vector3(0.35 * side, 1.02, 0.44), 0.07, 0.07)
