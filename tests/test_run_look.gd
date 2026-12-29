extends Node

const HUD := "res://scenes/ui/hud.tscn"
const PAUSE_MENU := "res://scenes/ui/pause_menu.tscn"
const LEVEL_UP := "res://scenes/ui/level_up_screen.tscn"
const GAME_OVER := "res://scenes/ui/game_over_screen.tscn"
const UPGRADE_SYSTEM := "res://scripts/progression/upgrade_system.gd"
const TEST_SAVE := "user://test_run_look.cfg"
const NOTCHES: Array[Vector4] = [
	Vector4.ZERO,
	Vector4(64.0, 0.0, 0.0, 16.0),
	Vector4(0.0, 0.0, 64.0, 16.0),
]
const HUD_BLOCKS: Array[String] = [
	"HPBox",
	"QuestLabel",
	"TimerPanel",
	"KillsLabel",
	"GoldLabel",
	"PauseButton",
	"Minimap",
	"XPBar",
	"DashIndicator",
]
const LONG_ACHIEVEMENTS: Array[String] = [
	"Erster Kill", "50 Kills", "500 Kills", "Waldkönig besiegt", "Zehn Minuten überlebt"
]

var _failures: Array[String] = []
var _system: Node = null


func _ready() -> void:
	SaveManager.save_path = TEST_SAVE
	SaveManager.reset_progress()
	RunManager.start_run()
	_add_player()
	_add_upgrades()
	for view_size in LayoutCheck.VIEW_SIZES:
		await _check_hud(view_size)
		await _check_pause_menu(view_size)
		await _check_level_up(view_size)
		await _check_game_over(view_size, false)
		await _check_game_over(view_size, true)
	RunManager.abort_run()
	if _failures.is_empty():
		print("TEST_RUN_LOOK OK")
	else:
		push_error("TEST_RUN_LOOK FAILED: " + ", ".join(_failures))


func _add_player() -> void:
	var player := Node3D.new()
	player.set_script(load("res://tests/helpers/dummy_player.gd"))
	add_child(player)


func _add_upgrades() -> void:
	_system = Node.new()
	_system.set_script(load(UPGRADE_SYSTEM))
	add_child(_system)
	for definition: UpgradeDefinition in _system.get("definitions"):
		SaveManager.discover(definition.id)
	for ultra: UltraWeaponDefinition in _system.get("ultras"):
		SaveManager.discover(ultra.id)
	for level in 5:
		_system.call("grant", &"sword_slash")
		_system.call("grant", &"vitality")


func _open(scene_path: String, view_size: Vector2i) -> CanvasLayer:
	var view := SubViewport.new()
	view.size = view_size
	add_child(view)
	var screen := (load(scene_path) as PackedScene).instantiate() as CanvasLayer
	view.add_child(screen)
	await _settle()
	return screen


func _settle() -> void:
	for frame in 4:
		await get_tree().process_frame


func _close(screen: CanvasLayer) -> void:
	get_tree().paused = false
	screen.get_viewport().free()


func _check_hud(view_size: Vector2i) -> void:
	var hud: CanvasLayer = await _open(HUD, view_size)
	var blocks: Array[Control] = []
	for block in HUD_BLOCKS:
		blocks.append(hud.get_node(block))
	for notch in NOTCHES:
		hud.call("_apply_insets", notch)
		await _settle()
		var place := "HUD at %s with notch %s" % [view_size, notch]
		for problem in LayoutCheck.find_overlaps(blocks):
			_expect(false, "%s, %s" % [problem, place])
		var usable := Rect2(notch.x, notch.y, view_size.x - notch.x - notch.z, view_size.y)
		for block in blocks:
			var is_clear := usable.encloses(block.get_global_rect())
			_expect(is_clear, "%s keeps clear of the edge, %s" % [block.name, place])
	_check_low_health(hud.get_node("HPBox/HPBar"))
	_close(hud)


func _check_pause_menu(view_size: Vector2i) -> void:
	var menu: CanvasLayer = await _open(PAUSE_MENU, view_size)
	menu.call("open")
	await _settle()
	_check_board(menu, "Center/Columns", view_size, "pause")
	_close(menu)


func _check_level_up(view_size: Vector2i) -> void:
	var screen: CanvasLayer = await _open(LEVEL_UP, view_size)
	screen.call("_on_leveled_up", 2)
	screen.get_node("Center/Panel/VBox/RerollButton").show()
	await _settle()
	_check_board(screen, "Center/Panel", view_size, "level-up")
	screen.call("_show_rewards")
	await _settle()
	_check_board(screen, "Center/Panel", view_size, "bonus choice")
	_close(screen)


func _check_game_over(view_size: Vector2i, victory: bool) -> void:
	var screen: CanvasLayer = await _open(GAME_OVER, view_size)
	screen.call("_show_result", _create_stats(), victory)
	var loot := screen.get_node("LootPanel") as LootPanel
	if victory:
		loot.show_items(_create_loot(), [])
		screen.get_node("Center").offset_right = -float(screen.get("SHIFT_BESIDE_LOOT"))
	screen.show()
	await _settle()
	var place := "victory" if victory else "defeat"
	_check_board(screen, "Center/Panel", view_size, place)
	if victory:
		_check_board(screen, "LootPanel", view_size, "loot")
	_close(screen)


func _create_stats() -> Dictionary:
	return {
		"time": 1799.0,
		"kills": 12345,
		"level": 48,
		"gold": 23456,
		"achievements": LONG_ACHIEVEMENTS,
	}


func _create_loot() -> Array[EquipmentItem]:
	var catalog := EquipmentCatalog.new()
	var forge := EquipmentForge.new(catalog)
	var items: Array[EquipmentItem] = []
	for index in 4:
		items.append(forge.create(catalog.slots[index], catalog.rarities[index], catalog.sets[0]))
	return items


func _check_board(screen: CanvasLayer, board: NodePath, view_size: Vector2i, name: String) -> void:
	var place := "%s at %s" % [name, view_size]
	var area := (screen.get_node(board) as Control).get_global_rect()
	_expect(Rect2(Vector2.ZERO, view_size).encloses(area), "the board fits, %s: %s" % [place, area])
	for problem in LayoutCheck.find_problems(screen, view_size):
		_expect(false, "%s, %s" % [problem, place])
	for panel: PanelContainer in screen.find_children("*", "PanelContainer", true, false):
		if panel.get_parent() is ScrollContainer:
			continue
		var style := panel.get_theme_stylebox("panel")
		_expect(style is BakedStyleBox, "%s wears the medieval look, %s" % [panel.name, place])


func _check_low_health(bar: HealthBar) -> void:
	bar.show_health(80.0, 100.0)
	_expect(not bar.is_low(), "a healthy hero gets no warning")
	bar.show_health(20.0, 100.0)
	_expect(bar.is_low(), "low health is a warning")


func _expect(condition: bool, description: String) -> void:
	if not condition:
		_failures.append(description)
