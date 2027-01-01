extends RefCounted

const StoneBuilder := preload("res://tools/models/stone_builder.gd")
const Cell := StoneBuilder.Cell
const SIDES: Array[float] = [-1.0, 1.0]
const TOWER_X := 4.3
const TOWER_HEIGHT := 5.4
const TOWER_WIDTH := 2.7
const ARCH_WIDTH := 5.9
const ARCH_FOOT := 3.3
const FLAME := Color(1.0, 0.50, 0.16, 0.0)

var _random := RandomNumberGenerator.new()


func build(builder: StoneBuilder) -> void:
	_random.seed = 61
	for side in SIDES:
		_add_tower(builder, TOWER_X * side)
	_add_arch(builder)


func _shade() -> float:
	return _random.randf_range(0.82, 1.10)


func _add_tower(builder: StoneBuilder, x: float) -> void:
	builder.add_block(Vector3(x, 0.35, 0.0), Vector3(TOWER_WIDTH + 0.5, 0.7, TOWER_WIDTH + 0.5), Vector3.ZERO, 0.85, 0.12)
	for storey in 3:
		var tall := (TOWER_HEIGHT - 0.6) / 3.0
		var wide := TOWER_WIDTH - 0.06 * storey
		builder.add_block(Vector3(x, 0.6 + tall * (storey + 0.5), 0.0), Vector3(wide, tall + 0.02, wide), Vector3.ZERO, _shade(), 0.05)
	builder.add_block(Vector3(x, TOWER_HEIGHT + 0.12, 0.0), Vector3(TOWER_WIDTH + 0.5, 0.34, TOWER_WIDTH + 0.5), Vector3.ZERO, 1.08, 0.06)
	for corner_x: float in [-1.0, 0.0, 1.0]:
		for corner_z: float in [-1.0, 0.0, 1.0]:
			if corner_x == 0.0 and corner_z == 0.0:
				continue
			var place := Vector3(x + corner_x * 1.25, TOWER_HEIGHT + 0.62, corner_z * 1.25)
			builder.add_block(place, Vector3(0.66, 0.72, 0.66), Vector3(0.0, _random.randf_range(-4.0, 4.0), 0.0), _shade(), 0.07)
	_add_face(builder, x)


func _add_face(builder: StoneBuilder, x: float) -> void:
	var front := TOWER_WIDTH * 0.5
	var top := Vector3(x, 4.9, front + 0.16)
	builder.add_rod(Cell.IRON, top + Vector3(-0.72, 0.03, 0.0), top + Vector3(0.72, 0.03, 0.0), 0.04, 0.04)
	builder.add_cloth(top, Vector3(0.60, 0.0, 0.0), Vector3.BACK, 2.5, 5)
	var root := Vector3(x - signf(x) * 1.05, 1.75, front + 0.06)
	var head := root + Vector3(0.0, 0.28, 0.24)
	builder.add_rod(Cell.IRON, root, head, 0.03, 0.045)
	builder.add_rod(Cell.IRON, head, head + Vector3.UP * 0.14, 0.08, 0.14)
	builder.add_rod(Cell.WAX, head + Vector3.UP * 0.12, head + Vector3.UP * 0.60, 0.12, 0.008, FLAME)


func _add_arch(builder: StoneBuilder) -> void:
	builder.add_block(Vector3(0.0, 4.15, -0.15), Vector3(ARCH_WIDTH, 1.5, 1.9), Vector3.ZERO, 0.95, 0.05)
	builder.add_block(Vector3(0.0, 4.98, -0.15), Vector3(ARCH_WIDTH, 0.24, 2.2), Vector3.ZERO, 1.10, 0.05)
	for stone in 9:
		var angle := PI * (stone + 0.5) / 9.0
		var place := Vector3(cos(angle) * 2.75, ARCH_FOOT - 0.55 + sin(angle) * 0.85, 0.86)
		builder.add_block(place, Vector3(0.62, 0.66, 0.34), Vector3(0.0, 0.0, rad_to_deg(angle) - 90.0), _shade() * 1.08, 0.05)
	for merlon in 5:
		builder.add_block(Vector3((merlon - 2) * 1.15, 5.40, 0.55), Vector3(0.66, 0.64, 0.5), Vector3.ZERO, _shade(), 0.07)
	for side in SIDES:
		builder.add_block(Vector3(2.78 * side, 1.5, 0.70), Vector3(0.44, 3.0, 0.5), Vector3.ZERO, 1.0, 0.04)
