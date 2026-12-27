extends CanvasLayer
## Shows the run summary after death or victory and offers a fresh start.

const HAVEN_SCENE := "res://scenes/haven/haven.tscn"

@onready var _title: Label = $Center/Panel/VBox/Title
@onready var _subtitle: Label = $Center/Panel/VBox/Subtitle
@onready var _time_label: Label = $Center/Panel/VBox/StatsBox/TimeLabel
@onready var _kills_label: Label = $Center/Panel/VBox/StatsBox/KillsLabel
@onready var _level_label: Label = $Center/Panel/VBox/StatsBox/LevelLabel
@onready var _gold_label: Label = $Center/Panel/VBox/StatsBox/GoldLabel
@onready var _total_gold_label: Label = $Center/Panel/VBox/StatsBox/TotalGoldLabel
@onready var _achievements_label: Label = $Center/Panel/VBox/StatsBox/AchievementsLabel
@onready var _next_run_button: Button = $Center/Panel/VBox/NextRunButton
@onready var _home_button: Button = $Center/Panel/VBox/HomeButton

var _result_shown: bool = false


func _ready() -> void:
	RunManager.run_started.connect(_on_run_started)
	RunManager.run_ended.connect(_on_run_ended)
	RunManager.run_won.connect(_on_run_won)
	_next_run_button.pressed.connect(_on_next_run_pressed)
	_home_button.pressed.connect(_on_home_pressed)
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

	var reward := int(stats.get("gold", 0))
	var total_gold := SaveManager.complete_run(stats)
	CharacterCatalog.new().refresh_unlocks()
	_title.text = "Sieg!" if victory else "Du bist gefallen"
	_subtitle.text = "Der Waldkönig ist gefallen." if victory else "Dein Run ist vorbei."
	var seconds := int(stats.get("time", 0.0))
	_time_label.text = "Zeit: %02d:%02d" % [seconds / 60, seconds % 60]
	_kills_label.text = "Kills: %d" % int(stats.get("kills", 0))
	_level_label.text = "Level: %d" % int(stats.get("level", 1))
	_gold_label.text = "Gold: +%d" % reward
	_total_gold_label.text = "Bestand: %d" % total_gold
	_achievements_label.text = _format_achievements(stats.get("achievements", []))
	show()


func _format_achievements(raw: Variant) -> String:
	var list: Array = []
	if raw is Array:
		list = raw
	if list.is_empty():
		return "Erfolge: —"

	var names := PackedStringArray()
	for entry in list:
		names.append(str(entry))
	return "Erfolge: " + ", ".join(names)


func _on_next_run_pressed() -> void:
	get_tree().paused = false
	RunManager.start_run()
	get_tree().reload_current_scene()


func _on_home_pressed() -> void:
	RunManager.abort_run()
	get_tree().change_scene_to_file(HAVEN_SCENE)
