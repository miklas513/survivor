extends Node3D

const OUTPUT := "res://out/"
const MODEL_PATTERNS: Array[String] = [
	"res://assets/drawn/creatures/%s.res", "res://assets/models/%s.res"
]
const GEAR_PATTERNS: Array[String] = [
	"res://assets/drawn/creatures/%s_gear.res", "res://assets/models/gear/%s.res"
]
const SCENE_PATTERNS: Array[String] = [
	"res://scenes/enemies/%s.tscn", "res://scenes/bosses/%s.tscn", "res://scenes/game/%s.tscn",
	"res://scenes/hazards/%s.tscn"
]
const FLOOR_PATTERN := "res://assets/materials/%s.tres"
const DEFAULTS := {"file": "lineup", "turns": "20", "size": "1.0", "gap": "1.4", "floor": "forest_floor", "stride": "0.45", "swing": "-1", "stand": "0"}
const FIELD_OF_VIEW := 22.0

var _options := DEFAULTS.duplicate()
var _catalog := EquipmentCatalog.new()


func _ready() -> void:
	DirAccess.make_dir_absolute(OUTPUT)
	var subjects: Array[String] = []
	for wish in OS.get_cmdline_user_args():
		if "=" in wish:
			_options[wish.get_slice("=", 0)] = wish.get_slice("=", 1)
		else:
			subjects.append(wish)
	_add_light()
	_add_floor()
	var turns: PackedStringArray = String(_options.turns).split(",")
	var count := subjects.size() * turns.size()
	for place in count:
		var body := _create(subjects[place / turns.size()])
		body.position.x = (place - (count - 1) * 0.5) * float(_options.gap)
		body.rotation_degrees.y = float(turns[place % turns.size()])
		if body is CreatureBody:
			body._look_around()
	_add_camera(count)
	for frame in 5:
		await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(OUTPUT + _options.file + ".png")
	get_tree().quit()


func _create(subject: String) -> Node3D:
	var parts := subject.split(":")
	for pattern in SCENE_PATTERNS:
		if ResourceLoader.exists(pattern % parts[0]):
			return _create_from_scene(load(pattern % parts[0]))
	var body := CreatureBody.new()
	body.mesh = load(_find(MODEL_PATTERNS, parts[0]))
	add_child(body)
	if parts.size() > 2:
		_dress(body, parts)
	_pose(body)
	return body


func _find(patterns: Array[String], subject: String) -> String:
	for pattern in patterns:
		if ResourceLoader.exists(pattern % subject):
			return pattern % subject
	push_error("capture_lineup: unknown subject %s" % subject)
	return ""


func _create_from_scene(scene: PackedScene) -> Node3D:
	var subject := scene.instantiate() as Node3D
	subject.process_mode = Node.PROCESS_MODE_DISABLED
	add_child(subject)
	var body := subject.get_node_or_null("Body") as CreatureBody
	if body != null:
		_pose(body)
	return subject


func _dress(body: CreatureBody, parts: PackedStringArray) -> void:
	var worn: Dictionary[StringName, EquipmentItem] = {}
	for slot in _catalog.slots:
		var item := EquipmentItem.new()
		item.slot = slot.id
		item.set_id = StringName(parts[1])
		item.rarity = StringName(parts[2])
		worn[slot.id] = item
	body.wear(HeroOutfit.new(_catalog).create_mesh(load(_find(GEAR_PATTERNS, parts[0])), worn))


func _pose(body: CreatureBody) -> void:
	body._show_walk_phase(float(_options.stride))
	body._show(CreatureBody.SWING_PARAMETER, float(_options.swing))
	body._show(CreatureBody.STANDING_PARAMETER, float(_options.stand))


func _add_light() -> void:
	var world := WorldEnvironment.new()
	world.environment = Environment.new()
	world.environment.background_mode = Environment.BG_COLOR
	world.environment.background_color = Color(0.10, 0.12, 0.13)
	world.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	world.environment.ambient_light_color = Color(0.5, 0.6, 0.8)
	world.environment.ambient_light_energy = 0.62
	world.environment.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	add_child(world)
	var moon := DirectionalLight3D.new()
	moon.rotation_degrees = Vector3(-50.0, -32.0, 0.0)
	moon.light_color = Color(0.78, 0.87, 1.0)
	moon.light_energy = 1.85
	moon.shadow_enabled = true
	add_child(moon)
	RenderingServer.global_shader_parameter_set(&"hero_position", Vector3(0.0, 0.0, 0.5))


func _add_floor() -> void:
	var ground := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(60.0, 60.0)
	ground.mesh = plane
	ground.material_override = load(FLOOR_PATTERN % _options.floor)
	add_child(ground)


func _add_camera(count: int) -> void:
	var size := float(_options.size)
	var away := maxf(count * float(_options.gap) / 0.86, 5.2 * size)
	var target := Vector3(0.0, 0.95 * size, 0.0)
	var camera := Camera3D.new()
	camera.fov = FIELD_OF_VIEW
	add_child(camera)
	camera.look_at_from_position(target + Vector3(0.0, away * 0.32, away), target)
	camera.make_current()
