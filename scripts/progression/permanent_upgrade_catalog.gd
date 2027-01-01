extends RefCounted
class_name PermanentUpgradeCatalog

const HAVEN_DIR := "res://data/haven"

var definitions: Array[PermanentUpgradeDefinition] = []


func _init() -> void:
	_load_definitions()


func get_definitions() -> Array[PermanentUpgradeDefinition]:
	return definitions


func get_definition(id: StringName) -> PermanentUpgradeDefinition:
	for definition in definitions:
		if definition.id == id:
			return definition
	return null


func get_level(id: StringName) -> int:
	return SaveManager.get_permanent_upgrade(id)


func is_maxed(id: StringName) -> bool:
	var definition := get_definition(id)
	if definition == null:
		return true
	return get_level(id) >= definition.max_level


func get_cost(id: StringName) -> int:
	var definition := get_definition(id)
	if definition == null or is_maxed(id):
		return 0
	return definition.base_cost + definition.cost_step * get_level(id)


func can_buy(id: StringName) -> bool:
	var definition := get_definition(id)
	if definition == null or is_maxed(id):
		return false
	return SaveManager.get_gold() >= get_cost(id)


func buy(id: StringName) -> bool:
	if not can_buy(id):
		return false

	var cost := get_cost(id)
	if not SaveManager.stage_spending(cost):
		return false
	SaveManager.set_permanent_upgrade(id, get_level(id) + 1)
	return true


func apply_to_player(player: Node) -> void:
	for definition in definitions:
		if not definition.applies_to_run:
			_apply_level(definition, player)


func apply_to_run() -> void:
	for definition in definitions:
		if definition.applies_to_run:
			_apply_level(definition, RunManager)
		if definition.single_use and get_level(definition.id) > 0:
			SaveManager.set_permanent_upgrade(definition.id, 0)


func _apply_level(definition: PermanentUpgradeDefinition, target: Node) -> void:
	var level := get_level(definition.id)
	if level > 0:
		target.call("apply_stat_bonus", definition.stat, definition.value_per_level * float(level))


func _load_definitions() -> void:
	definitions.assign(ResourceDirectory.load_of_type(HAVEN_DIR, PermanentUpgradeDefinition))
	definitions.sort_custom(_sort_definitions)


func _sort_definitions(a: PermanentUpgradeDefinition, b: PermanentUpgradeDefinition) -> bool:
	return a.sort_order < b.sort_order
