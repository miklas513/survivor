extends Node

const TEST_SAVE := "user://test_equipment_screen.cfg"
const EQUIPMENT_SCENE := "res://scenes/equipment/equipment.tscn"
const HEROES_SCENE := "res://scenes/heroes/heroes.tscn"
const MAGE := &"mage"
const KNIGHT := &"knight"

var _failures: Array[String] = []


func _ready() -> void:
	SaveManager.save_path = TEST_SAVE
	SaveManager.reset_progress()
	SaveManager.unlock_character(KNIGHT)
	SaveManager.set_selected_character(KNIGHT)
	_fill_inventory()
	_check_tabs()
	_check_taking_over()
	_check_filter()
	_check_hero_screen()
	_finish()


func _fill_inventory() -> void:
	var inventory := EquipmentInventory.new()
	var catalog := inventory.catalog
	var forge := EquipmentForge.new(catalog)
	for slot in catalog.slots.slice(0, 2):
		var item := forge.create(slot, catalog.rarities[0], catalog.sets[0])
		inventory.add(item)
		inventory.equip(MAGE, item)
	inventory.add(forge.create(catalog.slots[0], catalog.rarities[1], catalog.sets[0]))


func _check_tabs() -> void:
	var screen := _open(EQUIPMENT_SCENE)
	var tabs := screen.get_node("%HeroTabs")
	_expect(tabs.get_child_count() == 2, "only unlocked heroes have a tab")
	_expect(tabs.get_node("knight").button_pressed, "the selected hero is shown first")
	_expect(tabs.get_node("mage").text == "Mondmagier\n2/6", "tabs count the worn items")
	_expect(
		screen.get_node("%Totals").text == "Ankerritter gesamt: keine Boni", "no gear, no bonus"
	)
	_expect(_has_text(screen, "Trägt gerade: Mondmagier"), "worn items show their wearer")
	tabs.get_node("mage").pressed.emit()
	_expect(screen.get_node("%Totals").text.begins_with("Mondmagier gesamt: +"), "totals follow")
	_expect(not _has_text(screen, "Trägt gerade: Mondmagier"), "own items need no marker")
	screen.free()


func _check_taking_over() -> void:
	var screen := _open(EQUIPMENT_SCENE)
	_expect(_count_buttons(screen, "Verkaufen") == 1, "items of others cannot be sold")
	_expect(_count_buttons(screen, "Übernehmen") == 2, "items of others can be taken over")
	_find_button(screen, "Übernehmen").pressed.emit()
	var inventory := EquipmentInventory.new()
	_expect(inventory.get_worn(KNIGHT).size() == 1, "the knight takes the item")
	_expect(inventory.get_worn(MAGE).size() == 1, "the mage loses it")
	_expect(screen.get_node("%HeroTabs/mage").text == "Mondmagier\n1/6", "the tabs are updated")
	screen.free()


func _check_filter() -> void:
	var screen := _open(EQUIPMENT_SCENE)
	var buttons := screen.get_node("%SlotFilter").get_children()
	_expect(buttons.size() == 7, "one filter per slot and one for all")
	buttons[6].pressed.emit()
	_expect(_has_text(screen, "Kein Item für diesen Platz."), "an empty filter says so")
	buttons[0].pressed.emit()
	_expect(screen.get_node("%Items").get_child_count() == 2, "all items are back")
	screen.free()


func _check_hero_screen() -> void:
	var heroes := _open(HEROES_SCENE)
	_expect(heroes.get_gear_label(KNIGHT).text == "Ausrüstung: 1/6", "heroes show their gear")
	_expect(heroes.get_gear_button(KNIGHT).visible, "owned heroes lead to their equipment")
	_expect(not heroes.get_gear_button(&"druid").visible, "locked heroes do not")
	heroes.free()
	var screen_script: GDScript = load("res://scripts/ui/equipment.gd")
	screen_script.set("_requested_hero", MAGE)
	var requested := _open(EQUIPMENT_SCENE)
	_expect(requested.get_shown_hero() == MAGE, "the requested hero is shown")
	requested.free()
	var later := _open(EQUIPMENT_SCENE)
	_expect(later.get_shown_hero() == KNIGHT, "the request counts once")
	later.free()


func _open(scene_path: String) -> Node:
	var screen: Node = load(scene_path).instantiate()
	add_child(screen)
	return screen


func _has_text(screen: Node, text: String) -> bool:
	return screen.find_children("*", "Label", true, false).any(
		func(label: Label) -> bool: return label.text == text
	)


func _get_buttons(screen: Node, text: String) -> Array[Node]:
	return screen.get_node("%Items").find_children("*", "Button", true, false).filter(
		func(button: Button) -> bool: return button.text.begins_with(text)
	)


func _count_buttons(screen: Node, text: String) -> int:
	return _get_buttons(screen, text).size()


func _find_button(screen: Node, text: String) -> Button:
	return _get_buttons(screen, text).front()


func _expect(condition: bool, message: String) -> void:
	if not condition:
		_failures.append(message)


func _finish() -> void:
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SAVE))
	if _failures.is_empty():
		print("TEST_EQUIPMENT_SCREEN OK")
	else:
		push_error("TEST_EQUIPMENT_SCREEN FAILED: " + ", ".join(_failures))
	get_tree().quit(0 if _failures.is_empty() else 1)
