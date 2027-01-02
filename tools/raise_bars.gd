extends SceneTree


func _init() -> void:
	for folder: String in ["res://scenes/enemies/", "res://scenes/bosses/"]:
		for file in DirAccess.get_files_at(folder):
			if file.ends_with(".tscn"):
				_raise(folder + file)
	quit()


func _raise(path: String) -> void:
	var text := FileAccess.get_file_as_string(path)
	var found := RegEx.create_from_string('path="(res://assets/drawn/creatures/[a-z_]+\\.res)"').search(text)
	var bar := RegEx.create_from_string('(\\[node name="HealthBar"[^\\]]*\\]\\nposition = Vector3\\()[^)]*\\)')
	if found == null or bar.search(text) == null:
		return
	var top := (load(found.get_string(1)) as ArrayMesh).custom_aabb.end.y
	text = bar.sub(text, "${1}0, %.2f, 0)" % (top + 0.12))
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_string(text)
	print("raised ", path, " ", snappedf(top + 0.12, 0.01))
