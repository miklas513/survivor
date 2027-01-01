extends Control

const MAIN_MENU_SCENE := "res://scenes/main_menu/main_menu.tscn"
const BARRACKS_SCENE := "res://scenes/barracks/barracks.tscn"
const BUILD_BUTTON_SIZE := Vector2(128.0, 46.0)
const TROOPS_BUTTON_SIZE := Vector2(128.0, 48.0)
const ICON_SIZE := Vector2(72.0, 72.0)
const STORAGE_BAR_SIZE := Vector2(0.0, 12.0)
const PERCENT := 100.0

var _city := City.new()
var _materials := MaterialCatalog.new()
var _build_buttons: Dictionary[StringName, Button] = {}
var _troops_buttons: Dictionary[StringName, Button] = {}
var _storage_labels: Dictionary[StringName, Label] = {}
var _storage_bars: Dictionary[StringName, ProgressBar] = {}

@onready var _gold_label: Label = %GoldLabel
@onready var _back_button: Button = %BackButton
@onready var _stock: MaterialStock = %Stock
@onready var _buildings: GridContainer = %Buildings
@onready var _collect_button: Button = %CollectButton
@onready var _message: Label = %MessageLabel


func _ready() -> void:
	get_tree().paused = false
	_back_button.pressed.connect(_on_back_pressed)
	_collect_button.pressed.connect(_on_collect_pressed)
	$WorkTimer.timeout.connect(_show_work)
	_refresh()
	_back_button.grab_focus()


func get_build_button(id: StringName) -> Button:
	return _build_buttons.get(id)


func get_troops_button(id: StringName) -> Button:
	return _troops_buttons.get(id)


func _refresh() -> void:
	_gold_label.text = "Gold: %d" % SaveManager.get_gold()
	_stock.refresh()
	for child in _buildings.get_children():
		_buildings.remove_child(child)
		child.queue_free()
	_build_buttons.clear()
	_troops_buttons.clear()
	_storage_labels.clear()
	_storage_bars.clear()
	for building in _city.buildings:
		_buildings.add_child(_create_card(building))
	_show_work()


func _create_card(building: CityBuildingDefinition) -> PanelContainer:
	var medallion := CardBuilder.create_medallion(building.icon)
	medallion.custom_minimum_size = ICON_SIZE
	var row := CardBuilder.create_row(12)
	row.add_child(medallion)
	row.add_child(_create_info(building))
	row.add_child(_create_orders(building))
	var card := CardBuilder.create_compact_card(row)
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return card


func _create_info(building: CityBuildingDefinition) -> VBoxContainer:
	var level := _city.get_level(building)
	var info := CardBuilder.create_column(3)
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var title := building.display_name
	if level > 0:
		title += " · Stufe %d" % level
	info.add_child(CardBuilder.create_colored_label(title, 18, CardBuilder.ACCENT_COLOR))
	info.add_child(
		CardBuilder.create_paragraph(building.description, 14, CardBuilder.DESCRIPTION_COLOR)
	)
	info.add_child(
		CardBuilder.create_paragraph(_describe_effect(building), 14, CardBuilder.VALUE_COLOR)
	)
	if building.produced != null and level > 0:
		_add_storage(building, info)
	if not _city.is_complete(building):
		info.add_child(PriceTag.new(_city.get_price(building), _materials))
	return info


func _add_storage(building: CityBuildingDefinition, info: VBoxContainer) -> void:
	var label := CardBuilder.create_colored_label("", 14, CardBuilder.SUCCESS_COLOR)
	var bar := ProgressBar.new()
	bar.custom_minimum_size = STORAGE_BAR_SIZE
	bar.show_percentage = false
	bar.max_value = _city.get_storage(building)
	_storage_labels[building.id] = label
	_storage_bars[building.id] = bar
	info.add_child(label)
	info.add_child(bar)


func _create_orders(building: CityBuildingDefinition) -> VBoxContainer:
	var orders := CardBuilder.create_column(8)
	orders.alignment = BoxContainer.ALIGNMENT_CENTER
	orders.add_child(_create_build_button(building))
	if building.has_soldiers() and _city.get_level(building) > 0:
		orders.add_child(_create_troops_button(building))
	return orders


func _create_troops_button(building: CityBuildingDefinition) -> Button:
	var button := CardBuilder.create_button(TROOPS_BUTTON_SIZE)
	button.text = "Truppen"
	button.pressed.connect(_on_troops_pressed)
	_troops_buttons[building.id] = button
	return button


func _create_build_button(building: CityBuildingDefinition) -> Button:
	var button := CardBuilder.create_button(BUILD_BUTTON_SIZE)
	button.text = "Ausbauen" if _city.get_level(building) > 0 else "Bauen"
	if _city.is_complete(building):
		button.text = "Maximal"
	button.disabled = not _city.can_build(building)
	button.pressed.connect(_on_build_pressed.bind(building))
	_build_buttons[building.id] = button
	return button


func _describe_effect(building: CityBuildingDefinition) -> String:
	var level := _city.get_level(building)
	var now := _describe_level(building, level)
	if _city.is_complete(building):
		return now
	var next := _describe_level(building, level + 1)
	return "Stufe 1: %s" % next if level == 0 else "%s, danach %s" % [now, next]


func _describe_level(building: CityBuildingDefinition, level: int) -> String:
	if building.produced != null:
		var amount := building.hourly_amount_per_level * level
		return "%d %s je Stunde" % [amount, building.produced.display_name]
	if building.storage_hours_per_level > 0.0:
		var hours := City.BASE_STORAGE_HOURS + building.storage_hours_per_level * level
		return "%d Stunden Lager" % hours
	if building.has_soldiers():
		return "%d Soldaten der Stufe %d" % [building.get_soldier_count(level), level]
	return "%d %% billiger" % roundi(building.smithy_discount_per_level * level * PERCENT)


func _show_work() -> void:
	var total := 0
	for building in _city.buildings:
		if not _storage_bars.has(building.id):
			continue
		var waiting := _city.get_waiting(building)
		var storage := _city.get_storage(building)
		total += waiting
		_storage_bars[building.id].value = waiting
		_storage_labels[building.id].text = "Im Lager: %d von %d" % [waiting, storage]
	_collect_button.disabled = total == 0


func _on_collect_pressed() -> void:
	var collected := _city.collect_all()
	if collected.is_empty():
		return
	_message.text = "Eingesammelt: %s" % _materials.describe(collected)
	AudioManager.play_sfx(&"xp_pickup")
	_refresh()
	_back_button.grab_focus()


func _on_build_pressed(building: CityBuildingDefinition) -> void:
	if not _city.build(building):
		return
	_message.text = "%s ist jetzt Stufe %d." % [building.display_name, _city.get_level(building)]
	AudioManager.play_sfx(&"level_up")
	_refresh()
	var button := get_build_button(building.id)
	if button.disabled:
		_back_button.grab_focus()
	else:
		button.grab_focus()


func _on_troops_pressed() -> void:
	get_tree().change_scene_to_file(BARRACKS_SCENE)


func _on_back_pressed() -> void:
	get_tree().change_scene_to_file(MAIN_MENU_SCENE)
