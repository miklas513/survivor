extends HBoxContainer
class_name ChoiceRow

signal chosen(index: int)

const VARIATION := &"SlotButton"

var _group := ButtonGroup.new()


func add_choice(button_size: Vector2) -> Button:
	var button := CardBuilder.create_button(button_size)
	button.theme_type_variation = VARIATION
	button.toggle_mode = true
	button.button_group = _group
	button.button_pressed = get_child_count() == 0
	button.pressed.connect(chosen.emit.bind(get_child_count()))
	add_child(button)
	return button
