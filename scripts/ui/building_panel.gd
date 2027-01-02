extends Control
class_name BuildingPanel

signal build_wanted(building: CityBuildingDefinition)
signal closed

const PERCENT := 100.0

var building: CityBuildingDefinition

var _city: City
var _materials := MaterialCatalog.new()

@onready var _card: PanelContainer = %Card
@onready var _name_label: Label = %NameLabel
@onready var _level_label: Label = %LevelLabel
@onready var _description_label: Label = %DescriptionLabel
@onready var _effect_label: Label = %EffectLabel
@onready var _storage_label: Label = %StorageLabel
@onready var _storage_bar: ProgressBar = %StorageBar
@onready var _hint_label: Label = %HintLabel
@onready var _price: VBoxContainer = %Price
@onready var _build_button: Button = %BuildButton
@onready var _close_button: Button = %CloseButton


func _ready() -> void:
	_build_button.pressed.connect(func() -> void: build_wanted.emit(building))
	_close_button.pressed.connect(close)
	$Shade.pressed.connect(close)


func open(new_building: CityBuildingDefinition, city: City) -> void:
	building = new_building
	_city = city
	refresh()
	show()
	_choose_side()
	focus()


func close() -> void:
	hide()
	closed.emit()


func focus() -> void:
	(_close_button if _build_button.disabled else _build_button).grab_focus()


func refresh() -> void:
	var level := _city.get_level(building)
	_name_label.text = building.display_name
	_level_label.text = "Stufe %d von %d" % [level, building.max_level]
	_description_label.text = building.description
	_effect_label.text = _describe_effect(level)
	_hint_label.text = _describe_next_step(level)
	_hint_label.visible = not _hint_label.text.is_empty()
	_show_price()
	refresh_storage()
	_build_button.text = "Ausbauen" if level > 0 else "Bauen"
	if _city.is_complete(building):
		_build_button.text = "Maximal"
	_build_button.disabled = not _city.can_build(building)


func refresh_storage() -> void:
	var storage := _city.get_storage(building)
	_storage_label.visible = storage > 0
	_storage_bar.visible = storage > 0
	if storage > 0:
		var waiting := _city.get_waiting(building)
		_storage_label.text = "Im Lager: %d von %d" % [waiting, storage]
		_storage_bar.max_value = storage
		_storage_bar.value = waiting


func _choose_side() -> void:
	var is_on_the_right := building.tap_area.get_center().x > TownFrame.PICTURE_SIZE.x * 0.5
	_card.size_flags_horizontal = (
		Control.SIZE_SHRINK_BEGIN if is_on_the_right else Control.SIZE_SHRINK_END
	)


func _show_price() -> void:
	for child in _price.get_children():
		_price.remove_child(child)
		child.queue_free()
	if not _city.is_complete(building):
		_price.add_child(PriceTag.new(_city.get_price(building), _materials))


func _describe_effect(level: int) -> String:
	var next := _describe_level(level + 1)
	if level == 0:
		return "Stufe 1: %s" % next
	var now := "Jetzt: %s" % _describe_level(level)
	return now if _city.is_complete(building) else "%s\nDanach: %s" % [now, next]


func _describe_level(level: int) -> String:
	if building.produced != null:
		var amount := _city.get_hourly_amount_at(building, level)
		return "%s %s je Stunde" % [_format(amount), building.produced.display_name]
	if building.storage_hours_per_level > 0.0:
		var hours := City.BASE_STORAGE_HOURS + building.storage_hours_per_level * level
		return "%d Stunden Lager" % hours
	var speed := building.speed_per_level * (level - building.start_level)
	if building.speed_per_level > 0.0:
		return "Betriebe %d %% schneller" % roundi(speed * PERCENT)
	return "%d %% billiger" % roundi(building.smithy_discount_per_level * level * PERCENT)


func _format(amount: float) -> String:
	if is_equal_approx(amount, roundf(amount)):
		return str(roundi(amount))
	return ("%.1f" % amount).replace(".", ",")


func _describe_next_step(level: int) -> String:
	if not _city.is_unlocked(building):
		return "Baue zuerst das Flaggschiff auf Stufe %d aus." % building.needed_castle_level
	var unlocked := _city.buildings.filter(
		func(other: CityBuildingDefinition) -> bool:
			return building.id == City.CASTLE and other.needed_castle_level == level + 1
	)
	if not unlocked.is_empty():
		return "Nächste Stufe schaltet frei: %s" % unlocked[0].display_name
	if level == 0:
		return ""
	var next_look := building.get_next_look_level(level)
	return "Neues Aussehen ab Stufe %d" % next_look if next_look > 0 else ""
