extends RefCounted
class_name Market

const DEFINITION: MarketDefinition = preload("res://data/market/market.tres")
const SECONDS_PER_DAY := 86400
const LONGEST_LEAD_IN_DAYS := 1

var inventory: EquipmentInventory
var offers: Array[MarketOffer] = []

var _clock: Callable
var _shelf: MarketShelf


func _init(
	used_inventory: EquipmentInventory, clock: Callable = Time.get_unix_time_from_system
) -> void:
	inventory = used_inventory
	_clock = clock
	_shelf = MarketShelf.new(DEFINITION, inventory)
	refresh()


func refresh() -> bool:
	var today := floori(float(_get_now()) / SECONDS_PER_DAY)
	var is_new_day := today > SavedMarket.get_day() or SavedMarket.get_offers().is_empty()
	if is_new_day:
		SavedMarket.stage(today, _shelf.draw())
		SaveManager.save_game()
	elif SavedMarket.get_day() > today + LONGEST_LEAD_IN_DAYS:
		SavedMarket.stage_day(today + LONGEST_LEAD_IN_DAYS)
		SaveManager.save_game()
	if is_new_day or offers.is_empty():
		_read_offers()
	return is_new_day


func get_seconds_left() -> int:
	return (SavedMarket.get_day() + 1) * SECONDS_PER_DAY - _get_now()


func has_room(offer: MarketOffer) -> bool:
	return not (offer.needs_bag_space and inventory.is_full())


func can_buy(offer: MarketOffer) -> bool:
	return (
		offer in offers
		and not offer.is_bought
		and has_room(offer)
		and SaveManager.get_gold() >= offer.gold
	)


func buy(offer: MarketOffer) -> bool:
	if not can_buy(offer) or not SaveManager.stage_spending(offer.gold):
		return false
	offer.is_bought = true
	SavedMarket.stage_bought(offer.index)
	offer.hand_over.call()
	return true


func _read_offers() -> void:
	offers.clear()
	var saved := SavedMarket.get_offers()
	for index in saved.size():
		var offer := _shelf.read(saved[index])
		if offer != null:
			offer.index = index
			offer.is_bought = saved[index].has(SavedMarket.BOUGHT)
			offers.append(offer)


func _get_now() -> int:
	return int(_clock.call())
