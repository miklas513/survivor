extends Node

const FOLDER := "res://assets/drawn/"
const LARGEST_TEXTURE := 2048
const ENEMY_SCENES := "res://scenes/enemies/"
const BOSS_SCENES := "res://scenes/bosses/"
const LEAST_WALK_FRAMES := 4
const LEAST_HEIGHT_SHARE := 0.6
const WIDEST_CREATURE := 8.0
const BOSS_CLIPS: Array[String] = ["blow", "charge", "cast"]
const HERO_CLIPS: Array[String] = ["stand", "walk", "swing", "dash", "back_stand", "back_walk"]

var _failures: Array[String] = []
var _checked := 0


func _ready() -> void:
	for group in DirAccess.get_directories_at(FOLDER):
		for file in DirAccess.get_files_at(FOLDER + group):
			if file.ends_with(".res"):
				_check_mesh(FOLDER + group + "/" + file)
	for folder: String in [ENEMY_SCENES, BOSS_SCENES]:
		for file in DirAccess.get_files_at(folder):
			if file.ends_with(".tscn"):
				_check_creature(folder + file, folder == BOSS_SCENES)
	for hero in CharacterCatalog.new().get_definitions():
		_expect(hero.model.has_meta(HeroOutfit.DRAWN), "%s is drawn" % hero.id)
		_check_clips(hero.model, HERO_CLIPS, hero.id)
	_expect(_checked > 0, "drawn pictures were found")
	_finish()


func _check_mesh(path: String) -> void:
	var mesh := load(path) as ArrayMesh
	_checked += 1
	_expect(
		maxf(mesh.custom_aabb.size.length(), mesh.get_aabb().size.length()) > 0.1,
		"%s knows its size" % path
	)
	for surface in mesh.get_surface_count():
		var look := mesh.surface_get_material(surface) as ShaderMaterial
		_expect(look != null, "%s has a material" % path)
		if look == null or look.shader.resource_path.ends_with("drawn_shadow.gdshader"):
			continue
		var picture := look.get_shader_parameter(&"picture") as Texture2D
		_expect(picture != null, "%s has a picture" % path)
		if picture != null:
			_expect(
				maxi(picture.get_width(), picture.get_height()) <= LARGEST_TEXTURE,
				"%s is small" % path
			)


func _check_creature(scene_path: String, is_boss: bool) -> void:
	var creature := (load(scene_path) as PackedScene).instantiate()
	var body := creature.get_node_or_null("Body") as MeshInstance3D
	if body != null:
		_expect(body.mesh.has_meta(HeroOutfit.DRAWN), "%s is drawn" % scene_path)
		var clips: Array[String] = ["walk"]
		_check_clips(body.mesh, clips, scene_path)
		if is_boss:
			_check_clips(body.mesh, BOSS_CLIPS, scene_path)
		_expect(
			body.transform.basis.is_equal_approx(Basis.IDENTITY), "%s is not scaled" % scene_path
		)
		_check_size(creature, body, scene_path)
	creature.free()


func _check_clips(mesh: Mesh, clips: Array[String], subject: String) -> void:
	var look := mesh.surface_get_material(0) as ShaderMaterial
	var cells: Vector2i = look.get_shader_parameter(&"cells")
	for clip in clips:
		var place: Variant = look.get_shader_parameter("swing_clip" if clip == "swing" else clip)
		var is_there: bool = place is Vector2i and place.y > 0
		_expect(is_there, "%s has the clip %s" % [subject, clip])
		if is_there:
			_expect(place.x + place.y <= cells.x * cells.y, "%s: %s is inside" % [subject, clip])
			_expect(clip != "walk" or place.y >= LEAST_WALK_FRAMES, "%s walks" % subject)


func _check_size(creature: Node, body: MeshInstance3D, scene_path: String) -> void:
	var node := creature.find_children("*", "CollisionShape3D", true, false)[0] as CollisionShape3D
	var capsule := node.shape as CapsuleShape3D
	var room := (body.mesh as ArrayMesh).custom_aabb
	_expect(room.size.x < WIDEST_CREATURE, "%s is not huge" % scene_path)
	if capsule != null:
		_expect(room.size.x >= capsule.radius * 2.0, "%s fills its width" % scene_path)
		_expect(
			room.size.y >= capsule.height * LEAST_HEIGHT_SHARE, "%s fills its height" % scene_path
		)


func _expect(condition: bool, description: String) -> void:
	if not condition:
		_failures.append(description)


func _finish() -> void:
	if _failures.is_empty():
		print("TEST_DRAWN OK")
	else:
		push_error("TEST_DRAWN FAILED: " + ", ".join(_failures))
