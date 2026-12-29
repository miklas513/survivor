extends Node3D

const TEST_SAVE_PATH := "user://test_pet_shop.cfg"
const PETS_SCENE := "res://scenes/pets/pets.tscn"
const MAIN_MENU_SCENE := "res://scenes/main_menu/main_menu.tscn"
const GAME_SCENE := "res://scenes/game/game.tscn"
const PET_COUNT := 4
const MAX_LEVEL := 5
const OLD_SAVE := "[meta]\nversion=1\ngold=700\nboss_victories=2\ntotal_kills=2999\n"

var _failures: Array[String] = []


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	SaveManager.save_path = TEST_SAVE_PATH
	SaveManager.reset_progress()
	_check_definitions()
	_check_hidden_pets()
	_check_old_save()
	_check_purchases()
	_check_persistence()
	await _check_screen()
	await _check_run_start()
	_clean_up()
	if _failures.is_empty():
		print("TEST_PET_SHOP OK")
	else:
		push_error("TEST_PET_SHOP FAILED: " + ", ".join(_failures))


func _check_definitions() -> void:
	var catalog := PetCatalog.new()
	_expect(catalog.definitions.size() == PET_COUNT, "four pets")
	var icons := {}
	for definition in catalog.definitions:
		icons[definition.icon] = true
		_expect(definition.get_max_level() == MAX_LEVEL, "%s has five levels" % definition.id)
		_expect(
			definition.unlock_kind in PetDefinition.UNLOCK_KINDS, "%s has a goal" % definition.id
		)
		var texts := {}
		for level in range(1, MAX_LEVEL + 1):
			var text := definition.describe_effect(level)
			_expect("{" not in text, "%s fills its text: %s" % [definition.id, text])
			texts[text] = true
		_expect(texts.size() == MAX_LEVEL, "every level of %s reads differently" % definition.id)
		if definition.unlock_kind == PetDefinition.UNLOCK_BY_QUEST:
			var quest := QuestManager.get_definition(definition.unlock_quest)
			_expect(quest != null, "%s names a real quest" % definition.id)
	_expect(icons.size() == PET_COUNT and null not in icons, "every pet has its own icon")


func _check_hidden_pets() -> void:
	var catalog := PetCatalog.new()
	for definition in catalog.definitions:
		_expect(not catalog.is_revealed(definition), "%s starts hidden" % definition.id)
		_expect(not catalog.buy(definition), "%s cannot be bought yet" % definition.id)
	_expect(catalog.get_active() == null, "a new player has no pet")


func _check_old_save() -> void:
	var file := FileAccess.open(TEST_SAVE_PATH, FileAccess.WRITE)
	file.store_string(OLD_SAVE)
	file.close()
	_expect(SaveManager.load_game(), "a save without pets loads")
	_expect(SaveManager.get_gold() == 700, "an old save keeps its gold")
	var catalog := PetCatalog.new()
	var fox := catalog.get_definition(&"fox")
	_expect(catalog.get_level(fox) == 1, "an old boss victory brings the fox at once")
	_expect(catalog.get_active() == fox, "the free fox comes along by itself")
	_expect(not catalog.is_revealed(catalog.get_definition(&"owl")), "2999 kills hide the owl")
	SaveManager.data["total_kills"] = 3000
	_expect(catalog.is_revealed(catalog.get_definition(&"owl")), "3000 kills reveal the owl")
	_expect(not catalog.is_owned(catalog.get_definition(&"owl")), "the owl must be bought")
	_expect(catalog.has_new_pet(), "a revealed pet is announced")


func _check_purchases() -> void:
	var catalog := PetCatalog.new()
	var fox := catalog.get_definition(&"fox")
	_expect(catalog.buy(fox), "the fox can level up")
	_expect(catalog.get_level(fox) == 2 and SaveManager.get_gold() == 500, "level 2 costs 200")
	var wolf := catalog.get_definition(&"wolf")
	SaveManager.set_quest_progress(wolf.unlock_quest, 1)
	_expect(not catalog.buy(wolf), "500 gold do not buy the wolf")
	_expect(not catalog.select(wolf), "a wolf that is not owned stays away")
	SaveManager.add_gold(10000)
	_expect(catalog.buy(wolf) and catalog.select(wolf), "the wolf joins")
	while not catalog.is_maxed(wolf):
		_expect(catalog.buy(wolf), "the wolf levels up")
	_expect(catalog.get_level(wolf) == MAX_LEVEL, "the wolf reaches level 5")
	_expect(SaveManager.get_gold() == 10500 - 2000 - 3400, "the wolf costs 5400 in total")
	_expect(not catalog.buy(wolf), "level 5 is the end")


func _check_persistence() -> void:
	SaveManager.data.clear()
	SaveManager.load_game()
	var catalog := PetCatalog.new()
	_expect(catalog.get_active().id == &"wolf", "the chosen pet is saved")
	_expect(catalog.get_level(catalog.get_active()) == MAX_LEVEL, "pet levels are saved")
	catalog.send_home()
	SaveManager.load_game()
	_expect(catalog.get_active() == null, "a pet can stay at home")


func _check_screen() -> void:
	var screen := (load(PETS_SCENE) as PackedScene).instantiate()
	add_child(screen)
	_expect(screen.get_card_count() == PET_COUNT, "one card per pet")
	_expect(_find_button(screen, &"fairy", "BuyButton") == null, "a hidden pet has no button")
	_find_button(screen, &"fox", "CompanionButton").pressed.emit()
	var catalog := PetCatalog.new()
	_expect(catalog.get_active().id == &"fox", "the button chooses the fox")
	_find_button(screen, &"fox", "BuyButton").pressed.emit()
	_expect(catalog.get_level(catalog.get_active()) == 3, "the button levels the fox up")
	_find_button(screen, &"owl", "BuyButton").pressed.emit()
	_expect(catalog.get_active().id == &"owl", "a bought pet comes along")
	_expect(_find_button(screen, &"wolf", "BuyButton").disabled, "level 5 cannot be bought again")
	screen.queue_free()

	var menu := (load(MAIN_MENU_SCENE) as PackedScene).instantiate()
	add_child(menu)
	var kennel := menu.get_node("Town/Places/Kennel") as TownPlace
	_expect(kennel.pressed.get_connections().size() > 0, "the main menu opens the pets")
	_expect(kennel.definition.purpose == "Haustiere", "the kennel is for pets")
	_expect(kennel.get_notice().is_empty(), "nothing new to announce")
	menu.queue_free()
	await get_tree().process_frame


func _check_run_start() -> void:
	var game := (load(GAME_SCENE) as PackedScene).instantiate()
	add_child(game)
	await get_tree().physics_frame
	var pets := game.get_children().filter(func(node: Node) -> bool: return node is Pet)
	_expect(pets.size() == 1, "one pet joins the run, got %d" % pets.size())
	if pets.size() == 1:
		_expect(pets[0].definition.id == &"owl", "it is the chosen pet")
	RunManager.abort_run()
	game.queue_free()
	await get_tree().process_frame


func _find_button(screen: Node, id: StringName, button_name: String) -> Button:
	return screen.call("get_card", id).find_child(button_name, true, false) as Button


func _clean_up() -> void:
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SAVE_PATH))
	SaveManager.save_path = SaveManager.DEFAULT_SAVE_PATH
	SaveManager.load_game()


func _expect(condition: bool, description: String) -> void:
	if not condition:
		_failures.append(description)
