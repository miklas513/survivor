extends Node

const SUBJECTS := "res://tools/pictures/subjects/"
const OUTPUT := "res://out/"
const PICTURE_SIZE := 256
const SAMPLES_PER_SIDE := 4
const QUALITY := 0.94


func _ready() -> void:
	DirAccess.make_dir_absolute(OUTPUT)
	var wanted := OS.get_cmdline_user_args()
	for file: String in DirAccess.get_files_at(SUBJECTS):
		var subject := file.get_basename()
		if file.get_extension() == "gdshader" and (wanted.is_empty() or subject in wanted):
			await _bake(subject)
	get_tree().quit()


func _bake(subject: String) -> void:
	var started := Time.get_ticks_msec()
	var view := SubViewport.new()
	view.size = Vector2i.ONE * PICTURE_SIZE * SAMPLES_PER_SIDE
	view.transparent_bg = true
	view.disable_3d = true
	view.render_target_update_mode = SubViewport.UPDATE_ONCE
	var canvas := ColorRect.new()
	canvas.size = view.size
	canvas.material = ShaderMaterial.new()
	canvas.material.shader = load(SUBJECTS + subject + ".gdshader")
	view.add_child(canvas)
	add_child(view)
	for frame in 3:
		await RenderingServer.frame_post_draw
	var picture := view.get_texture().get_image()
	view.queue_free()
	picture.convert(Image.FORMAT_RGBAF)
	picture.resize(PICTURE_SIZE, PICTURE_SIZE, Image.INTERPOLATE_TRILINEAR)
	_undo_premultiplication(picture)
	picture.convert(Image.FORMAT_RGBA8)
	picture.save_webp(OUTPUT + subject + ".webp", true, QUALITY)
	print("%s baked in %d ms" % [subject, Time.get_ticks_msec() - started])


func _undo_premultiplication(picture: Image) -> void:
	for y in picture.get_height():
		for x in picture.get_width():
			var color := picture.get_pixel(x, y)
			if color.a > 0.0:
				var share := 1.0 / color.a
				picture.set_pixel(x, y, Color(color.r * share, color.g * share, color.b * share, color.a))
