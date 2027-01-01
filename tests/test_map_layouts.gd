extends Node3D

const TILE_SIZE := 80.0
const CELL_SIZE := 0.5
const CELLS := 160
const WIDEST_WALKER_RADIUS := 1.1
const START_ROOM := 3.5
const HAZARD_DISTANCE_AT_START := 6.0
const PLACEMENT_SAMPLES := 60
const EXPECTED_IDENTITY := {
	&"cursed_forest": ["thicket", "fallen_log"],
	&"resource_valley": ["timber", "stone_block", "ore_rock", "herb_patch", "crystal_vein"],
	&"forgotten_mine": ["mine_wall", "explosive_barrel"],
	&"frozen_lands": ["ice_lake", "ice_pillar"],
	&"inferno": ["lava_river", "stone_bridge"],
	&"poison_swamp": ["mud_pool", "spore_pod"],
	&"desert_tombs": ["ruin_wall", "spike_trap"],
	&"haunted_castle": ["castle_wall", "cracked_wall"],
	&"shadow_realm": ["rift_violet", "rift_cyan"],
	&"city_gate": ["boulder", "fallen_log"],
}
const DANGERS: Array[String] = ["toxic_pool", "spike_trap", "lava_river", "explosive_barrel"]

var _failures: Array[String] = []


func _ready() -> void:
	seed(4)
	for definition in MapCatalog.new().definitions:
		await _check_map(definition)
	if _failures.is_empty():
		print("TEST_MAP_LAYOUTS OK")
	else:
		push_error("TEST_MAP_LAYOUTS FAILED: " + ", ".join(_failures))


func _check_map(definition: MapDefinition) -> void:
	var hero := Node3D.new()
	add_child(hero)
	var terrain := (load(definition.scene_path) as PackedScene).instantiate() as Node3D
	terrain.set("focus", hero)
	add_child(terrain)
	_check_identity(definition.id, terrain)
	_check_start(definition.id, terrain)
	_check_reachable(definition.id, terrain)
	await get_tree().physics_frame
	await get_tree().physics_frame
	await _check_placement(definition.id, hero)
	terrain.free()
	hero.free()


func _check_identity(id: StringName, terrain: Node3D) -> void:
	for kind: String in EXPECTED_IDENTITY[id]:
		_expect(not _find_all(terrain, kind).is_empty(), "%s has %s" % [id, kind])


func _check_start(id: StringName, terrain: Node3D) -> void:
	for solid in _solid_shapes(terrain):
		var is_clear := _distance_to(solid, Vector3.ZERO) > START_ROOM
		_expect(is_clear, "%s: %s at the start" % [id, solid.get_path()])
	for kind in DANGERS:
		for danger in _find_all(terrain, kind):
			var distance := danger.position.length()
			_expect(distance > HAZARD_DISTANCE_AT_START, "%s: %s at the start" % [id, danger.name])


func _check_reachable(id: StringName, terrain: Node3D) -> void:
	var is_blocked := PackedByteArray()
	is_blocked.resize(CELLS * CELLS)
	for solid in _solid_shapes(terrain):
		_mark_blocked(solid, is_blocked)
	var free_cells := is_blocked.count(0)
	var reached := _count_reachable(is_blocked)
	_expect(reached == free_cells, "%s: %d cells cut off" % [id, free_cells - reached])
	_expect(free_cells > CELLS * CELLS / 2, "%s leaves room to move" % id)


func _mark_blocked(solid: CollisionShape3D, is_blocked: PackedByteArray) -> void:
	var center := solid.global_position
	var steps := ceili((_reach_of(solid) + WIDEST_WALKER_RADIUS) / CELL_SIZE)
	var middle := Vector2i(roundi(center.x / CELL_SIZE), roundi(center.z / CELL_SIZE))
	for column in range(middle.x - steps, middle.x + steps + 1):
		for row in range(middle.y - steps, middle.y + steps + 1):
			var place := Vector3(column * CELL_SIZE, 0.0, row * CELL_SIZE)
			if _distance_to(solid, place) < WIDEST_WALKER_RADIUS:
				is_blocked[_cell_index(column, row)] = 1


func _count_reachable(is_blocked: PackedByteArray) -> int:
	var seen := is_blocked.duplicate()
	var open: Array[Vector2i] = [Vector2i.ZERO]
	seen[0] = 1
	var reached := 0
	while not open.is_empty():
		var cell: Vector2i = open.pop_back()
		reached += 1
		for step: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			var next := cell + step
			var index := _cell_index(next.x, next.y)
			if seen[index] == 0:
				seen[index] = 1
				open.append(Vector2i(posmod(next.x, CELLS), posmod(next.y, CELLS)))
	return reached


func _cell_index(column: int, row: int) -> int:
	return posmod(column, CELLS) * CELLS + posmod(row, CELLS)


func _check_placement(id: StringName, hero: Node3D) -> void:
	for sample in PLACEMENT_SAMPLES:
		var spot := Vector3(randf_range(-20.0, 20.0), 0.0, randf_range(-20.0, 20.0))
		hero.position = spot
		var place := EventPlace.find_near(hero, 9.0, 22.0)
		var is_free := Obstacles.is_free(get_world_3d(), place)
		_expect(is_free, "%s: events are not placed inside something at %s" % [id, place])
	hero.position = Vector3.ZERO


func _solid_shapes(terrain: Node3D) -> Array[CollisionShape3D]:
	var shapes: Array[CollisionShape3D] = []
	for prop in terrain.get_node("Props").get_children():
		if prop.has_node("Solid"):
			shapes.append(prop.get_node("Solid/CollisionShape3D"))
	return shapes


func _find_all(terrain: Node3D, kind: String) -> Array[Node3D]:
	var found: Array[Node3D] = []
	for container in ["Props", "Hazards", "Decor"]:
		if terrain.has_node(container):
			for node in terrain.get_node(container).get_children():
				if node.scene_file_path.get_file().get_basename() == kind:
					found.append(node)
	return found


func _reach_of(solid: CollisionShape3D) -> float:
	var shape := solid.shape
	if shape is CylinderShape3D:
		return shape.radius * solid.global_basis.get_scale().x
	return Vector2(shape.size.x, shape.size.z).length() * 0.5


func _distance_to(solid: CollisionShape3D, place: Vector3) -> float:
	var offset := solid.global_position - place
	if solid.shape is CylinderShape3D:
		return Vector2(offset.x, offset.z).length() - _reach_of(solid)
	var inside := (solid.global_basis.inverse() * offset).abs()
	var half: Vector3 = solid.shape.size * 0.5
	return Vector2(maxf(0.0, inside.x - half.x), maxf(0.0, inside.z - half.z)).length()


func _expect(condition: bool, description: String) -> void:
	if not condition and description not in _failures:
		_failures.append(description)
