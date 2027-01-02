extends SceneTree

const FOLDER := "res://assets/drawn/"
const MATERIALS := "res://assets/materials/drawn_%s.gdshader"
const GROUPS: Array[String] = ["creatures", "props", "shots", "flats", "covers", "blocks"]
const GEAR_SLOTS: Array[String] = ["boots", "chest", "amulet", "gloves", "helmet", "weapon"]
const CAMERA_TILT := 0.6428
const STRIP_BELOW_FEET := 0.0
const CHUNK_SIZE := 10.0


func _init() -> void:
	var wishes := OS.get_cmdline_user_args()
	for group in GROUPS:
		if not DirAccess.dir_exists_absolute(FOLDER + group):
			continue
		for file in DirAccess.get_files_at(FOLDER + group):
			var id := file.get_basename()
			if file.ends_with(".json") and (wishes.is_empty() or "all" in wishes or id in wishes):
				_build(group, id)
	quit()


func _build(group: String, id: String) -> void:
	var path := FOLDER + group + "/" + id
	var plan: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(path + ".json"))
	match String(plan.kind):
		"creature":
			_build_creature(path, plan)
		"prop":
			_build_prop(path, plan)
		"shot":
			_build_shot(path, plan)
		"scrap":
			_build_scrap(path, plan)
		"flat":
			_build_flat(path, plan)
		"cover":
			_build_cover(path, plan)
		"block":
			_build_block(path, plan)
	print("built ", group, "/", id)


func _build_creature(path: String, plan: Dictionary) -> void:
	var mesh := ArrayMesh.new()
	var layers: Dictionary = plan.layers
	_add_picture(mesh, "body", layers.body, _create_creature_look(plan, layers.body, 0))
	if layers.has("hat"):
		var look := _create_creature_look(plan, layers.hat, 1)
		look.set_shader_parameter(&"is_hat", true)
		_add_picture(mesh, "hat", layers.hat, look)
	_add_shadow(mesh, plan.shadow)
	_set_bounds(mesh, layers.values())
	_save(mesh, path)
	if not GEAR_SLOTS.any(func(slot: String) -> bool: return layers.has(slot)):
		return
	var gear := ArrayMesh.new()
	for index in GEAR_SLOTS.size():
		var slot := GEAR_SLOTS[index]
		if layers.has(slot):
			var look := _create_creature_look(plan, layers[slot], index + 2)
			look.set_shader_parameter(&"is_gear", true)
			_add_picture(gear, slot, layers[slot], look)
	_set_bounds(gear, layers.values())
	_save(gear, path + "_gear")


func _create_creature_look(plan: Dictionary, part: Dictionary, layer: int) -> ShaderMaterial:
	var look := _create_look("creature", part)
	look.set_shader_parameter(&"layer", float(layer))
	look.set_shader_parameter(&"facing", -1.0 if plan.get("faces", "right") == "left" else 1.0)
	var clips: Dictionary = plan.clips
	for clip: String in clips:
		var uniform_name := "swing_clip" if clip == "swing" else clip
		look.set_shader_parameter(uniform_name, Vector2i(clips[clip][0], clips[clip][1]))
	return look


func _build_prop(path: String, plan: Dictionary) -> void:
	var mesh := ArrayMesh.new()
	var look := _create_look("prop", plan.layers.body)
	look.set_shader_parameter(&"variants", int(plan.variants))
	look.set_shader_parameter(&"frames", int(plan.frames))
	look.set_shader_parameter(&"speed", float(plan.fps))
	look.set_shader_parameter(&"sway", float(plan.sway))
	look.set_shader_parameter(&"can_mirror", bool(plan.mirror))
	_add_picture(mesh, "body", plan.layers.body, look)
	if plan.shadow != null:
		_add_shadow(mesh, plan.shadow)
	_set_bounds(mesh, [plan.layers.body])
	_save(mesh, path)


func _build_shot(path: String, plan: Dictionary) -> void:
	var mesh := ArrayMesh.new()
	var look := _create_look("shot", plan.layers.body)
	look.set_shader_parameter(&"frames", int(plan.frames))
	look.set_shader_parameter(&"speed", float(plan.fps))
	look.set_shader_parameter(&"turns", bool(plan.turns))
	look.set_shader_parameter(&"spin", float(plan.spin))
	look.set_shader_parameter(&"glow", float(plan.glow))
	look.set_shader_parameter(&"layer", float(plan.get("layer", 3.0)))
	look.set_shader_parameter(&"is_scattered", bool(plan.get("scattered", false)))
	look.set_shader_parameter(&"is_flock", bool(plan.get("flock", false)))
	_add_picture(mesh, "body", plan.layers.body, look)
	_set_bounds(mesh, [plan.layers.body])
	_save(mesh, path)


