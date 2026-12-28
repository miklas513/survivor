extends PanelContainer

const SHOW_SECONDS := 3.0
const FADE_SECONDS := 0.4

var _tween: Tween = null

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
	_icon.texture = icon
	_name_label.text = title
	_description_label.text = text
	AudioManager.play_sfx(&"quest_complete", -2.0)
	modulate.a = 0.0
	show()
	if _tween != null:
		_tween.kill()
	_tween = create_tween()
	_tween.tween_property(self, "modulate:a", 1.0, FADE_SECONDS)
	_tween.tween_interval(SHOW_SECONDS)
	_tween.tween_property(self, "modulate:a", 0.0, FADE_SECONDS)
	_tween.tween_callback(hide)
