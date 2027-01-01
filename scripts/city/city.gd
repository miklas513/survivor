extends RefCounted
class_name City

const BUILDING_DIR := "res://data/city"
const BASE_STORAGE_HOURS := 8.0
const SECONDS_PER_HOUR := 3600.0
const WORTH_COLLECTING := 0.25
const CASTLE := &"castle"

var buildings: Array[CityBuildingDefinition] = []

var _clock: Callable


func _init(clock: Callable = Time.get_unix_time_from_system) -> void:
	_clock = clock
	buildings.assign(ResourceDirectory.load_of_type(BUILDING_DIR, CityBuildingDefinition))
	buildings.sort_custom(
		func(a: CityBuildingDefinition, b: CityBuildingDefinition) -> bool:
			return a.sort_order < b.sort_order
	)
	_restart_work_from_the_future()


func get_level(building: CityBuildingDefinition) -> int:
	return clampi(SavedCity.get_level(building.id), building.start_level, building.max_level)


func is_complete(building: CityBuildingDefinition) -> bool:
	return get_level(building) >= building.max_level


func get_price(building: CityBuildingDefinition) -> MaterialPrice:
	return building.price.get_price(get_level(building) + 1, 0)


func get_castle_level() -> int:
	for building in buildings:
		if building.id == CASTLE:
			return get_level(building)
	return 0


func is_unlocked(building: CityBuildingDefinition) -> bool:
	return get_level(building) > 0 or get_castle_level() >= building.needed_castle_level


func can_build(building: CityBuildingDefinition) -> bool:
	if is_complete(building) or not is_unlocked(building):
		return false
	return get_price(building).is_affordable()


func is_worth_building() -> bool:
	return buildings.any(can_build)


func build(building: CityBuildingDefinition) -> bool:
	if not can_build(building):
		return false
	var price := get_price(building)
	collect_all()
	if not price.pay():
		return false
	if get_level(building) == 0:
		SavedCity.stage_collection(building.id, _get_now())
	SavedCity.stage_level(building.id, get_level(building) + 1)
	SaveManager.save_game()
	return true


func get_hourly_amount(building: CityBuildingDefinition) -> float:
	return get_hourly_amount_at(building, get_level(building))


func get_hourly_amount_at(building: CityBuildingDefinition, level: int) -> float:
	return building.hourly_amount_per_level * level * (1.0 + _sum_up(&"speed_per_level"))


func get_storage_hours() -> float:
	return BASE_STORAGE_HOURS + _sum_up(&"storage_hours_per_level")


func get_smithy_discount() -> float:
	return _sum_up(&"smithy_discount_per_level")


func get_storage(building: CityBuildingDefinition) -> int:
	return floori(get_hourly_amount(building) * get_storage_hours())


func get_waiting(building: CityBuildingDefinition) -> int:
	var seconds := _get_now() - SavedCity.get_collection(building.id)
	var made := floori(get_hourly_amount(building) * seconds / SECONDS_PER_HOUR)
	return clampi(made, 0, get_storage(building))


func is_worth_collecting() -> bool:
	return buildings.any(
		func(building: CityBuildingDefinition) -> bool:
			var storage := get_storage(building)
			return storage > 0 and get_waiting(building) >= storage * WORTH_COLLECTING
	)


func collect_all() -> Dictionary[StringName, int]:
	var collected: Dictionary[StringName, int] = {}
	for building in buildings:
		var waiting := get_waiting(building)
		if waiting == 0:
			continue
		SavedCity.stage_collection(building.id, _get_next_start(building, waiting))
		SavedMaterials.stage(building.produced.id, waiting)
		collected[building.produced.id] = waiting
	if not collected.is_empty():
		SaveManager.save_game()
	return collected


func _get_next_start(building: CityBuildingDefinition, waiting: int) -> int:
	if waiting >= get_storage(building):
		return _get_now()
	var worked_seconds := ceili(waiting * SECONDS_PER_HOUR / get_hourly_amount(building))
	return SavedCity.get_collection(building.id) + worked_seconds


func _sum_up(property: StringName) -> float:
	var total := 0.0
	for building in buildings:
		total += float(building.get(property)) * (get_level(building) - building.start_level)
	return total


func _restart_work_from_the_future() -> void:
	var has_changed := false
	for building in buildings:
		if SavedCity.get_collection(building.id) > _get_now():
			SavedCity.stage_collection(building.id, _get_now())
			has_changed = true
	if has_changed:
		SaveManager.save_game()


func _get_now() -> int:
	return int(_clock.call())
