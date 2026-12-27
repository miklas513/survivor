extends RefCounted
class_name PermanentUpgradeCatalog
## Loads Haven upgrade definitions and handles pricing, purchases and run-start bonuses.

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
	if not SaveManager.spend_gold(cost):
		return false
	SaveManager.set_permanent_upgrade(id, get_level(id) + 1)
	return true


func apply_to_player(player: Node) -> void:
	if player == null or not player.has_method("apply_stat_bonus"):
		return

	for definition in definitions:
		var level := get_level(definition.id)
		if level <= 0:
			continue
		var value := definition.value_per_level * float(level)
		player.call("apply_stat_bonus", definition.stat, value)


func _load_definitions() -> void:
	# list_directory() also works in exported builds, where .tres files are remapped.
	for file_name in ResourceLoader.list_directory(HAVEN_DIR):
		if not file_name.ends_with(".tres"):
			continue
		var resource: Resource = load(HAVEN_DIR + "/" + file_name)
		if resource is PermanentUpgradeDefinition:
			definitions.append(resource as PermanentUpgradeDefinition)
	definitions.sort_custom(_sort_definitions)


func _sort_definitions(a: PermanentUpgradeDefinition, b: PermanentUpgradeDefinition) -> bool:
	return a.sort_order < b.sort_order