func _build_scrap(path: String, plan: Dictionary) -> void:
	var mesh := ArrayMesh.new()
	var look := _create_look("scrap", plan.layers.body)
	look.set_shader_parameter(&"frames", int(plan.frames))
	_add_picture(mesh, "body", plan.layers.body, look)
	_set_bounds(mesh, [plan.layers.body])
	_save(mesh, path)


func _build_flat(path: String, plan: Dictionary) -> void:
	var mesh := ArrayMesh.new()
	var look := _create_look("flat", plan.layers.body)
	look.set_shader_parameter(&"frames", int(plan.frames))
	look.set_shader_parameter(&"speed", float(plan.fps))
	_add_picture(mesh, "body", plan.layers.body, look)
	_set_bounds(mesh, [plan.layers.body])
	_save(mesh, path)


func _create_look(kind: String, part: Dictionary) -> ShaderMaterial:
	var look := ShaderMaterial.new()
	look.shader = load(MATERIALS % kind)
	look.set_shader_parameter(&"picture", load(FOLDER + String(part.texture) + ".webp"))
	look.set_shader_parameter(&"cells", Vector2i(part.cols, part.rows))
	return look


func _add_picture(mesh: ArrayMesh, title: String, part: Dictionary, look: Material) -> void:
	var tool := _start_tool()
	var rect := Rect2(part.rect[0], part.rect[1], part.rect[2], part.rect[3])
	var foot := clampf(STRIP_BELOW_FEET, rect.position.y, rect.end.y)
	var feet_share := (rect.end.y - foot) / rect.size.y
	if foot < rect.end.y:
		_add_quad(tool, Rect2(rect.position.x, foot, rect.size.x, rect.end.y - foot), Rect2(0, 0, 1, feet_share))
	if foot > rect.position.y:
		_add_quad(
			tool,
			Rect2(rect.position.x, rect.position.y, rect.size.x, foot - rect.position.y),
			Rect2(0, feet_share, 1, 1.0 - feet_share)
		)
	_commit(mesh, tool, title, look)


func _add_shadow(mesh: ArrayMesh, size: Array) -> void:
	var tool := _start_tool()
	var half := Vector2(size[0], size[1]) * 0.5
	_add_quad(tool, Rect2(-half, half * 2.0), Rect2(0, 0, 1, 1))
	_commit(mesh, tool, "shadow", load("res://assets/materials/drawn_shadow.tres"))


func _start_tool() -> SurfaceTool:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	tool.set_custom_format(0, SurfaceTool.CUSTOM_RGBA8_UNORM)
	return tool


func _add_quad(
	tool: SurfaceTool, place: Rect2, uv: Rect2, root := Vector3.ZERO, color := Color.WHITE
) -> void:
	var corners: Array[Vector2] = [Vector2(0, 0), Vector2(0, 1), Vector2(1, 1), Vector2(1, 0)]
	for index: int in [0, 1, 2, 0, 2, 3]:
		var corner := corners[index]
		tool.set_color(color)
		tool.set_custom(0, Color.WHITE)
		tool.set_uv(uv.position + Vector2(corner.x, 1.0 - corner.y) * uv.size)
		tool.set_uv2(place.position + corner * place.size)
		tool.add_vertex(root)


func _commit(mesh: ArrayMesh, tool: SurfaceTool, title: String, look: Material) -> void:
	tool.index()
	tool.commit(mesh)
	var surface := mesh.get_surface_count() - 1
	mesh.surface_set_name(surface, title)
	mesh.surface_set_material(surface, look)


func _set_bounds(mesh: ArrayMesh, parts: Array) -> void:
	var side := 0.1
	var top := 0.1
	for part: Dictionary in parts:
		side = maxf(side, maxf(absf(part.rect[0]), absf(part.rect[0] + part.rect[2])))
		top = maxf(top, (part.rect[1] + part.rect[3]) / CAMERA_TILT)
	mesh.custom_aabb = AABB(Vector3(-side, 0.0, -side), Vector3(side * 2.0, top, side * 2.0))


