extends RefCounted

const CREATURE_SHADER := preload("res://assets/materials/creature_sculpted.gdshader")
const SHADER_PATTERN := "res://assets/materials/%s.gdshader"
const SCENERY: Array[String] = ["boulder", "dead_tree", "fallen_log"]
const MATERIAL_PATTERN := "res://assets/models/sculpted/%s.tres"
const TEXTURE_PATTERN := "res://assets/models/sculpted/%s_%s.webp"
const MAPS: Array[String] = ["color", "form"]
const GEAR_SUFFIX := "_gear"
const SHEETS: Array[String] = ["projectiles"]
const HEROES: Array[String] = ["mage", "knight", "rogue", "berserker", "druid", "frost_witch", "necromancer"]
const LOOK_METHOD := &"get_look"
const SHADER_METHOD := &"get_shader"
const HERO_LOOK := {"brightness": 1.4, "rim_strength": 1.0, "rim_color": Color(0.86, 0.84, 0.80)}


static func is_gear(subject: String) -> bool:
	return subject.ends_with(GEAR_SUFFIX)


static func is_sheet(subject: String) -> bool:
	return subject in SHEETS


static func get_recipe(subject: String) -> RefCounted:
	var folder := "subjects"
	if is_gear(subject):
		folder = "gear"
	elif is_sheet(subject):
		folder = "sheets"
	return load("res://tools/sculpt/%s/%s.gd" % [folder, subject]).new()


static func get_mesh_path(subject: String) -> String:
	if is_gear(subject):
		return "res://assets/models/gear/%s.res" % subject.trim_suffix(GEAR_SUFFIX)
	if is_sheet(subject):
		return "res://tools/sculpt/sheets/%s.res" % subject
	return "res://assets/models/%s.res" % subject


static func get_material(subject: String) -> ShaderMaterial:
	var path := MATERIAL_PATTERN % subject
	var material := ShaderMaterial.new()
	material.shader = _get_shader(subject)
	for map in MAPS:
		var texture_path := TEXTURE_PATTERN % [subject, map]
		if not ResourceLoader.exists(texture_path):
			push_error("sculpt_files: bake %s first, then build it again" % texture_path)
			return material
		material.set_shader_parameter(map + "_map", load(texture_path))
	if subject.trim_suffix(GEAR_SUFFIX) in HEROES:
		for parameter: String in HERO_LOOK:
			material.set_shader_parameter(parameter, HERO_LOOK[parameter])
	var recipe := get_recipe(subject)
	if not is_gear(subject) and recipe.has_method(LOOK_METHOD):
		var look: Dictionary = recipe.call(LOOK_METHOD)
		for parameter: String in look:
			material.set_shader_parameter(parameter, look[parameter])
	ResourceSaver.save(material, path)
	material.take_over_path(path)
	return material


static func _get_shader(subject: String) -> Shader:
	if subject in SCENERY:
		return load(SHADER_PATTERN % "scenery_sculpted")
	var recipe := get_recipe(subject)
	if recipe.has_method(SHADER_METHOD):
		return load(SHADER_PATTERN % recipe.call(SHADER_METHOD))
	return CREATURE_SHADER
