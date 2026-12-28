extends RefCounted
class_name HeroOutfit

const SHARED_ARRAYS: Array[int] = [
	Mesh.ARRAY_VERTEX, Mesh.ARRAY_NORMAL, Mesh.ARRAY_TEX_UV, Mesh.ARRAY_TEX_UV2
]
const GEM_LIGHTENING := 0.25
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
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, merged)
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
	merged[Mesh.ARRAY_COLOR].append_array(_paint(part[Mesh.ARRAY_COLOR], item))
	for index: int in part[Mesh.ARRAY_INDEX]:
		merged[Mesh.ARRAY_INDEX].append(first_vertex + index)


func _paint(roles: PackedColorArray, item: EquipmentItem) -> PackedColorArray:
	var rarity := _catalog.get_rarity(item.rarity)
	var accent := _catalog.get_accent_color(item)
	var plate := accent * rarity.brightness
	var gem := accent.lightened(GEM_LIGHTENING)
	var colors := PackedColorArray()
	for role in roles:
		var is_trim := role.g
		var is_gem := role.b
		var color := plate.lerp(rarity.color, is_trim).lerp(gem, is_gem) * role.r
		color.a = 1.0 - maxf(is_gem * GEM_GLOW, is_trim * rarity.glow)
		colors.append(color)
	return colors
