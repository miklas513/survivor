extends RefCounted
class_name HeroOutfit

const SHARED_ARRAYS: Array[int] = [
	Mesh.ARRAY_VERTEX, Mesh.ARRAY_NORMAL, Mesh.ARRAY_TEX_UV, Mesh.ARRAY_TEX_UV2
]
const CUSTOM_FORMAT := Mesh.ARRAY_FORMAT_CUSTOM_MASK << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT
const STEEL := Color(0.74, 0.76, 0.80)
const COVERS_HEAD := &"covers_head"
const HELMET := &"helmet"
const STEEL_SHARE := 0.93
const TRIM_STEEL_SHARE := 0.35
const TRIM_DARKENING := 0.32
const GEM_DARKENING := 0.12
const GEM_GLOW := 0.4

var _catalog: EquipmentCatalog


func _init(catalog: EquipmentCatalog) -> void:
	_catalog = catalog


func create_mesh(gear: Mesh, worn: Dictionary[StringName, EquipmentItem]) -> ArrayMesh:
	var merged := _create_empty_arrays()
	for surface in gear.get_surface_count():
		var item: EquipmentItem = worn.get(StringName(gear.surface_get_name(surface)))
		if item != null:
			_append(merged, gear.surface_get_arrays(surface), item)
	var mesh := ArrayMesh.new()
	if not merged[Mesh.ARRAY_VERTEX].is_empty():
		mesh.add_surface_from_arrays(
			Mesh.PRIMITIVE_TRIANGLES, merged, [], {}, gear.surface_get_format(0) & CUSTOM_FORMAT
		)
		mesh.surface_set_material(0, gear.surface_get_material(0))
	if worn.has(HELMET):
		mesh.set_meta(COVERS_HEAD, true)
	return mesh


func _create_empty_arrays() -> Array:
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = PackedVector3Array()
	arrays[Mesh.ARRAY_NORMAL] = PackedVector3Array()
	arrays[Mesh.ARRAY_COLOR] = PackedColorArray()
	arrays[Mesh.ARRAY_TEX_UV] = PackedVector2Array()
	arrays[Mesh.ARRAY_TEX_UV2] = PackedVector2Array()
	arrays[Mesh.ARRAY_INDEX] = PackedInt32Array()
	return arrays


func _append(merged: Array, part: Array, item: EquipmentItem) -> void:
	var first_vertex: int = merged[Mesh.ARRAY_VERTEX].size()
	for kind in SHARED_ARRAYS:
		merged[kind].append_array(part[kind])
	if part[Mesh.ARRAY_CUSTOM0] != null:
		if merged[Mesh.ARRAY_CUSTOM0] == null:
			merged[Mesh.ARRAY_CUSTOM0] = PackedByteArray()
		merged[Mesh.ARRAY_CUSTOM0].append_array(part[Mesh.ARRAY_CUSTOM0])
	merged[Mesh.ARRAY_COLOR].append_array(_paint(part[Mesh.ARRAY_COLOR], item))
	for index: int in part[Mesh.ARRAY_INDEX]:
		merged[Mesh.ARRAY_INDEX].append(first_vertex + index)


func _paint(roles: PackedColorArray, item: EquipmentItem) -> PackedColorArray:
	var rarity := _catalog.get_rarity(item.rarity)
	var accent := _catalog.get_accent_color(item)
	var plate := accent.lerp(STEEL, STEEL_SHARE) * rarity.brightness
	var trim := rarity.color.lerp(STEEL, TRIM_STEEL_SHARE).darkened(TRIM_DARKENING)
	var gem := accent.darkened(GEM_DARKENING)
	var colors := PackedColorArray()
	for role in roles:
		var is_trim := role.g
		var is_gem := role.b
		var color := (
			plate.lerp(trim, is_trim).lerp(gem, is_gem)
			* role.r
		)
		color.a = 1.0 - maxf(is_gem * GEM_GLOW, is_trim * rarity.glow)
		colors.append(color if role.a > 0.5 else Color.WHITE)
	return colors
