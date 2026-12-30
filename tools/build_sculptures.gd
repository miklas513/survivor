extends SceneTree

const Sculpture := preload("res://tools/sculpt/sculpture.gd")
const SculptMesher := preload("res://tools/sculpt/sculpt_mesher.gd")
const SculptFiles := preload("res://tools/sculpt/sculpt_files.gd")
const DRESS_ONLY := "dress"
const StrikeWeights := preload("res://tools/sculpt/strike_weights.gd")


func _init() -> void:
	var subjects := OS.get_cmdline_user_args()
	if DRESS_ONLY in subjects:
		subjects.erase(DRESS_ONLY)
		for subject in subjects:
			_dress(subject)
	else:
		for subject in subjects:
			_build(subject)
	quit()


func _build(subject: String) -> void:
	var started := Time.get_ticks_msec()
	var sculpture := Sculpture.new()
	var recipe := SculptFiles.get_recipe(subject)
	recipe.build(sculpture)
	var mesher := SculptMesher.new()
	var has_groups := SculptFiles.is_gear(subject) or SculptFiles.is_sheet(subject)
	var mesh := mesher.create_gear(sculpture, recipe.groups) if has_groups else mesher.create_mesh(sculpture)
	_save(mesh, SculptFiles.get_mesh_path(subject))
	if SculptFiles.is_sheet(subject):
		_save_items(mesh, recipe)
	print("built %s: %d triangles, %s, %d ms" % [
		subject, _count_triangles(mesh), mesh.get_aabb(), Time.get_ticks_msec() - started
	])


func _save_items(sheet: ArrayMesh, recipe: RefCounted) -> void:
	for index in sheet.get_surface_count():
		var arrays := sheet.surface_get_arrays(index)
		var points: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		arrays[Mesh.ARRAY_VERTEX] = Transform3D(Basis.IDENTITY, -recipe.get_place(index)) * points
		arrays[Mesh.ARRAY_COLOR] = null
		var item := ArrayMesh.new()
		item.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays, [], {}, SculptMesher.HALF_CUSTOM)
		_save(item, SculptFiles.get_mesh_path(sheet.surface_get_name(index)))


func _dress(subject: String) -> void:
	if SculptFiles.is_sheet(subject):
		return
	var mesh: ArrayMesh = load(SculptFiles.get_mesh_path(subject))
	var recipe := SculptFiles.get_recipe(subject)
	if recipe.has_method(SculptFiles.STRIKES_METHOD):
		mesh = StrikeWeights.apply(mesh, recipe)
	for surface in mesh.get_surface_count():
		mesh.surface_set_material(surface, SculptFiles.get_material(subject))
	_save(mesh, SculptFiles.get_mesh_path(subject))


func _count_triangles(mesh: ArrayMesh) -> int:
	var count := 0
	for surface in mesh.get_surface_count():
		count += mesh.surface_get_array_index_len(surface) / 3
	return count


func _save(mesh: ArrayMesh, path: String) -> void:
	var error := ResourceSaver.save(mesh, path, ResourceSaver.FLAG_COMPRESS)
	if error != OK:
		push_error("build_sculptures: cannot save %s, error %d" % [path, error])
