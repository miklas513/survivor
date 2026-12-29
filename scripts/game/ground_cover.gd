extends Node3D

const COVER_GROUP := &"ground_cover"
const QUARTER_TURNS := 4

@export var chunk_meshes: Array[Mesh] = []
@export var material: Material
@export var area_size: float = 80.0
@export var chunk_size: float = 10.0
@export var layout_seed: int = 11
@export var accent: PackedScene
@export_range(0.0, 1.0) var accent_chance: float = 0.3


func _ready() -> void:
	if chunk_meshes.is_empty():
		push_error("GroundCover: %s has no chunk meshes" % get_path())
		return
	var random := RandomNumberGenerator.new()
	random.seed = layout_seed
	var chunks_per_side := roundi(area_size / chunk_size)
	for column in chunks_per_side:
		for row in chunks_per_side:
			var chunk := _create_chunk(random)
			chunk.position = _chunk_position(column, row)
			add_child(chunk)
	_add_accents()


func _add_accents() -> void:
	if accent == null:
		return
	var random := RandomNumberGenerator.new()
	random.seed = layout_seed
	var chunks_per_side := roundi(area_size / chunk_size)
	for column in chunks_per_side:
		for row in chunks_per_side:
			if random.randf() > accent_chance:
				continue
			var light := accent.instantiate() as Node3D
			light.position = _chunk_position(column, row)
			add_child(light)


func _create_chunk(random: RandomNumberGenerator) -> MeshInstance3D:
	var chunk := MeshInstance3D.new()
	chunk.mesh = chunk_meshes[random.randi_range(0, chunk_meshes.size() - 1)]
	chunk.material_override = material
	chunk.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	chunk.rotation.y = random.randi_range(0, QUARTER_TURNS - 1) * TAU / QUARTER_TURNS
	chunk.add_to_group(COVER_GROUP)
	return chunk


func _chunk_position(column: int, row: int) -> Vector3:
	var first_center := (chunk_size - area_size) * 0.5
	return Vector3(first_center + column * chunk_size, 0.0, first_center + row * chunk_size)
