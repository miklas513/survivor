extends RefCounted

const StoneBuilder := preload("res://tools/models/stone_builder.gd")
const Cell := StoneBuilder.Cell
const FOOT := 0.52
const SHAFT := Vector2(0.92, 0.66)
const SHAFT_HEIGHT := 2.42
const LEAN := Vector3(2.0, 0.0, -3.5)
const SCRIPT_TURNS := 4
const GOLD_SHADE := Color(1.25, 1.15, 0.95)


func build(builder: StoneBuilder) -> void:
	builder.add_block(Vector3(0.0, 0.15, 0.0), Vector3(1.52, 0.34, 1.52), Vector3(0.0, 4.0, 1.0), 0.72, 0.07)
	builder.add_block(Vector3(0.02, 0.42, 0.0), Vector3(1.18, 0.26, 1.18), Vector3(0.0, -3.0, -1.0), 0.88, 0.06)
	var lean := Basis.from_euler(LEAN * PI / 180.0)
	var foot := Vector3(0.02, FOOT, 0.0)
	builder.add_block(foot + lean * Vector3.UP * SHAFT_HEIGHT * 0.5, Vector3(SHAFT.x, SHAFT_HEIGHT, SHAFT.x), LEAN, 0.95, 0.035, SHAFT.y / SHAFT.x)
	for side in SCRIPT_TURNS:
		_add_script(builder, foot, lean, lean * Basis(Vector3.UP, TAU * side / SCRIPT_TURNS))
	_add_tip(builder, foot + lean * Vector3.UP * SHAFT_HEIGHT, lean)
	for stone: Array in [[Vector3(0.80, 0.12, 0.42), 0.36, 24.0], [Vector3(-0.66, 0.10, 0.74), 0.28, 60.0], [Vector3(0.52, 0.09, -0.80), 0.25, 10.0]]:
		var wide: float = stone[1]
		builder.add_block(stone[0], Vector3(wide, wide * 0.7, wide * 0.85), Vector3(14.0, stone[2], -9.0), 0.9, 0.05, 0.85)


func _add_script(builder: StoneBuilder, foot: Vector3, lean: Basis, turn: Basis) -> void:
	var corners: Array[Vector3] = []
	for corner: Vector2 in [Vector2(-1.0, 0.05), Vector2(1.0, 0.05), Vector2(1.0, 0.93), Vector2(-1.0, 0.93)]:
		var half := lerpf(SHAFT.x, SHAFT.y, corner.y) * 0.5
		var out := turn * Vector3(corner.x * half * 0.80, 0.0, half + 0.010)
		corners.append(foot + lean * Vector3.UP * SHAFT_HEIGHT * corner.y + out)
	builder.add_card(Cell.BANNER, corners)


func _add_tip(builder: StoneBuilder, top: Vector3, lean: Basis) -> void:
	var peak := top + lean * Vector3(0.03, 0.50, 0.02)
	for side in SCRIPT_TURNS:
		var turn := lean * Basis(Vector3.UP, TAU * side / SCRIPT_TURNS)
		var half := SHAFT.y * 0.5 - 0.01
		var left := top + turn * Vector3(-half, -0.02, half)
		var right := top + turn * Vector3(half, -0.02, half)
		builder.add_card(Cell.WAX, [left, right, peak + turn * Vector3(0.015, 0.0, 0.0), peak - turn * Vector3(0.015, 0.0, 0.0)], GOLD_SHADE)
