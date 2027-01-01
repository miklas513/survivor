extends CanvasLayer
class_name TurretBoard

const CARD_SIZE := Vector2(310.0, 0.0)
const BUTTON_SIZE := Vector2(230.0, 52.0)
const NAME_SIZE := 22
const TEXT_SIZE := 15

var _yard := TurretYard.new()
var _materials := MaterialCatalog.new()
var _site: TurretSite = null
var _buttons: Dictionary[StringName, Button] = {}

@onready var _gold_label: Label = %GoldLabel
@onready var _stock: MaterialStock = %Stock
@onready var _cards: HBoxContainer = %Cards
@onready var _back_button: Button = %BackButton


func _ready() -> void:
	_back_button.pressed.connect(close)
	hide()


func _input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("pause"):
		close()
		get_viewport().set_input_as_handled()


func open(site: TurretSite) -> void:
	if visible or get_tree().paused or not site.is_open():
		return
	_site = site
	get_tree().paused = true
	get_tree().call_group("touch_controls", "release")
	_refresh()
	show()
	_back_button.grab_focus()


func close() -> void:
	if not visible:
		return
	hide()
	get_tree().paused = false


func get_button(turret: StringName) -> Button:
	return _buttons.get(turret)


func _refresh() -> void:
	_gold_label.text = "Gold: %d" % SaveManager.get_gold()
	_stock.refresh()
	_buttons.clear()
	for card in _cards.get_children():
		_cards.remove_child(card)
		card.queue_free()
	for turret in _yard.definitions:
		_cards.add_child(_create_card(turret))


func _create_card(turret: TurretDefinition) -> PanelContainer:
	var column := CardBuilder.create_column(8)
	var medallion := CardBuilder.create_medallion(turret.icon)
	medallion.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	column.add_child(medallion)
	column.add_child(_create_line(turret.display_name, NAME_SIZE, CardBuilder.ACCENT_COLOR))
	column.add_child(_create_line(_describe_level(turret), TEXT_SIZE, CardBuilder.VALUE_COLOR))
	var text := _create_line(turret.description, TEXT_SIZE, CardBuilder.DESCRIPTION_COLOR)
	text.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_child(text)
	_add_prices(column, turret)
	column.add_child(_create_button(turret))
	var card := CardBuilder.create_card(column)
	card.custom_minimum_size = CARD_SIZE
	return card


func _create_line(text: String, font_size: int, color: Color) -> Label:
	var line := CardBuilder.create_paragraph(text, font_size, color)
	line.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return line


func _describe_level(turret: TurretDefinition) -> String:
	var next := _yard.get_next_level(_site.id, turret)
	if _yard.is_complete(_site.id, turret):
		return "Stufe %d · %d Schaden" % [turret.max_level, roundi(turret.get_damage(next - 1))]
	if next == TurretYard.FIRST_LEVEL:
		return "Stufe 1 · %d Schaden" % roundi(turret.get_damage(next))
	var damage := [roundi(turret.get_damage(next - 1)), roundi(turret.get_damage(next))]
	return "Stufe %d → %d · %d → %d Schaden" % ([next - 1, next] + damage)


func _add_prices(column: VBoxContainer, turret: TurretDefinition) -> void:
	if _yard.is_complete(_site.id, turret):
		return
	column.add_child(PriceTag.new(_yard.get_price(_site.id, turret), _materials))
	var refund := _yard.get_refund(_site.id, turret)
	if refund.gold == 0:
		return
	var back := "Du bekommst zurück: %d Gold · %s"
	var text := back % [refund.gold, _materials.describe(refund.materials)]
	column.add_child(_create_line(text, TEXT_SIZE, CardBuilder.SUCCESS_COLOR))


func _create_button(turret: TurretDefinition) -> Button:
	var button := CardBuilder.create_button(BUTTON_SIZE)
	button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	button.text = _name_action(turret)
	button.disabled = not _yard.can_build(_site.id, turret)
	button.pressed.connect(_on_build_pressed.bind(turret))
	_buttons[turret.id] = button
	return button


func _name_action(turret: TurretDefinition) -> String:
	if _yard.is_complete(_site.id, turret):
		return "Maximal"
	var standing := _yard.get_turret(_site.id)
	if standing == null:
		return "Bauen"
	return "Ausbauen" if standing == turret else "Umbauen"


func _on_build_pressed(turret: TurretDefinition) -> void:
	if not _yard.build(_site.id, turret):
		return
	AudioManager.play_sfx(&"level_up")
	_site.show_turret()
	_refresh()
	_back_button.grab_focus()
