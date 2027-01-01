extends Node

const TEST_SAVE := "user://test_market.cfg"
const MARKET_SCENE := preload("res://scenes/market/market.tscn")
const PLENTY := 100000
const DAY := 86400
const START := 20_000 * DAY + 3600
const DAYS_TO_CHECK := 60

var _failures: Array[String] = []
var _now: int = START
var _saves: int = 0
var _materials := MaterialCatalog.new()


func _ready() -> void:
	SaveManager.save_path = TEST_SAVE
	SaveManager.game_saved.connect(func() -> void: _saves += 1)
	_check_offers()
	_check_same_offers_all_day()
	_check_next_day()
	_check_clock_set_back()
	_check_buying_each_offer()
	_check_buying_without_gold()
	_check_full_bag()
	_check_gear_never_pays_off()
	_check_goods_never_pay_off()
	_check_rates()
	_check_no_swap_pays_off()
	_check_swapping()
	_check_broken_saves()
	_check_unknown_offers()
	_check_screen()
	_check_exchange_panel()
	_finish()


func _start(amount: int) -> Market:
	SaveManager.reset_progress()
	SaveManager.add_gold(amount)
	for material in _materials.definitions:
		SavedMaterials.stage(material.id, amount)
	_now = START
	return _open_market()


func _open_market() -> Market:
	return Market.new(EquipmentInventory.new(), func() -> float: return float(_now))


func _describe(market: Market) -> Array:
	return market.offers.map(
		func(offer: MarketOffer) -> Array:
			return [offer.title, offer.detail, offer.gold, offer.is_bought]
	)


func _check_offers() -> void:
	var market := _start(0)
	var bundles := market.offers.slice(4)
	_expect(market.offers.size() == 6, "the trader has six offers")
	_expect(market.offers[0].needs_bag_space and market.offers[1].needs_bag_space, "two are gear")
	_expect(market.offers[2].title != market.offers[3].title, "the two runes differ")
	_expect(bundles[0].icon != bundles[1].icon, "the two bundles hold different materials")
	for offer in market.offers:
		_expect(offer.gold > 0 and offer.icon != null, "%s has a price and a picture" % offer.title)
		_expect(not offer.is_bought, "nothing is sold out at first")


func _check_same_offers_all_day() -> void:
	var offers := _describe(_start(0))
	_expect(_describe(_open_market()) == offers, "opening the market again changes nothing")
	_now = START + DAY - 3601
	SaveManager.load_game()
	var market := _open_market()
	_expect(_describe(market) == offers, "a restart late in the day changes nothing")
	_expect(market.get_seconds_left() == 1, "the last second of the day is shown")
	_expect(not market.refresh(), "the day is not over")


func _check_next_day() -> void:
	var market := _start(PLENTY)
	var offers := _describe(market)
	market.buy(market.offers[2])
	_now += DAY
	_expect(market.refresh(), "a new day is noticed while the market is open")
	_expect(_describe(market) != offers, "a new day brings new offers")
	_expect(market.offers.all(_is_free), "and nothing is sold out")
	_expect(market.get_seconds_left() == DAY - 3600, "the time starts again")
	offers = _describe(market)
	SaveManager.load_game()
	_expect(_describe(_open_market()) == offers, "the new offers are saved")


func _is_free(offer: MarketOffer) -> bool:
	return not offer.is_bought


func _check_clock_set_back() -> void:
	var market := _start(PLENTY)
	_now += 400 * DAY
	market.refresh()
	market.buy(market.offers[2])
	var offers := _describe(market)
	_now = START
	_expect(_describe(_open_market()) == offers, "a clock set back keeps the offers")
	_now += DAY
	_expect(_describe(_open_market()) == offers, "the day after that as well")
	_now += DAY
	_expect(_describe(_open_market()) != offers, "but nobody waits for years")


