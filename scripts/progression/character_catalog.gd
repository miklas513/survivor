extends RefCounted
class_name CharacterCatalog

const CHARACTER_DIR := "res://data/characters"
const DEFAULT_CHARACTER_ID := &"mage"
const PlayerScript := preload("res://scripts/player/player.gd")

var definitions: Array[CharacterDefinition] = []


func _init() -> void:
	_load_definitions()


func get_definitions() -> Array[CharacterDefinition]:
	return definitions


func get_definition(id: StringName) -> CharacterDefinition:
	for definition in definitions:
		if definition.id == id:
			return definition
	return null


func get_selected_id() -> StringName:
	var definition := get_definition(SaveManager.get_selected_character())
	if definition != null and is_owned(definition):
		return definition.id
	return DEFAULT_CHARACTER_ID


func get_selected_definition() -> CharacterDefinition:
	return get_definition(get_selected_id())


func is_owned(definition: CharacterDefinition) -> bool:
	return definition != null and SaveManager.is_character_unlocked(definition.id)


func can_select(id: StringName) -> bool:
	var definition := get_definition(id)
	return is_owned(definition)


func select(id: StringName) -> bool:
	if not can_select(id):
		return false
	SaveManager.set_selected_character(id)
	return true


func is_revealed(definition: CharacterDefinition) -> bool:
	return is_owned(definition) or _condition_met(definition)


func can_buy(definition: CharacterDefinition) -> bool:
	return (
		is_revealed(definition)
		and not is_owned(definition)
		and SaveManager.get_gold() >= definition.price
	)


func buy(definition: CharacterDefinition) -> bool:
	if not can_buy(definition) or not SaveManager.stage_spending(definition.price):
		return false
	SaveManager.unlock_character(definition.id)
	return true


func get_status_text(definition: CharacterDefinition) -> String:
	if not is_revealed(definition):
		return "Ziel: " + definition.unlock_text
	if not is_owned(definition):
		return "Entdeckt"
	if get_selected_id() == definition.id:
		return "Ausgewählt"
	return "Verfügbar"


func get_button_text(definition: CharacterDefinition) -> String:
	if not is_revealed(definition):
		return "Gesperrt"
	if not is_owned(definition):
		return "Kaufen (%d Gold)" % definition.price
	if get_selected_id() == definition.id:
		return "Ausgewählt"
	return "Auswählen"


func get_stat_summary(definition: CharacterDefinition) -> String:
	var parts: Array[String] = []
	_append_percent(parts, definition.damage_mult, "Schaden")
	_append_percent(parts, definition.health_mult, "max. HP")
	_append_percent(parts, definition.move_speed_mult, "Tempo")
	_append_percent(parts, definition.attack_speed_mult, "Angriffstempo")
	_append_percent(parts, definition.healing_mult, "Heilung")
	_append_percent(parts, definition.poison_mult, "Gift")
	if definition.armor > 0.0:
		_append_percent(parts, 1.0 + definition.armor, "Rüstung")
	if definition.critical_chance > 0.0:
		_append_percent(parts, 1.0 + definition.critical_chance, "Kritchance")
	if parts.is_empty():
		return "Keine Modifikatoren"
	return ", ".join(parts)


func apply_to_player(player: Node) -> void:
	if player == null:
		return
	var definition := get_selected_definition()
	if definition == null:
		return

	_multiply_stat(player, &"max_health", definition.health_mult)
	_multiply_stat(player, &"move_speed", definition.move_speed_mult)
	_multiply_stat(player, &"damage_mult", definition.damage_mult)
	_multiply_stat(player, &"attack_speed_mult", definition.attack_speed_mult)
	_multiply_stat(player, &"healing_mult", definition.healing_mult)
	_multiply_stat(player, &"poison_mult", definition.poison_mult)
	player.set("critical_chance", float(player.get("critical_chance")) + definition.critical_chance)
	player.set(
		"armor", clampf(float(player.get("armor")) + definition.armor, 0.0, PlayerScript.MAX_ARMOR)
	)
	player.call("show_model", definition.model, definition.start_weapon)
	_add_trait(player, definition)
	player.set("health", player.get("max_health"))

	if player.has_signal("health_changed"):
		player.emit_signal("health_changed", player.get("health"), player.get("max_health"))


func _add_trait(player: Node, definition: CharacterDefinition) -> void:
	if definition.trait_scene != null:
		player.add_child(definition.trait_scene.instantiate())


func _multiply_stat(player: Node, stat: StringName, factor: float) -> void:
	player.set(stat, float(player.get(stat)) * factor)


func _append_percent(parts: Array[String], factor: float, label: String) -> void:
	if is_equal_approx(factor, 1.0):
		return
	var percent := roundi((factor - 1.0) * 100.0)
	var prefix := "+" if percent > 0 else ""
	parts.append("%s%d %% %s" % [prefix, percent, label])


func _condition_met(definition: CharacterDefinition) -> bool:
	match definition.unlock_kind:
		&"level":
			return SaveManager.get_highest_level() >= definition.unlock_value
		&"kills":
			return SaveManager.get_total_kills() >= definition.unlock_value
		&"boss":
			return SaveManager.get_boss_victories() >= definition.unlock_value
	return false


func _load_definitions() -> void:
	definitions.assign(ResourceDirectory.load_of_type(CHARACTER_DIR, CharacterDefinition))
	definitions.sort_custom(_sort_definitions)


func _sort_definitions(a: CharacterDefinition, b: CharacterDefinition) -> bool:
	return a.sort_order < b.sort_order
