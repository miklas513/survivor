extends RefCounted
class_name CharacterCatalog
## Loads character definitions and handles selection, unlocks and run-start stats.

const CHARACTER_DIR := "res://data/characters"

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
	if definition != null and definition.playable and is_unlocked(definition):
		return definition.id
	return &"mage"


func get_selected_definition() -> CharacterDefinition:
	return get_definition(get_selected_id())


func is_unlocked(definition: CharacterDefinition) -> bool:
	return definition != null and SaveManager.is_character_unlocked(definition.id)


func can_select(id: StringName) -> bool:
	var definition := get_definition(id)
	return definition != null and definition.playable and is_unlocked(definition)


func select(id: StringName) -> bool:
	if not can_select(id):
		return false
	SaveManager.set_selected_character(id)
	return true


func refresh_unlocks() -> Array[StringName]:
	var newly_unlocked: Array[StringName] = []
	for definition in definitions:
		if definition.unlock_kind == &"default" or is_unlocked(definition):
			continue
		if _condition_met(definition):
			SaveManager.unlock_character(definition.id)
			newly_unlocked.append(definition.id)
	return newly_unlocked


func get_status_text(definition: CharacterDefinition) -> String:
	if not is_unlocked(definition):
		return "Gesperrt: " + definition.unlock_text
	if not definition.playable:
		return "Freigeschaltet · Startwaffe folgt"
	if get_selected_id() == definition.id:
		return "Ausgewählt"
	return "Verfügbar"


func get_button_text(definition: CharacterDefinition) -> String:
	if not is_unlocked(definition):
		return "Gesperrt"
	if not definition.playable:
		return "Waffe folgt"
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

	player.set("max_health", float(player.get("max_health")) * definition.health_mult)
	player.set("health", float(player.get("max_health")))
	player.set("move_speed", float(player.get("move_speed")) * definition.move_speed_mult)
	player.set("damage_mult", float(player.get("damage_mult")) * definition.damage_mult)
	player.set("attack_speed_mult", float(player.get("attack_speed_mult")) * definition.attack_speed_mult)
	player.set("healing_mult", float(player.get("healing_mult")) * definition.healing_mult)
	player.set("critical_chance", float(player.get("critical_chance")) + definition.critical_chance)
	player.set("armor", clampf(float(player.get("armor")) + definition.armor, 0.0, 0.6))

	if player.has_signal("health_changed"):
		player.emit_signal("health_changed", player.get("health"), player.get("max_health"))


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
	# list_directory() also works in exported builds, where .tres files are remapped.
	for file_name in ResourceLoader.list_directory(CHARACTER_DIR):
		if not file_name.ends_with(".tres"):
			continue
		var resource: Resource = load(CHARACTER_DIR + "/" + file_name)
		if resource is CharacterDefinition:
			definitions.append(resource as CharacterDefinition)
	definitions.sort_custom(_sort_definitions)


func _sort_definitions(a: CharacterDefinition, b: CharacterDefinition) -> bool:
	return a.sort_order < b.sort_order
