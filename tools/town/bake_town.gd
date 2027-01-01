extends "res://tools/town/town_studio.gd"

const TownKit := preload("res://tools/town/town_kit.gd")
const TownScene := preload("res://tools/town/town_scene.gd")
const LIGHT_SHADER := preload("res://tools/town/town_light.gdshader")
const LIGHT_DENSITY := 0.75

var _kit: TownKit


func _ready() -> void:
	_set_up()
	_kit = TownScene.new().build()
	_view.add_child(_kit)
	_describe_chimneys()
	if "picture" in OS.get_cmdline_user_args():
		(await _draw()).save_webp(OUTPUT + "town.webp", true, PICTURE_QUALITY)
	elif "masks" in OS.get_cmdline_user_args():
		await _bake_masks()
	else:
		await _bake_layers()
	get_tree().quit()


func _bake_layers() -> void:
	var lit := await _draw()
	lit.save_webp(OUTPUT + "town.webp", true, PICTURE_QUALITY)
	for lamp in _kit.flickering_lights:
		lamp.visible = false
	_kit.set_shader_value("flicker_level", 0.0)
	var unlit := await _draw()
	var light := await _compose(
		LIGHT_SHADER, LIGHT_DENSITY, {"lit": _texture(lit), "unlit": _texture(unlit)}
	)
	light.convert(Image.FORMAT_RGB8)
	light.save_webp(OUTPUT + "town_light.webp", true, PICTURE_QUALITY)
	await _bake_masks()


func _bake_masks() -> void:
	_show_plain_values()
	_kit.set_shader_value("bake_pass", PLACE_PASS)
	var places := _texture(await _draw())
	var marks := TownScene.PLACES.merged(TownScene.MARKED_HOUSES)
	for place: String in marks:
		var values := {
			"places": places,
			"place": marks[place]["id"],
			"pixel": Vector2.ONE / (PICTURE_SIZE * MASK_DENSITY)
		}
		var mask := await _compose(MASK_SHADER, MASK_DENSITY, values)
		mask.convert(Image.FORMAT_RGB8)
		var area := _find_used_area(mask)
		mask.get_region(area).save_png(OUTPUT + "place_%s.png" % place)
		print("PLACE %s %s" % [place, Rect2(Vector2(area.position) / MASK_DENSITY, Vector2(area.size) / MASK_DENSITY)])


func _describe_chimneys() -> void:
	for chimney in _kit.chimneys:
		var point := _find_point(chimney)
		print("CHIMNEY %d %d" % [point.x, point.y])
