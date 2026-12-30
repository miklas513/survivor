extends Node

const BACK_GROUP := &"back_buttons"


func _ready() -> void:
	get_window().go_back_requested.connect(go_back)


func go_back() -> void:
	var target := find_target()
	if target != null:
		target.pressed.emit()
	elif get_tree().current_scene != null:
		get_tree().quit()


func find_target() -> Button:
	var target: Button = null
	for button: Button in get_tree().get_nodes_in_group(BACK_GROUP):
		if button.is_visible_in_tree():
			target = button
	return target
