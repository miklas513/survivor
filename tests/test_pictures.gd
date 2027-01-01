extends Node

const SUBJECT_PATTERN := "res://tools/pictures/subjects/%s.gdshader"
const ICON_PATTERN := "res://assets/icons/%s.webp"
const FILTER_SETTING := "rendering/textures/canvas_textures/default_texture_filter"
const LINEAR_WITH_MIPMAPS := 2
const LARGE := Vector2i(256, 256)
const MIDDLE := Vector2i(192, 192)
const SMALL := Vector2i(128, 128)
const SOLID_ALPHA := 0.9
const EMPTY_ALPHA := 0.1
const SMALLEST_SOLID_SHARE := 0.12
const LARGEST_SOLID_SHARE := 0.8
const LARGEST_BLURRED_SHARE := 0.06
const SMALLEST_REACH := 0.85
const SMALLEST_BRIGHTNESS := 0.2
const SMALLEST_BRIGHTNESS_RANGE := 0.4
const PERCENTILE := 0.05

var _owners: Array[Dictionary] = [
	{"directory": "res://data/characters", "type": CharacterDefinition, "count": 7, "size": LARGE},
	{"directory": "res://data/pets", "type": PetDefinition, "count": 4, "size": LARGE},
	{
		"directory": "res://data/equipment/slots",
		"type": EquipmentSlotDefinition,
		"count": 6,
		"size": LARGE
	},
	{
		"directory": "res://data/equipment/uniques",
		"type": UniqueItemDefinition,
		"count": 8,
		"size": LARGE
	},
	{"directory": "res://data/upgrades", "type": UpgradeDefinition, "count": 24, "size": MIDDLE},
	{
		"directory": "res://data/ultra_weapons",
		"type": UltraWeaponDefinition,
		"count": 12,
		"size": MIDDLE
	},
	{"directory": "res://data/maps", "type": MapDefinition, "count": 10, "size": MIDDLE},
]
var _shared: Array[Dictionary] = [
	{"directory": "res://data/haven", "type": PermanentUpgradeDefinition, "count": 12},
	{"directory": "res://data/shrines", "type": ShrineDefinition, "count": 5},
	{"directory": "res://data/goals", "type": GoalDefinition, "count": 6},
	{"directory": "res://data/materials", "type": CraftingMaterialDefinition, "count": 6},
	{"directory": "res://data/city", "type": CityBuildingDefinition, "count": 6},
	{"directory": "res://data/troops", "type": TroopDefinition, "count": 2},
	{"directory": "res://data/turrets", "type": TurretDefinition, "count": 3},
	{"directory": "res://data/runes", "type": RuneDefinition, "count": 18},
]
var _single: Array[String] = ["unknown", "heart", "skull", "dash", "coin", "goals/goal_badge"]
var _failures: Array[String] = []
var _seen: Dictionary[Texture2D, bool] = {}


func _ready() -> void:
	_expect(
		ProjectSettings.get_setting(FILTER_SETTING) == LINEAR_WITH_MIPMAPS,
		"2D pictures are drawn with their mipmaps"
	)
	for owners in _owners:
		for definition in _load_all(owners):
			var picture: Texture2D = definition.get("icon")
			var id := String(definition.get("id"))
			_expect(not _seen.has(picture), "%s has a picture of its own" % id)
			_check_picture(id, picture, owners["size"])
	for owners in _shared:
		for definition in _load_all(owners):
			_check_shared(definition.resource_path, definition.get("icon"))
	for name in _single:
		_check_shared(name, load(ICON_PATTERN % name))

	if _failures.is_empty():
		print("TEST_PICTURES OK")
	else:
		push_error("TEST_PICTURES FAILED: " + ", ".join(_failures))
	get_tree().quit(0 if _failures.is_empty() else 1)


func _load_all(owners: Dictionary) -> Array[Resource]:
	var definitions := ResourceDirectory.load_of_type(owners["directory"], owners["type"])
	_expect(definitions.size() == owners["count"], "%s is complete" % owners["directory"])
	return definitions


func _check_shared(id: String, picture: Texture2D) -> void:
	if not _seen.has(picture):
		var is_small := picture != null and picture.get_width() < MIDDLE.x
		_check_picture(id, picture, SMALL if is_small else MIDDLE)


func _check_picture(id: String, picture: Texture2D, size: Vector2i) -> void:
	_expect(picture != null, "%s has a picture" % id)
	if picture == null:
		return
	_seen[picture] = true
	_expect(
		ResourceLoader.exists(SUBJECT_PATTERN % picture.resource_path.get_file().get_basename()),
		"%s can be baked again" % id
	)
	var image := picture.get_image()
	_expect(image.get_size() == size, "%s has the agreed size" % id)
	_expect(image.has_mipmaps(), "%s has mipmaps" % id)
	image.clear_mipmaps()
	image.convert(Image.FORMAT_RGBA8)
	_check_silhouette(id, image)
	_check_contrast(id, image)


func _check_silhouette(id: String, image: Image) -> void:
	var solid := 0
	var blurred := 0
	for y in image.get_height():
		for x in image.get_width():
			var alpha := image.get_pixel(x, y).a
			if alpha >= SOLID_ALPHA:
				solid += 1
			elif alpha > EMPTY_ALPHA:
				blurred += 1
	var pixels := float(image.get_width() * image.get_height())
	var share := solid / pixels
	_expect(
		share >= SMALLEST_SOLID_SHARE and share <= LARGEST_SOLID_SHARE,
		"%s has a usable silhouette (%.2f solid)" % [id, share]
	)
	_expect(
		blurred / pixels <= LARGEST_BLURRED_SHARE,
		"%s has a sharp outline (%.3f blurred)" % [id, blurred / pixels]
	)
	var used := image.get_used_rect().size
	var reach := maxi(used.x, used.y) / float(image.get_width())
	_expect(reach >= SMALLEST_REACH, "%s fills its frame (%.2f)" % [id, reach])


func _check_contrast(id: String, image: Image) -> void:
	var levels := PackedFloat32Array()
	var sum := 0.0
	for y in image.get_height():
		for x in image.get_width():
			var color := image.get_pixel(x, y)
			if color.a >= SOLID_ALPHA:
				levels.append(color.get_luminance())
				sum += color.get_luminance()
	if levels.is_empty():
		return
	levels.sort()
	var average := sum / levels.size()
	var darkest := levels[int(levels.size() * PERCENTILE)]
	var brightest := levels[int(levels.size() * (1.0 - PERCENTILE))]
	_expect(average >= SMALLEST_BRIGHTNESS, "%s stands out on dark (%.2f)" % [id, average])
	_expect(
		brightest - darkest >= SMALLEST_BRIGHTNESS_RANGE,
		"%s has light and shadow (%.2f)" % [id, brightest - darkest]
	)


func _expect(condition: bool, message: String) -> void:
	if not condition:
		_failures.append(message)
