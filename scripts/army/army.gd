extends RefCounted
class_name Army

const TROOP_DIR := "res://data/troops"
const SAVE_KEY := "army"

var troops: Array[TroopDefinition] = []

var _size: int = 0
var _level: int = 0
var _counts: Dictionary[StringName, int] = {}


func _init(city: City = City.new()) -> void:
	troops.assign(ResourceDirectory.load_of_type(TROOP_DIR, TroopDefinition))
	troops.sort_custom(
		func(a: TroopDefinition, b: TroopDefinition) -> bool: return a.sort_order < b.sort_order
	)
	_size = city.get_soldier_count()
	_level = city.get_soldier_level()
	_split(_get_wishes())


func get_size() -> int:
	return _size


func get_level() -> int:
	return _level


func get_count(troop: TroopDefinition) -> int:
	return _counts.get(troop.id, 0)


func can_add(troop: TroopDefinition) -> bool:
	return get_count(troop) < _size


func add(troop: TroopDefinition) -> bool:
	if not can_add(troop):
		return false
	_counts[_find_largest_other(troop).id] -= 1
	_counts[troop.id] += 1
	_save_choice()
	return true


func _find_largest_other(troop: TroopDefinition) -> TroopDefinition:
	var largest: TroopDefinition = null
	for other in troops:
		if other != troop and (largest == null or get_count(other) > get_count(largest)):
			largest = other
	return largest


func _save_choice() -> void:
	var saved: Dictionary = SaveManager.data.get(SAVE_KEY, {}).duplicate()
	for troop in troops:
		saved[String(troop.id)] = get_count(troop)
	SaveManager.data[SAVE_KEY] = saved
	SaveManager.save_game()


func _get_wishes() -> Dictionary[StringName, int]:
	var saved: Dictionary = SaveManager.data.get(SAVE_KEY, {})
	var wishes: Dictionary[StringName, int] = {}
	var wished := 0
	for troop in troops:
		wishes[troop.id] = int(saved.get(String(troop.id), 0))
		wished += wishes[troop.id]
	if wished == 0:
		for troop in troops:
			wishes[troop.id] = 1
	return wishes


func _split(wishes: Dictionary[StringName, int]) -> void:
	for troop in troops:
		_counts[troop.id] = 0
	for soldier in _size:
		_counts[_find_most_wanted(wishes)] += 1


func _find_most_wanted(wishes: Dictionary[StringName, int]) -> StringName:
	var wanted := &""
	var highest := -1.0
	for id in wishes:
		var need := wishes[id] / float(_counts[id] + 1)
		if need > highest:
			highest = need
			wanted = id
	return wanted
