extends SceneTree

const Sculpture := preload("res://tools/sculpt/sculpture.gd")
const SculptMesher := preload("res://tools/sculpt/sculpt_mesher.gd")
const SculptFiles := preload("res://tools/sculpt/sculpt_files.gd")
const DRESS_ONLY := "dress"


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
	var is_gear := SculptFiles.is_gear(subject)
	var mesh := mesher.create_gear(sculpture, recipe.groups) if is_gear else mesher.create_mesh(sculpture)
	_save(mesh, subject)
	print("built %s: %d triangles, %s, %d ms" % [
		subject, _count_triangles(mesh), mesh.get_aabb(), Time.get_ticks_msec() - started
	])


func _dress(subject: String) -> void:
	var mesh: ArrayMesh = load(SculptFiles.get_mesh_path(subject))
	for surface in mesh.get_surface_count():
		mesh.surface_set_material(surface, SculptFiles.get_material(subject))
	_save(mesh, subject)


func _count_triangles(mesh: ArrayMesh) -> int:
	var count := 0
	for surface in mesh.get_surface_count():
		count += mesh.surface_get_array_index_len(surface) / 3
	return count


func _save(mesh: ArrayMesh, subject: String) -> void:
	var path := SculptFiles.get_mesh_path(subject)
	var error := ResourceSaver.save(mesh, path, ResourceSaver.FLAG_COMPRESS)
	if error != OK:
		push_error("build_sculptures: cannot save %s, error %d" % [path, error])
