extends Node3D

const TEST_SAVE_PATH := "user://test_heroes_save.cfg"
const HEROES_SCENE := "res://scenes/heroes/heroes.tscn"
const GAME_SCENE := "res://scenes/game/game.tscn"
const LOCKED_HEROES: Array[StringName] = [
	&"knight", &"rogue", &"druid", &"necromancer", &"frost_witch", &"berserker"
]
const ALL_HEROES_PRICE := 10500
const HERO_WEAPONS := {
	&"mage": "WeaponPivot",
	&"knight": "SwordSlash",
	&"rogue": "DaggerThrow",
	&"druid": "NatureOrb",
	&"necromancer": "SoulSkull",
	&"frost_witch": "IceShards",
	&"berserker": "AxeThrow",
}

var _heroes: Control = null
var _failures: int = 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_delete_test_save()
	SaveManager.save_path = TEST_SAVE_PATH
	SaveManager.reset_progress()

	_heroes = load(HEROES_SCENE).instantiate()
	add_child(_heroes)
	await get_tree().process_frame

	_verify_catalog_and_locks()
	_unlock_through_run()
	await _reload_heroes()
	_verify_purchases()
	_verify_unlocks()
	await _verify_mage_run()
	await _verify_hero_runs()

	RunManager.abort_run()
	get_tree().paused = false
	_cleanup()
	if _failures == 0:
		print("TEST_HEROES OK characters=7 selected=mage unlocks=6")
	else:
		push_error("TEST_HEROES FAILED: %d issue(s)" % _failures)


func _verify_catalog_and_locks() -> void:
	var catalog: CharacterCatalog = _heroes.get_catalog()
	_check(catalog.get_definitions().size() == 7, "seven character definitions")
	_check(_heroes.get_card_count() == 7, "seven character cards")
	_check(_label("Margin/Root/Header/SelectedLabel") == "Ausgewählt: Mondmagier", "mage header")
	_check(catalog.get_selected_id() == &"mage", "mage is selected")

	var mage := catalog.get_definition(&"mage")
	_check(mage != null, "mage exists")
	if mage != null:
		_check(is_equal_approx(mage.damage_mult, 1.2), "mage has +20% damage")
		_check(is_equal_approx(mage.health_mult, 0.9), "mage has -10% health")
		_check(catalog.get_stat_summary(mage).contains("+20 % Schaden"), "mage damage summary")
		_check(catalog.get_stat_summary(mage).contains("-10 % max. HP"), "mage health summary")

	var knight := catalog.get_definition(&"knight")
	_check(knight != null and is_equal_approx(knight.health_mult, 1.25), "knight health bonus")
	_check(knight != null and is_equal_approx(knight.armor, 0.1), "knight armor bonus")
	var rogue := catalog.get_definition(&"rogue")
	_check(rogue != null and is_equal_approx(rogue.move_speed_mult, 1.2), "rogue speed bonus")
	_check(rogue != null and is_equal_approx(rogue.critical_chance, 0.1), "rogue crit bonus")
	var druid := catalog.get_definition(&"druid")
	_check(druid != null and is_equal_approx(druid.healing_mult, 1.2), "druid healing bonus")
	_check(druid != null and druid.start_weapon == &"nature_orb", "druid start weapon")

	var hidden_card := _heroes.find_child("Character_druid", true, false)
	var texts := hidden_card.find_children("*", "Label", true, false).map(
		func(label: Label) -> String: return label.text
	)
	_check("???" in texts, "a hidden hero has no name")
	_check(not "Mooshüterin" in " ".join(texts), "a hidden hero keeps the secret")
	var mage_button: Button = _heroes.get_select_button(&"mage")
	_check(mage_button != null and mage_button.disabled, "selected mage button is disabled")
	_check(mage_button != null and mage_button.text == "Ausgewählt", "selected mage button text")

	for id in LOCKED_HEROES:
		var definition := catalog.get_definition(id)
		_check(
			definition != null and not catalog.is_owned(definition), String(id) + " starts locked"
		)
		var status: Label = _heroes.get_status_label(id)
		_check(
			status != null and status.text.begins_with("Ziel: "), String(id) + " shows lock reason"
		)
		var button: Button = _heroes.get_select_button(id)
		_check(button != null and button.disabled, String(id) + " button is disabled")
		_check(button != null and button.text == "Gesperrt", String(id) + " button text")

	_check(not _heroes.select_character(&"knight"), "locked character cannot be selected")
	_check(SaveManager.get_selected_character() == &"mage", "selection stays on mage")