func _check_buying_each_offer() -> void:
	var market := _start(PLENTY)
	for index in market.offers.size():
		var offer := market.offers[index]
		var gold := SaveManager.get_gold()
		var owned := _count_goods()
		_saves = 0
		_expect(market.buy(offer), "%s can be bought" % offer.title)
		_expect(_saves == 1, "%s takes %d saves instead of 1" % [offer.title, _saves])
		SaveManager.load_game()
		_expect(SaveManager.get_gold() == gold - offer.gold, "%s costs its price" % offer.title)
		_expect(_count_goods() > owned, "%s is handed over and saved" % offer.title)
		owned = _count_goods()
		_expect(not market.buy(offer), "%s is sold only once" % offer.title)
		_expect(not _open_market().buy(_open_market().offers[index]), "also after a restart")
		_expect(SaveManager.get_gold() == gold - offer.gold, "a refused purchase is free")
		_expect(_count_goods() == owned, "a refused purchase brings nothing")
	_expect(EquipmentInventory.new().items.size() == 2, "both pieces of gear are in the bag")


func _count_goods() -> int:
	var count := EquipmentInventory.new().items.size()
	for definition in RuneCatalog.new().definitions:
		count += RunePouch.get_amount(definition.id)
	for material in _materials.definitions:
		count += SavedMaterials.get_amount(material.id)
	return count


func _check_buying_without_gold() -> void:
	var market := _start(0)
	var offer := market.offers[0]
	SaveManager.add_gold(offer.gold - 1)
	_expect(not market.buy(offer), "one gold too few is not enough")
	_expect(not offer.is_bought and _count_goods() == 0, "a refused purchase changes nothing")
	SaveManager.add_gold(1)
	_expect(market.buy(offer), "the exact price is enough")
	_expect(SaveManager.get_gold() == 0, "and takes all gold")


func _check_full_bag() -> void:
	var market := _start(PLENTY)
	var catalog := market.inventory.catalog
	var forge := EquipmentForge.new(catalog)
	while not market.inventory.is_full():
		market.inventory.add(forge.create(catalog.slots[0], catalog.rarities[0], catalog.sets[0]))
	var gold := SaveManager.get_gold()
	_expect(not market.buy(market.offers[0]), "a full bag stops buying gear")
	_expect(SaveManager.get_gold() == gold, "a full bag costs nothing")
	_expect(not market.offers[0].is_bought, "the offer stays")
	_expect(market.buy(market.offers[2]), "a rune needs no space in the bag")


func _check_gear_never_pays_off() -> void:
	var catalog := EquipmentCatalog.new()
	for rarity in catalog.rarities:
		var price: int = Market.DEFINITION.rarity_prices[rarity.id]
		_expect(price > rarity.sell_price, "%s gear is never resold for more" % rarity.id)
		_expect(Market.DEFINITION.rarity_weights.has(rarity.id), "%s can be offered" % rarity.id)
	var market := _start(PLENTY)
	for day in DAYS_TO_CHECK:
		var gold := SaveManager.get_gold()
		for offer in market.offers:
			market.buy(offer)
		for item in market.inventory.items.duplicate():
			market.inventory.sell(item)
		_expect(SaveManager.get_gold() < gold, "day %d: reselling loses gold" % day)
		SaveManager.add_gold(PLENTY)
		_now += DAY
		market.refresh()


func _check_goods_never_pay_off() -> void:
	_start(0)
	for building_level in [0, 10]:
		SavedCity.stage_level(&"smithy", building_level)
		var smithy := Smithy.new(EquipmentInventory.new())
		for recipe in smithy.recipes:
			var sell_price := smithy.inventory.catalog.get_rarity(recipe.rarity).sell_price
			var price := smithy.get_crafting_price(recipe).gold
			_expect(price > sell_price, "crafting %s with bought material loses" % recipe.rarity)
	for rune in RuneCatalog.new().definitions:
		var price: int = Market.DEFINITION.tier_prices[rune.tier]
		_expect(price > rune.gold, "%s costs more gold than crafting it" % rune.id)


func _check_rates() -> void:
	var exchange := MaterialExchange.new()
	_expect(
		exchange.get_rate(_find(&"wood"), _find(&"stone")) == Vector2i(2, 1), "basics swap 2 to 1"
	)
	_expect(
		exchange.get_rate(_find(&"stone"), _find(&"crystal")) == Vector2i(20, 1),
		"crystal is expensive"
	)
	_expect(
		exchange.get_rate(_find(&"leather"), _find(&"wood")) == Vector2i(1, 3),
		"leather brings several pieces of wood"
	)


