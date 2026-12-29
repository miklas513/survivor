extends RefCounted

const SHADER := preload("res://assets/materials/creature_sculpted.gdshader")
const MATERIAL_PATTERN := "res://assets/models/sculpted/%s.tres"
const TEXTURE_PATTERN := "res://assets/models/sculpted/%s_%s.webp"
const MAPS: Array[String] = ["color", "form"]

const GEAR_SUFFIX := "_gear"


static func is_gear(subject: String) -> bool:
	return subject.ends_with(GEAR_SUFFIX)


static func get_recipe(subject: String) -> RefCounted:
	var folder := "gear" if is_gear(subject) else "subjects"
	return load("res://tools/sculpt/%s/%s.gd" % [folder, subject]).new()


static func get_mesh_path(subject: String) -> String:
	if is_gear(subject):
		return "res://assets/models/gear/%s.res" % subject.trim_suffix(GEAR_SUFFIX)
	return "res://assets/models/%s.res" % subject


static func get_material(subject: String) -> ShaderMaterial:
	var path := MATERIAL_PATTERN % subject
	if ResourceLoader.exists(path):
		return load(path)
	var material := ShaderMaterial.new()
	material.shader = SHADER
	for map in MAPS:
		var texture_path := TEXTURE_PATTERN % [subject, map]
		if not ResourceLoader.exists(texture_path):
			push_error("sculpt_files: bake %s first, then build it again" % texture_path)
			return material
		material.set_shader_parameter(map + "_map", load(texture_path))
	ResourceSaver.save(material, path)
	material.take_over_path(path)
	return material
