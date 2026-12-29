extends "res://tools/town/bake_menu_parts.gd"

const HudParts := preload("res://tools/town/hud_parts.gd")
const LIQUID := preload("res://tools/town/hud_liquid.gdshader")
const SHADE := preload("res://tools/town/hud_shade.gdshader")
const ATLAS_SIZE := Vector2i(512, 512)
const PLACES := {
	"ring": Vector2i(2, 2),
	"shade": Vector2i(262, 2),
	"disc": Vector2i(262, 262),
	"knob": Vector2i(400, 262),
	"panel": Vector2i(2, 262),
	"trough": Vector2i(2, 340),
	"level": Vector2i(2, 388),
	"pause": Vector2i(152, 262),
	"boss": Vector2i(2, 448),
	"blood": Vector2i(262, 400),
	"mana": Vector2i(262, 430),
	"wrath": Vector2i(262, 460),
}
const LIQUID_SIZE := Vector2(156, 18)
const LIQUIDS := {
	"blood": Color(0.74, 0.07, 0.06),
	"mana": Color(0.13, 0.45, 0.68),
	"wrath": Color(0.5, 0.13, 0.72),
}

var _atlas := Image.create_empty(ATLAS_SIZE.x, ATLAS_SIZE.y, false, Image.FORMAT_RGBA8)


func _ready() -> void:
	RenderingServer.directional_shadow_atlas_set_size(8192, false)
	_parts = HudParts.new()
	for part: String in HudParts.HUD_PARTS:
		await _bake_part(part)
	for liquid: String in LIQUIDS:
		await _paint(liquid, LIQUID, LIQUID_SIZE, {"size": LIQUID_SIZE, "liquid": LIQUIDS[liquid]})
	await _paint("shade", SHADE, Vector2.ONE * 160.0, {})
	_atlas.save_webp(OUTPUT + "hud.webp", true, QUALITY)
	get_tree().quit()


func _paint(part: String, shader: Shader, size: Vector2, values: Dictionary) -> void:
	var view := _create_view(size)
	var sheet := ColorRect.new()
	sheet.size = view.size
	var material := ShaderMaterial.new()
	material.shader = shader
	for key: String in values:
		material.set_shader_parameter(key, values[key])
	sheet.material = material
	view.add_child(sheet)
	await _save(view, part)


func _save(view: SubViewport, part: String) -> void:
	for frame in 3:
		await RenderingServer.frame_post_draw
	var picture := view.get_texture().get_image()
	picture.convert(Image.FORMAT_RGBA8)
	_atlas.blit_rect(picture, Rect2i(Vector2i.ZERO, picture.get_size()), PLACES[part])
	print("PART %s %s" % [part, Rect2i(PLACES[part], picture.get_size())])
	view.queue_free()