func _find(id: StringName) -> CraftingMaterialDefinition:
	for material in _materials.definitions:
		if material.id == id:
			return material
	return null


func _check_no_swap_pays_off() -> void:
	var exchange := MaterialExchange.new()
	for given in _materials.definitions:
		for wanted in _materials.definitions:
			if given == wanted:
				continue
			var swap := "%s to %s" % [given.id, wanted.id]
			var rate := exchange.get_rate(given, wanted)
			var paid := rate.x * given.trade_value
			var received := rate.y * wanted.trade_value
			_expect(rate.x > 0 and rate.y > 0, "%s is possible" % swap)
			_expect(received * 2 <= paid, "%s costs half" % swap)
			_start(1000)
			exchange.trade(given, wanted, exchange.count_possible(given, wanted))
			var gained := SavedMaterials.get_amount(wanted.id) - 1000
			var way_back := exchange.get_rate(wanted, given).x
			exchange.trade(wanted, given, floori(float(gained) / way_back))
			var left := SavedMaterials.get_amount(given.id)
			_expect(left <= 500, "%s and back loses half" % swap)


func _check_swapping() -> void:
	var exchange := MaterialExchange.new()
	var wood := _find(&"wood")
	var crystal := _find(&"crystal")
	_start(59)
	_saves = 0
	_expect(exchange.count_possible(wood, crystal) == 2, "59 wood are enough for two")
	_expect(not exchange.trade(wood, crystal, 3), "not for three")
	_expect(not exchange.trade(wood, crystal, 0), "nothing is no trade")
	_expect(not exchange.trade(wood, crystal, -1), "nobody trades backwards")
	_expect(not exchange.trade(wood, wood, 1), "the same material is no trade")
	_expect(_saves == 0, "refused trades save nothing")
	_expect(exchange.trade(wood, crystal, 2), "two crystals are traded")
	_expect(_saves == 1, "a trade is one save")
	SaveManager.load_game()
	_expect(SavedMaterials.get_amount(&"wood") == 19, "the wood is gone")
	_expect(SavedMaterials.get_amount(&"crystal") == 61, "the crystals are there")


func _check_broken_saves() -> void:
	for broken: Variant in [
		5,
		"text",
		[],
		{"day": "x", "offers": 5},
		{"day": 20000, "offers": [5, null, "x"]},
		{"day": -4, "offers": {}},
		{"day": 3.5, "offers": [{}]},
	]:
		_start(PLENTY)
		SaveManager.data["market"] = broken
		SaveManager.save_game()
		SaveManager.load_game()
		var market := _open_market()
		_expect(market.offers.size() == 6, "%s is replaced by new offers" % var_to_str(broken))


func _check_unknown_offers() -> void:
	_start(PLENTY)
	var broken_item := {"slot": "helmet", "rarity": "rare", "set": "x", "stats": {"luck": "y"}}
	var unknown: Array[Dictionary] = [
		{"rune": "moon_9"},
		{"item": broken_item},
		{"item": {"unique": "hydra_claws"}},
		{"bundle": "gold_ore"},
		{"item": 5},
		{"potion": "red"},
	]
	SavedMarket.stage(20_000, unknown + ([{"rune": "power_1"}] as Array[Dictionary]))
	SaveManager.save_game()
	SaveManager.load_game()
	var market := _open_market()
	_expect(market.offers.size() == 1, "only the known offer is shown")
	_expect(market.buy(market.offers[0]), "it can be bought")
	SaveManager.load_game()
	var saved := SavedMarket.get_offers()
	_expect(saved.slice(0, 6) == unknown, "unknown offers are kept as they are")
	_expect(saved[6].has("bought"), "the right offer is marked")
	_expect(RunePouch.get_amount(&"power_1") == 1, "the rune is in the pouch")


