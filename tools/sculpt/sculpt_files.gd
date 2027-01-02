extends RefCounted

const StrikeRecipe := preload("res://tools/sculpt/strike_recipe.gd")
const CREATURE_SHADER := "creature_sculpted"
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
const STRIKES_METHOD := &"get_strikes"
const OUTLINE_METHOD := &"get_outline"
const BAKE_LOOK_METHOD := &"get_bake_look"
const STRIKING_SHADERS := {"creature_sculpted": "creature_boss", "creature_spirit": "creature_boss_spirit"}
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
	var recipe := get_recipe(subject)
	if subject.trim_suffix(GEAR_SUFFIX) in HEROES and not recipe.has_method(SHADER_METHOD):
		for parameter: String in HERO_LOOK:
			material.set_shader_parameter(parameter, HERO_LOOK[parameter])
	if recipe.has_method(OUTLINE_METHOD):
		material.next_pass = load(recipe.call(OUTLINE_METHOD))
	if not is_gear(subject) and recipe.has_method(LOOK_METHOD):
		var look: Dictionary = recipe.call(LOOK_METHOD)
		for parameter: String in look:
			material.set_shader_parameter(parameter, look[parameter])
	if not is_gear(subject) and recipe.has_method(STRIKES_METHOD):
		var poses := StrikeRecipe.create_look(recipe.call(STRIKES_METHOD))
		for parameter: String in poses:
			material.set_shader_parameter(parameter, poses[parameter])
	ResourceSaver.save(material, path)
	material.take_over_path(path)
	return material


static func _get_shader(subject: String) -> Shader:
	if subject in SCENERY:
		return load(SHADER_PATTERN % "scenery_sculpted")
	var recipe := get_recipe(subject)
	var shader: String = CREATURE_SHADER
	if recipe.has_method(SHADER_METHOD):
		shader = recipe.call(SHADER_METHOD)
	if not is_gear(subject) and recipe.has_method(STRIKES_METHOD):
		shader = STRIKING_SHADERS[shader]
	return load(SHADER_PATTERN % shader)
