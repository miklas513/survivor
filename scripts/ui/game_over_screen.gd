extends CanvasLayer

const HAVEN_SCENE := "res://scenes/haven/haven.tscn"
const MAIN_MENU_SCENE := "res://scenes/main_menu/main_menu.tscn"
const EquipmentScreen := preload("res://scripts/ui/equipment.gd")
const SHIFT_BESIDE_LOOT := 470.0
const VICTORY_EMBLEM := "res://assets/icons/equipment/uniques/forest_crown.webp"
const DEFEAT_EMBLEM := "res://assets/icons/skull.webp"
const SHOWN_ACHIEVEMENTS: Dictionary[String, String] = {
	"Waldkönig besiegt": "Waldkapitän besiegt",
	"Pharao besiegt": "Sandkaiser besiegt",
	"Vampirgraf besiegt": "Geisterkapitän besiegt",
	"Höllenfürst besiegt": "Ofenfürst besiegt",
	"Hydra besiegt": "Schlauchhydra besiegt"
}
const DEFEAT_COLOR := Color(1.0, 0.5, 0.36)

var _result_shown: bool = false

@onready var _emblem: TextureRect = %Picture
@onready var _title: Label = $Center/Panel/VBox/Title
@onready var _subtitle: Label = $Center/Panel/VBox/Subtitle
@onready var _time_label: Label = $Center/Panel/VBox/StatsBox/TimeLabel
@onready var _kills_label: Label = $Center/Panel/VBox/StatsBox/KillsLabel
@onready var _level_label: Label = $Center/Panel/VBox/StatsBox/LevelLabel
@onready var _gold_label: Label = $Center/Panel/VBox/StatsBox/GoldLabel
@onready var _total_gold_label: Label = $Center/Panel/VBox/StatsBox/TotalGoldLabel
@onready var _materials_label: Label = $Center/Panel/VBox/StatsBox/MaterialsLabel
@onready var _achievements_label: Label = $Center/Panel/VBox/StatsBox/AchievementsLabel
@onready var _endless_button: Button = $Center/Panel/VBox/EndlessButton
@onready var _next_run_button: Button = $Center/Panel/VBox/NextRunButton
@onready var _home_button: Button = $Center/Panel/VBox/HomeButton
@onready var _center: CenterContainer = $Center
@onready var _loot_panel: LootPanel = $LootPanel


func _ready() -> void:
	RunManager.run_started.connect(_on_run_started)
	RunManager.run_ended.connect(_on_run_ended)
	RunManager.run_won.connect(_on_run_won)
	_endless_button.pressed.connect(_on_endless_pressed)
	_next_run_button.pressed.connect(_on_next_run_pressed)
	_home_button.pressed.connect(_on_home_pressed)
	_loot_panel.equipment_requested.connect(_on_equipment_requested)
	hide()


func _on_run_started() -> void:
	_result_shown = false
	hide()


func _on_run_ended(stats: Dictionary) -> void:
	_show_result(stats, false)


func _on_run_won(stats: Dictionary) -> void:
	_show_result(stats, true)


func _show_result(stats: Dictionary, victory: bool) -> void:
	if _result_shown:
		return
	_result_shown = true

	var old_record := SaveManager.get_endless_record(RunManager.map.id)
	var reward := int(stats.get("gold", 0))
	var total_gold := SaveManager.complete_run(stats)
	_show_outcome(victory)
	_subtitle.text = _describe_result(victory, old_record)
	_endless_button.visible = victory
	_time_label.text = "Zeit: " + TimeFormat.minutes_and_seconds(int(stats.get("time", 0.0)))
	_kills_label.text = "Kills: %d" % int(stats.get("kills", 0))
	_level_label.text = "Level: %d" % int(stats.get("level", 1))
	_gold_label.text = "Gold: +%d" % reward
	_total_gold_label.text = "Bestand: %d" % total_gold
	_show_loot()
	_show_materials()
	_achievements_label.text = _format_achievements(stats.get("achievements", []))
	_reveal()


func _show_outcome(victory: bool) -> void:
	_title.text = "Sieg!" if victory else "Du bist gefallen"
	_emblem.texture = load(VICTORY_EMBLEM if victory else DEFEAT_EMBLEM)
	if victory:
		_title.remove_theme_color_override("font_color")
	else:
		_title.add_theme_color_override("font_color", DEFEAT_COLOR)


func _reveal() -> void:
	var loot := _get_loot()
	if loot != null and loot.call("is_presenting"):
		await Signal(loot, &"presented")
	if _result_shown:
		show()


func _get_loot() -> Node:
	return get_tree().get_first_node_in_group("boss_loot")


func _show_loot() -> void:
	var loot := _get_loot()
	_loot_panel.hide()
	if loot != null:
		_loot_panel.show_items(loot.call("get_found_items"), loot.call("get_sold_items"))
	_center.offset_right = -SHIFT_BESIDE_LOOT if _loot_panel.visible else 0.0


func _show_materials() -> void:
	var pouch := get_tree().get_first_node_in_group(MaterialPouch.GROUP) as MaterialPouch
	var text := MaterialCatalog.new().describe(pouch.get_gathered()) if pouch != null else ""
	_materials_label.visible = not text.is_empty()
	_materials_label.text = "Gesammelt: " + text


func _describe_result(victory: bool, old_record: int) -> String:
	if RunManager.endless:
		if int(RunManager.elapsed) > old_record:
			return "Neuer Rekord im Endlosmodus!"
		return "Rekord im Endlosmodus: " + TimeFormat.minutes_and_seconds(old_record)
	if not victory:
		return "Dein Run ist vorbei."
	if RunManager.difficulty.rank > 0:
		return "%s (%s)" % [RunManager.map.victory_text, RunManager.difficulty.display_name]
	return RunManager.map.victory_text


func _format_achievements(raw: Variant) -> String:
	var list: Array = []
	if raw is Array:
		list = raw
	if list.is_empty():
		return "Erfolge: —"

	var names := PackedStringArray()
	for entry in list:
		names.append(SHOWN_ACHIEVEMENTS.get(str(entry), str(entry)))
	return "Erfolge: " + ", ".join(names)


func _on_endless_pressed() -> void:
	_result_shown = false
	hide()
	RunManager.start_endless()


func _on_next_run_pressed() -> void:
	get_tree().paused = false
	RunManager.start_run()
	get_tree().reload_current_scene()


func _on_home_pressed() -> void:
	RunManager.abort_run()
	get_tree().change_scene_to_file(HAVEN_SCENE)


func _on_equipment_requested() -> void:
	RunManager.abort_run()
	var hero := CharacterCatalog.new().get_selected_id()
	EquipmentScreen.open_for_hero(get_tree(), hero, MAIN_MENU_SCENE)