func _unlock_through_run() -> void:
	SaveManager.complete_run(
		{"time": 600.0, "kills": 5000, "level": 25, "gold": 0, "victory": true}
	)
	_check(SaveManager.get_total_kills() == 5000, "run adds 5000 lifetime kills")
	_check(SaveManager.get_highest_level() == 25, "run records level 25")
	_check(SaveManager.get_boss_victories() == 1, "run records a boss victory")
	_check(SaveManager.get_gold() == 0, "test run grants no gold")


func _reload_heroes() -> void:
	_heroes.queue_free()
	await get_tree().process_frame
	_heroes = load(HEROES_SCENE).instantiate()
	add_child(_heroes)
	await get_tree().process_frame


func _verify_purchases() -> void:
	var catalog: CharacterCatalog = _heroes.get_catalog()
	var knight_button: Button = _heroes.get_select_button(&"knight")
	_check(not catalog.can_select(&"knight"), "a discovered hero is not owned yet")
	_check(knight_button.text == "Kaufen (500 Gold)", "discovered hero shows the price")
	_check(knight_button.disabled, "no purchase without gold")
	_check(not catalog.buy(catalog.get_definition(&"knight")), "buying needs gold")

	SaveManager.add_gold(ALL_HEROES_PRICE)
	_heroes.call("_refresh")
	for id in LOCKED_HEROES:
		_heroes.get_select_button(id).pressed.emit()
	_check(SaveManager.get_gold() == 0, "the heroes cost 10500 gold together")


func _verify_unlocks() -> void:
	var catalog: CharacterCatalog = _heroes.get_catalog()
	for id in LOCKED_HEROES:
		var definition := catalog.get_definition(id)
		_check(
			definition != null and catalog.is_owned(definition),
			String(id) + " belongs to the player"
		)
		_check(catalog.can_select(id), String(id) + " can be selected")
		var button: Button = _heroes.get_select_button(id)
		_check(button != null and not button.disabled, String(id) + " button is enabled")
		_check(button != null and button.text == "Auswählen", String(id) + " button text")

	_check(catalog.get_selected_id() == &"mage", "mage stays selected")


func _verify_mage_run() -> void:
	var game = load(GAME_SCENE).instantiate()
	add_child(game)
	await get_tree().process_frame

	var player := get_tree().get_first_node_in_group("player")
	_check(player != null, "game spawns a player")
	if player != null:
		_check(
			is_equal_approx(float(player.get("damage_mult")), 1.2),
			"mage damage applies at run start"
		)
		_check(is_equal_approx(float(player.get("max_health")), 90.0), "mage max health applies")
		_check(is_equal_approx(float(player.get("health")), 90.0), "mage starts at its max health")
		_check(is_equal_approx(float(player.get("move_speed")), 6.0), "mage keeps base move speed")
		_check(is_equal_approx(float(player.get("healing_mult")), 1.0), "mage keeps base healing")
		_check(is_equal_approx(float(player.get("critical_chance")), 0.0), "mage keeps base crit")
		_check(is_equal_approx(float(player.get("armor")), 0.0), "mage keeps base armor")

	game.queue_free()
	await get_tree().process_frame


func _verify_hero_runs() -> void:
	var catalog: CharacterCatalog = _heroes.get_catalog()
	var meshes: Array[Mesh] = []
	for definition in catalog.get_definitions():
		_check(catalog.select(definition.id), "%s can be chosen" % definition.id)
		var game: Node = load(GAME_SCENE).instantiate()
		add_child(game)
		await get_tree().process_frame

		var player := get_tree().get_first_node_in_group("player")
		_check(
			_unlocked_weapons(player) == [HERO_WEAPONS[definition.id]],
			"%s starts with %s" % [definition.id, _unlocked_weapons(player)]
		)
		var mesh: Mesh = player.get_node("Body").mesh
		_check(mesh not in meshes, "%s has its own look" % definition.id)
		meshes.append(mesh)
		_check(is_equal_approx(player.poison_mult, definition.poison_mult), "poison bonus applies")
		game.queue_free()
		await get_tree().process_frame


func _unlocked_weapons(player: Node) -> Array[String]:
	var weapons: Array[String] = []
	for child in player.get_children():
		if child is AutoWeapon and child.is_unlocked():
			weapons.append(String(child.name))
	return weapons


func _cleanup() -> void:
	SaveManager.save_path = SaveManager.DEFAULT_SAVE_PATH
	SaveManager.load_game()
	_delete_test_save()


func _delete_test_save() -> void:
	if FileAccess.file_exists(TEST_SAVE_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SAVE_PATH))


func _label(path: String) -> String:
	var node := _heroes.get_node_or_null(path) as Label
	return node.text if node != null else ""


func _check(condition: bool, message: String) -> void:
	if condition:
		return
	_failures += 1
	push_error("TEST_HEROES: " + message)
