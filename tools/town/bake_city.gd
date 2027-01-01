extends "res://tools/town/town_studio.gd"

const TownKit := preload("res://tools/town/town_kit.gd")
const CityScene := preload("res://tools/town/city_scene.gd")
const PATCH_SHADER := preload("res://tools/town/city_patch.gdshader")
const MARGIN := 2

var _scene := CityScene.new()
var _land: TownKit


func _ready() -> void:
	_set_up()
	_canvas.transparent_bg = true
	_land = _scene.build_land()
	_view.add_child(_land)
	var arguments := OS.get_cmdline_user_args()
	if "overview" in arguments:
		await _draw_overview(arguments)
	else:
		await _bake(arguments)
	get_tree().quit()


func _draw_overview(arguments: PackedStringArray) -> void:
	for look in CityScene.LAST_LOOK + 1:
		if str(look) not in arguments:
			continue
		var kits: Array[TownKit] = []
		for id: String in CityScene.PLOTS:
			kits.append(_scene.build_plot(id, look))
			_view.add_child(kits[-1])
		(await _draw()).save_webp(OUTPUT + "city_%d.webp" % look, true, PICTURE_QUALITY)
		for kit in kits:
			kit.free()


func _bake(arguments: PackedStringArray) -> void:
	var empty := await _draw()
	empty.save_webp(OUTPUT + "city.webp", true, PICTURE_QUALITY)
	var patches: Array[Dictionary] = []
	for id: String in CityScene.PLOTS:
		for look in CityScene.LAST_LOOK + 1:
			if "%s_%d" % [id, look] not in arguments:
				continue
			var kit := _scene.build_plot(id, look)
			_view.add_child(kit)
			await _cut_out(await _draw(), empty, "%s_%d" % [id, look])
			patches.append({"name": "%s_%d" % [id, look], "kit": kit})
			kit.visible = false
			for chimney in kit.chimneys:
				var point := _find_point(chimney)
				print("SMOKE %s_%d %d %d" % [id, look, point.x, point.y])
	await _bake_masks(patches)


func _cut_out(built: Image, empty: Image, patch_name: String) -> void:
	var values := {
		"built": _texture(built),
		"empty": _texture(empty),
		"pixel": Vector2.ONE / Vector2(built.get_size())
	}
	var patch := await _compose(PATCH_SHADER, _density, values)
	var area := patch.get_used_rect().grow(MARGIN).intersection(Rect2i(Vector2i.ZERO, patch.get_size()))
	patch.get_region(area).save_webp(OUTPUT + patch_name + ".webp", true, PICTURE_QUALITY)
	print("PATCH %s %s" % [patch_name, _scale_down(area, _density)])


func _bake_masks(patches: Array[Dictionary]) -> void:
	_show_plain_values()
	_land.set_shader_value("bake_pass", PLACE_PASS)
	for patch in patches:
		var kit: TownKit = patch["kit"]
		kit.visible = true
		kit.set_shader_value("bake_pass", PLACE_PASS)
		var values := {
			"places": _texture(await _draw()),
			"place": 1,
			"pixel": Vector2.ONE / (PICTURE_SIZE * MASK_DENSITY)
		}
		var mask := await _compose(MASK_SHADER, MASK_DENSITY, values)
		kit.visible = false
		mask.convert(Image.FORMAT_RGB8)
		var area := _find_used_area(mask)
		mask.get_region(area).save_png(OUTPUT + "mask_%s.png" % patch["name"])
		print("MASK %s %s" % [patch["name"], _scale_down(area, MASK_DENSITY)])


func _scale_down(area: Rect2i, density: float) -> Rect2:
	return Rect2(Vector2(area.position) / density, Vector2(area.size) / density)
