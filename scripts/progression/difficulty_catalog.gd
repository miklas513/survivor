extends RefCounted
class_name DifficultyCatalog

const DIFFICULTY_DIR := "res://data/difficulties"

var definitions: Array[DifficultyDefinition] = []


func _init() -> void:
	definitions.assign(ResourceDirectory.load_of_type(DIFFICULTY_DIR, DifficultyDefinition))
	definitions.sort_custom(
		func(a: DifficultyDefinition, b: DifficultyDefinition) -> bool: return a.rank < b.rank
	)


func is_unlocked(difficulty: DifficultyDefinition, map: MapDefinition) -> bool:
	return difficulty.rank <= get_beaten_count(map)


func get_beaten_count(map: MapDefinition) -> int:
	var beaten := SaveManager.get_beaten_difficulties(map.id)
	if beaten == 0 and QuestManager.is_boss_defeated(map.boss_id):
		return 1
	return beaten
