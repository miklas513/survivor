extends Node

const OUTPUT := "res://out/"
const SAVE_PATH := "user://capture_menus.cfg"
const WIDE: Array[Vector2i] = [Vector2i(1600, 720)]
const PAGES := {
	"town": "res://scenes/main_menu/main_menu.tscn",
	"map_select": "res://scenes/map_select/map_select.tscn",
	"heroes": "res://scenes/heroes/heroes.tscn",
	"equipment": "res://scenes/equipment/equipment.tscn",
	"treasures": "res://scenes/equipment/equipment.tscn",
	"smithy": "res://scenes/smithy/smithy.tscn",
	"city": "res://scenes/city/city.tscn",
	"market": "res://scenes/market/market.tscn",
	"pets": "res://scenes/pets/pets.tscn",
	"haven": "res://scenes/haven/haven.tscn",
	"quests": "res://scenes/quests/quests.tscn",
	"settings": "res://scenes/settings/settings.tscn",
	"hud": "res://scenes/ui/hud.tscn",
	"touch": "res://scenes/ui/touch_controls.tscn",
	"pause": "res://scenes/ui/pause_menu.tscn",
	"level_up": "res://scenes/ui/level_up_screen.tscn",
	"defeat": "res://scenes/ui/game_over_screen.tscn",
	"victory": "res://scenes/ui/game_over_screen.tscn",
}
const UPGRADE_SYSTEM := "res://scripts/progression/upgrade_system.gd"
const BUILDINGS: Array[StringName] = [
	City.CASTLE, &"sawmill", &"quarry", &"mine", &"storehouse", &"smithy"
]
const MATERIALS: Array[StringName] = [
	&"wood", &"stone", &"ore", &"leather", &"herbs", &"crystal"
]
const ACHIEVEMENTS: Array[String] = ["Erster Kill", "50 Kills", "Zehn Minuten überlebt"]
const SETTLE_FRAMES := 30

var _sizes: Array[Vector2i] = WIDE
var _city_level := 5
var _ground := Color(0.55, 0.72, 0.66)


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	DirAccess.make_dir_absolute(OUTPUT)
	SaveManager.save_path = SAVE_PATH
	SaveManager.reset_progress()
	var pages: Array[String] = []
	for wish in OS.get_cmdline_user_args():
		if wish == "sizes":
			_sizes = LayoutCheck.VIEW_SIZES
		elif wish == "small":
			_sizes = [Vector2i(960, 720)]
		elif wish.begins_with("city_level="):
			_city_level = wish.get_slice("=", 1).to_int()
		else:
			pages.append(wish)
	_fill_save()
	_prepare_run()
	for page in pages if not pages.is_empty() else PAGES.keys():
		for view_size in _sizes:
			await _shoot(page, view_size)
	get_tree().quit()


func _fill_save() -> void:
	SaveManager.add_gold(9000)
	for material in MATERIALS:
		SavedMaterials.stage(material, 950)
	for building in BUILDINGS:
		SavedCity.stage_level(building, _city_level)
	for hero: StringName in [&"knight", &"rogue", &"berserker"]:
		SaveManager.unlock_character(hero)
	SaveManager.data["pets"] = {"fox": 3, "wolf": 1}
	SaveManager.set_quest_progress(&"forest_enter", 1)
	var inventory := EquipmentInventory.new()
	var catalog := inventory.catalog
	var forge := EquipmentForge.new(catalog)
	for index in 10:
		var item := forge.create(
			catalog.slots[index % catalog.slots.size()],
			catalog.rarities[index % catalog.rarities.size()],
			catalog.sets[index % catalog.sets.size()]
		)
		inventory.add(item)
		if index < 5:
			inventory.equip(&"mage", item)
	for definition in catalog.uniques:
		SaveManager.discover(definition.id)


func _prepare_run() -> void:
	RunManager.start_run()
	var player := Node3D.new()
	player.set_script(load("res://tests/helpers/dummy_player.gd"))
	add_child(player)
	var system := Node.new()
	system.set_script(load(UPGRADE_SYSTEM))
	add_child(system)
	for definition: UpgradeDefinition in system.get("definitions"):
		SaveManager.discover(definition.id)
	for id: StringName in [&"sword_slash", &"vitality", &"fireball", &"quick_feet"]:
		system.call("grant", id)
		system.call("grant", id)


func _shoot(page: String, view_size: Vector2i) -> void:
	var view := SubViewport.new()
	view.size = view_size
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(view)
	var back := ColorRect.new()
	back.color = _ground
	back.size = view_size
	view.add_child(back)
	var screen := (load(PAGES[page]) as PackedScene).instantiate()
	view.add_child(screen)
	for frame in 4:
		await get_tree().process_frame
	_show(page, screen)
	for frame in SETTLE_FRAMES:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	view.get_texture().get_image().save_webp(
		OUTPUT + "%s_%dx%d.webp" % [page, view_size.x, view_size.y], true, 0.9
	)
	get_tree().paused = false
	view.free()


func _show(page: String, screen: Node) -> void:
	match page:
		"treasures":
			screen.get_node("%BossTreasures").call("open", EquipmentInventory.new())
		"touch":
			screen.call("show")
		"hud":
			screen.call("_on_health_changed", 62.0, 90.0)
			(screen.get_node("BossBox") as Control).show()
		"pause":
			screen.call("open")
		"level_up":
			screen.call("_on_leveled_up", 2)
		"defeat", "victory":
			_show_result(screen, page == "victory")


func _show_result(screen: Node, victory: bool) -> void:
	var stats := {
		"time": 1799.0, "kills": 1234, "level": 28, "gold": 456, "achievements": ACHIEVEMENTS
	}
	screen.call("_show_result", stats, victory)
	if victory:
		var catalog := EquipmentCatalog.new()
		var forge := EquipmentForge.new(catalog)
		var items: Array[EquipmentItem] = []
		for index in 4:
			items.append(
				forge.create(catalog.slots[index], catalog.rarities[index], catalog.sets[0])
			)
		(screen.get_node("LootPanel") as LootPanel).show_items(items, [])
		(screen.get_node("Center") as Control).offset_right = -float(
			screen.get("SHIFT_BESIDE_LOOT")
		)
	screen.call("show")
