extends PanelContainer

const SHOW_SECONDS := 3.0
const FADE_SECONDS := 0.4
const SECONDS_PER_LETTER := 0.05

var _waiting: Array[Dictionary] = []

@onready var _icon: TextureRect = %UltraIcon
@onready var _name_label: Label = %UltraName
@onready var _description_label: Label = %UltraDescription


func _ready() -> void:
	hide()
	_connect_to_upgrades.call_deferred()


func _connect_to_upgrades() -> void:
	var system := get_tree().get_first_node_in_group("upgrade_system")
	if system != null:
		system.connect("ultra_unlocked", _announce_ultra)


func _announce_ultra(ultra: UltraWeaponDefinition) -> void:
	announce(ultra.icon, "Ultra-Waffe: %s" % ultra.display_name, ultra.description)


func announce(icon: Texture2D, title: String, text: String) -> void:
	_waiting.append({"icon": icon, "title": title, "text": text})
	if not visible:
		_show_next()


func _show_next() -> void:
	if _waiting.is_empty():
		hide()
		return
	var message: Dictionary = _waiting.pop_front()
	_icon.texture = message.icon
	_name_label.text = message.title
	_description_label.text = message.text
	AudioManager.play_sfx(&"quest_complete", -2.0)
	modulate.a = 0.0
	show()
	var tween := create_tween()
	tween.tween_property(self, "modulate:a", 1.0, FADE_SECONDS)
	tween.tween_interval(_reading_seconds(message.text))
	tween.tween_property(self, "modulate:a", 0.0, FADE_SECONDS)
	tween.tween_callback(_show_next)


func _reading_seconds(text: String) -> float:
	return maxf(SHOW_SECONDS, text.length() * SECONDS_PER_LETTER)