func _check_screen() -> void:
	_start(0)
	SaveManager.data["market"] = {}
	var screen := MARKET_SCENE.instantiate()
	add_child(screen)
	var market: Market = screen.get_market()
	for index in market.offers.size():
		_expect(screen.get_buy_button(index).disabled, "nothing is affordable without gold")
	_expect(screen.get_node("%RenewalLabel").text.begins_with("Neue Angebote in "), "time is shown")
	for index in market.offers.size():
		var shown := _find_comparison(screen, index)
		_expect((shown != null) == (index < 2), "only gear is compared with the worn gear")
	screen.free()
	_check_comparison_with_worn_gear()
	SaveManager.add_gold(PLENTY)
	screen = MARKET_SCENE.instantiate()
	add_child(screen)
	market = screen.get_market()
	var offer := market.offers[2]
	screen.get_buy_button(2).pressed.emit()
	_expect(offer.is_bought, "the button buys")
	_expect(
		screen.get_node("%GoldLabel").text == "Gold: %d" % (PLENTY - offer.gold), "gold is updated"
	)
	_expect(screen.get_buy_button(2).text == "Gekauft", "the card says so")
	_expect(screen.get_buy_button(2).disabled, "and is closed")
	_expect(screen.get_node("%MessageLabel").text.begins_with("Gekauft: "), "a message confirms it")
	screen.free()


func _check_comparison_with_worn_gear() -> void:
	var inventory := EquipmentInventory.new()
	var forge := EquipmentForge.new(inventory.catalog)
	var slot := inventory.catalog.slots[0]
	var worn := forge.create(slot, inventory.catalog.rarities[0], inventory.catalog.sets[0])
	var better := forge.create(slot, inventory.catalog.rarities[-1], inventory.catalog.sets[0])
	inventory.add(worn)
	var empty := _read_texts(WornComparison.new(better, inventory))
	_expect(empty[0] == WornComparison.EMPTY_SLOT, "an empty slot is named")
	inventory.equip(SaveManager.get_selected_character(), worn)
	var texts := _read_texts(WornComparison.new(better, inventory))
	_expect(inventory.catalog.get_item_name(worn) in texts[0], "the worn item is named")
	_expect("Besser:" in texts, "better gear is marked")
	inventory.add(better)
	inventory.equip(SaveManager.get_selected_character(), better)
	texts = _read_texts(WornComparison.new(worn, inventory))
	_expect("Schwächer:" in texts, "weaker gear is marked")


func _read_texts(comparison: WornComparison) -> Array[String]:
	var texts: Array[String] = []
	for label: Label in comparison.find_children("*", "Label", true, false):
		texts.append(label.text)
	comparison.free()
	return texts


func _find_comparison(screen: Node, index: int) -> Node:
	return screen.get_node("%Offers").get_child(index).find_child("WornComparison", true, false)


func _check_exchange_panel() -> void:
	_start(0)
	SavedMaterials.stage(&"stone", 250)
	var screen := MARKET_SCENE.instantiate()
	add_child(screen)
	var panel := screen.get_node("%Exchange") as ExchangePanel
	_expect(panel.get_trade_button(1).text == "20 Stein gegen 1 Kristall", "the rate is shown")
	_expect(not panel.get_trade_button(10).disabled, "ten times is possible")
	panel.get_trade_button(10).pressed.emit()
	_expect(SavedMaterials.get_amount(&"crystal") == 10, "the button swaps ten times")
	_expect(panel.get_trade_button(10).disabled, "a second time is too much")
	_expect(panel.get_trade_all_button().text == "Alles: 40 Stein gegen 2 Kristall", "the rest")
	panel.get_trade_all_button().pressed.emit()
	_expect(SavedMaterials.get_amount(&"stone") == 50, "swapping everything asks first")
	panel.get_trade_all_button().confirmed.emit()
	_expect(SavedMaterials.get_amount(&"stone") == 10, "and keeps what is too little")
	_expect(panel.get_trade_all_button().disabled, "nothing is left to swap")
	var stone_button := screen.get_node("%WantedRow").get_child(1) as Button
	stone_button.pressed.emit()
	_expect(
		panel.get_trade_button(1).text == "1 Kristall gegen 5 Stein", "choosing both turns it round"
	)
	screen.free()


func _expect(condition: bool, message: String) -> void:
	if not condition:
		_failures.append(message)


func _finish() -> void:
	SaveManager.save_path = SaveManager.DEFAULT_SAVE_PATH
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SAVE))
	if _failures.is_empty():
		print("TEST_MARKET OK")
	else:
		push_error("TEST_MARKET FAILED: " + ", ".join(_failures))
