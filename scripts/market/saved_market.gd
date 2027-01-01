extends RefCounted
class_name SavedMarket

const SAVE_KEY := "market"
const DAY := "day"
const OFFERS := "offers"
const BOUGHT := "bought"


static func get_day() -> int:
	var day: Variant = _get_saved().get(DAY)
	return day if day is int else 0


static func get_offers() -> Array[Dictionary]:
	var offers: Array[Dictionary] = []
	var saved: Variant = _get_saved().get(OFFERS)
	for raw: Variant in saved if saved is Array else []:
		if raw is Dictionary:
			offers.append(raw)
	return offers


static func stage_day(day: int) -> void:
	stage(day, get_offers())


static func stage(day: int, offers: Array[Dictionary]) -> void:
	var changed := _get_saved().duplicate()
	changed[DAY] = day
	changed[OFFERS] = offers
	SaveManager.data[SAVE_KEY] = changed


static func stage_bought(index: int) -> void:
	var offers := get_offers()
	offers[index] = offers[index].merged({BOUGHT: true}, true)
	stage(get_day(), offers)


static func _get_saved() -> Dictionary:
	return SaveManager.data.get(SAVE_KEY, {})
