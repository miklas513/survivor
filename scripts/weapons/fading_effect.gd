extends MeshInstance3D
class_name FadingEffect

var color: Color = Color.WHITE
var duration: float = 0.25
var grow_from: float = 1.0
var look: ShaderMaterial = null


func _ready() -> void:
	material_override = _create_material() if look == null else _create_look()
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	var full_scale := scale
	scale *= grow_from
	var tween := create_tween().set_parallel(true)
	tween.tween_property(self, "scale", full_scale, duration)
	if look == null:
		tween.tween_property(material_override, "albedo_color:a", 0.0, duration)
	else:
		tween.tween_property(material_override, "shader_parameter/age", 1.0, duration)
	tween.chain().tween_callback(queue_free)


func _create_look() -> ShaderMaterial:
	var material := look.duplicate() as ShaderMaterial
	material.set_shader_parameter(&"color", color)
	material.set_shader_parameter(&"age", 0.0)
	return material


func _create_material() -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	material.vertex_color_use_as_albedo = true
	material.albedo_color = color
	return material
