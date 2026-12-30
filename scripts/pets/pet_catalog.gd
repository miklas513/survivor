extends RefCounted
class_name PetCatalog

const PET_DIR := "res://data/pets"
const NO_PET := &"none"

var definitions: Array[PetDefinition] = []


func _init() -> void:
	definitions.assign(ResourceDirectory.load_of_type(PET_DIR, PetDefinition))
	definitions.sort_custom(
		func(a: PetDefinition, b: PetDefinition) -> bool: return a.sort_order < b.sort_order
	)


func get_definition(id: StringName) -> PetDefinition:
	for definition in definitions:
		if definition.id == id:
			return definition
	return null


func get_level(definition: PetDefinition) -> int:
	var saved_level := _get_saved_level(definition.id)
	if saved_level == 0 and definition.price == 0 and _is_goal_reached(definition):
		return 1
	return mini(saved_level, definition.get_max_level())


func is_owned(definition: PetDefinition) -> bool:
	return get_level(definition) > 0


func is_revealed(definition: PetDefinition) -> bool:
	return is_owned(definition) or _is_goal_reached(definition)


func is_maxed(definition: PetDefinition) -> bool:
	return get_level(definition) >= definition.get_max_level()


func has_new_pet() -> bool:
	return definitions.any(
		func(definition: PetDefinition) -> bool:
			return is_revealed(definition) and not is_owned(definition)
	)


func get_next_cost(definition: PetDefinition) -> int:
	if not is_owned(definition):
		return definition.price
	return 0 if is_maxed(definition) else definition.get_upgrade_cost(get_level(definition))


func can_buy(definition: PetDefinition) -> bool:
	return (
		is_revealed(definition)
		and not is_maxed(definition)
		and SaveManager.get_gold() >= get_next_cost(definition)
	)


func buy(definition: PetDefinition) -> bool:
	if not can_buy(definition):
		return false
	var next_level := get_level(definition) + 1
	if not SaveManager.stage_spending(get_next_cost(definition)):
		return false
	_save_level(definition.id, next_level)
	return true


func get_active() -> PetDefinition:
	var chosen := StringName(str(SaveManager.data.get("selected_pet", "")))
	if chosen.is_empty():
		return _first_free_pet()
	var definition := get_definition(chosen)
	return definition if definition != null and is_owned(definition) else null


func select(definition: PetDefinition) -> bool:
	if not is_owned(definition):
		return false
	_save_choice(definition.id)
	return true


func send_home() -> void:
	_save_choice(NO_PET)


func create_active_pet(hero: Node3D) -> Pet:
	var definition := get_active()
	if definition == null:
		return null
	var pet := definition.scene.instantiate() as Pet
	pet.accompany(hero, definition, get_level(definition))
	return pet


func _get_saved_level(id: StringName) -> int:
	var levels: Dictionary = SaveManager.data.get("pets", {})
	return int(levels.get(String(id), 0))


func _save_level(id: StringName, level: int) -> void:
	var levels: Dictionary = SaveManager.data.get("pets", {}).duplicate()
	levels[String(id)] = level
	SaveManager.data["pets"] = levels
	SaveManager.save_game()


func _save_choice(id: StringName) -> void:
	SaveManager.data["selected_pet"] = String(id)
	SaveManager.save_game()


func _first_free_pet() -> PetDefinition:
	for definition in definitions:
		if definition.price == 0 and is_owned(definition):
			return definition
	return null


func _is_goal_reached(definition: PetDefinition) -> bool:
	match definition.unlock_kind:
		PetDefinition.UNLOCK_BY_BOSS:
			return SaveManager.get_boss_victories() >= definition.unlock_value
		PetDefinition.UNLOCK_BY_KILLS:
			return SaveManager.get_total_kills() >= definition.unlock_value
		PetDefinition.UNLOCK_BY_QUEST:
			var quest := QuestManager.get_definition(definition.unlock_quest)
			return quest != null and QuestManager.is_completed(quest)
	push_error("PetCatalog: %s has unknown goal '%s'" % [definition.id, definition.unlock_kind])
	return false