func _build_cover(path: String, plan: Dictionary) -> void:
	var random := RandomNumberGenerator.new()
	random.seed = int(plan.seed)
	var look := ShaderMaterial.new()
	look.shader = load(MATERIALS % "cover")
	look.render_priority = -1
	look.set_shader_parameter(&"picture", load(path + ".webp"))
	for chunk in int(plan.chunks):
		var tool := _start_tool()
		for item: Dictionary in plan.items:
			for piece in int(item.count):
				_scatter(tool, item, random)
		var mesh := ArrayMesh.new()
		_commit(mesh, tool, "cover", look)
		mesh.custom_aabb = AABB(Vector3(-6, 0, -6), Vector3(12, 1.2, 12))
		_save(mesh, "%s_%d" % [path, chunk + 1])


func _scatter(tool: SurfaceTool, item: Dictionary, random: RandomNumberGenerator) -> void:
	var reach := CHUNK_SIZE * 0.5 - 0.3
	var middle := Vector3(random.randf_range(-reach, reach), 0.0, random.randf_range(-reach, reach))
	for member in int(item.group):
		var root := middle
		if member > 0:
			root += Vector3(random.randf_range(-0.9, 0.9), 0.0, random.randf_range(-0.7, 0.7))
		var size := random.randf_range(0.85, 1.15)
		var side := -1.0 if random.randf() > 0.5 else 1.0
		var rect := Rect2(item.rect[0], item.rect[1], item.rect[2], item.rect[3])
		var place := Rect2(rect.position * size, rect.size * size)
		var uv := Rect2(item.uv[0], item.uv[1], item.uv[2], item.uv[3])
		if side < 0.0:
			place.position.x = -place.end.x
			uv = Rect2(uv.end.x, uv.position.y, -uv.size.x, uv.size.y)
		_add_quad(tool, place, uv, root, Color.RED if item.flat else Color.BLACK)


func _build_block(path: String, plan: Dictionary) -> void:
	var size := Vector3(plan.size[0], plan.size[1], plan.size[2])
	var over := float(plan.over)
	var half := size * 0.5
	var top := size.y + over
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var right := Vector3.RIGHT * half.x
	var front := Vector3.BACK * half.z
	var up := Vector3.UP * top
	_add_face(tool, [front - right, front + right, front + right + up, front - right + up], plan.uv.front, Vector3.BACK)
	_add_face(tool, [right - front, -right - front, up - right - front, up + right - front], plan.uv.back, Vector3.FORWARD)
	_add_face(tool, [right + front, right - front, right - front + up, right + front + up], plan.uv.end, Vector3.RIGHT)
	_add_face(tool, [-right - front, front - right, front - right + up, up - right - front], plan.uv.end, Vector3.LEFT)
	var lid := Vector3.UP * size.y
	_add_face(tool, [lid + front - right, lid + front + right, lid + right - front, lid - right - front], plan.uv.top, Vector3.UP)
	tool.index()
	var mesh := tool.commit()
	var look := ShaderMaterial.new()
	look.shader = load(MATERIALS % "block")
	look.set_shader_parameter(&"picture", load(path + ".webp"))
	mesh.surface_set_material(0, look)
	_save(mesh, path)


func _add_face(tool: SurfaceTool, corners: Array[Vector3], uv: Array, normal: Vector3) -> void:
	var spots: Array[Vector2] = [
		Vector2(uv[0], uv[1] + uv[3]), Vector2(uv[0] + uv[2], uv[1] + uv[3]), Vector2(uv[0] + uv[2], uv[1]), Vector2(uv[0], uv[1])
	]
	for index: int in [0, 2, 1, 0, 3, 2]:
		tool.set_normal(normal)
		tool.set_uv(spots[index])
		tool.add_vertex(corners[index])


func _save(mesh: ArrayMesh, path: String) -> void:
	mesh.set_meta(&"drawn", true)
	var target := path + ".res"
	if ResourceLoader.exists(target):
		mesh.take_over_path(target)
	var problem := ResourceSaver.save(mesh, target, ResourceSaver.FLAG_COMPRESS)
	if problem != OK:
		push_error("build_drawn: cannot save %s" % target)
