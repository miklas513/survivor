extends Control

const MAIN_MENU_SCENE := "res://scenes/main_menu/main_menu.tscn"

var _city := City.new()
var _materials := MaterialCatalog.new()

@onready var _town: CityView = $Town
@onready var _panel: BuildingPanel = $BuildingPanel
@onready var _gold_label: Label = %GoldLabel
@onready var _back_button: Button = %BackButton
@onready var _stock: MaterialStock = %Stock
@onready var _collect_button: Button = %CollectButton
@onready var _message: Label = %MessageLabel


func _ready() -> void:
	get_tree().paused = false
	_back_button.pressed.connect(_on_back_pressed)
	_collect_button.pressed.connect(_on_collect_pressed)
	_town.building_chosen.connect(_on_building_chosen)
	_panel.build_wanted.connect(_on_build_wanted)
	_panel.closed.connect(_on_panel_closed)
	$WorkTimer.timeout.connect(_show_work)
	resized.connect(_arrange)
	_arrange()
	_town.open(_city)
	_refresh()
	_town.get_plot(City.CASTLE).place.grab_focus()


func choose(id: StringName) -> void:
	_town.get_plot(id).place.pressed.emit()


func _arrange() -> void:
	_town.fit_into(size, SafeArea.get_insets(size))


func _refresh() -> void:
	_gold_label.text = "Gold: %d" % SaveManager.get_gold()
	_stock.refresh()
	_town.show_state(_city)
	_show_work()


func _show_work() -> void:
	_collect_button.disabled = _city.buildings.all(
		func(building: CityBuildingDefinition) -> bool: return _city.get_waiting(building) == 0
	)
	if _panel.visible:
		_panel.refresh_storage()


func _on_collect_pressed() -> void:
	var collected := _city.collect_all()
	if collected.is_empty():
		return
	_message.text = "Eingesammelt: %s" % _materials.describe(collected)
	AudioManager.play_sfx(&"xp_pickup")
	_refresh()
	_back_button.grab_focus()


func _on_building_chosen(building: CityBuildingDefinition) -> void:
	_panel.open(building, _city)


func _on_build_wanted(building: CityBuildingDefinition) -> void:
	if not _city.build(building):
		return
	_message.text = "%s ist jetzt Stufe %d." % [building.display_name, _city.get_level(building)]
	AudioManager.play_sfx(&"level_up")
	_refresh()
	_panel.refresh()
	_panel.focus()


func _on_panel_closed() -> void:
	_town.get_plot(_panel.building.id).place.grab_focus()


func _on_back_pressed() -> void:
	get_tree().change_scene_to_file(MAIN_MENU_SCENE)
