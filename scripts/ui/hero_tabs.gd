extends HBoxContainer

signal hero_chosen(hero_id: StringName)

const TAB_SIZE := Vector2(150.0, 60.0)
const PORTRAIT_WIDTH := 40
const FONT_SIZE := 14

var _tabs: Dictionary[StringName, Button] = {}


func show_heroes(heroes: Array[CharacterDefinition], chosen: StringName) -> void:
	var group := ButtonGroup.new()
	for hero in heroes:
		var tab := _create_tab(hero, group)
		add_child(tab)
		_tabs[hero.id] = tab
		tab.button_pressed = hero.id == chosen
		tab.pressed.connect(hero_chosen.emit.bind(hero.id))


func set_caption(hero_id: StringName, text: String) -> void:
	_tabs[hero_id].text = text


func get_tab(hero_id: StringName) -> Button:
	return _tabs.get(hero_id)


func _create_tab(hero: CharacterDefinition, group: ButtonGroup) -> Button:
	var tab := CardBuilder.create_button(TAB_SIZE)
	tab.name = String(hero.id)
	tab.toggle_mode = true
	tab.button_group = group
	tab.icon = hero.icon
	tab.alignment = HORIZONTAL_ALIGNMENT_LEFT
	tab.add_theme_constant_override("icon_max_width", PORTRAIT_WIDTH)
	tab.add_theme_font_size_override("font_size", FONT_SIZE)
	return tab
