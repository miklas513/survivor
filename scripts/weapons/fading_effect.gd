extends MeshInstance3D
class_name FadingEffect

const AGE_PATH := "shader_parameter/age"

var color: Color = Color.WHITE
var duration: float = 0.25
var grow_from: float = 1.0
var look: ShaderMaterial = null


func _ready() -> void:
	if look == null:
		push_error("FadingEffect: %s has no look" % name)
		queue_free()
		return
	material_override = _create_material()
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	var full_scale := scale
	scale *= grow_from
	var tween := create_tween().set_parallel(true)
	tween.tween_property(self, "scale", full_scale, duration)
	tween.tween_property(material_override, AGE_PATH, 1.0, duration)
	tween.chain().tween_callback(queue_free)


func _create_material() -> ShaderMaterial:
	var material := look.duplicate() as ShaderMaterial
	material.set_shader_parameter(&"color", color)
	material.set_shader_parameter(&"age", 0.0)
	return material
