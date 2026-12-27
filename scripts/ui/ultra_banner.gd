extends PanelContainer

const SHOW_SECONDS := 3.0
const FADE_SECONDS := 0.4

@onready var _icon: TextureRect = %UltraIcon
@onready var _name_label: Label = %UltraName
@onready var _description_label: Label = %UltraDescription


func _ready() -> void:
	hide()
	_connect_to_upgrades.call_deferred()


func _connect_to_upgrades() -> void:
	var system := get_tree().get_first_node_in_group("upgrade_system")
	if system != null:
		system.connect("ultra_unlocked", _announce)


func _announce(ultra: UltraWeaponDefinition) -> void:
	_icon.texture = ultra.icon
	_name_label.text = "Ultra-Waffe: %s" % ultra.display_name
	_description_label.text = ultra.description
	AudioManager.play_sfx(&"quest_complete", -2.0)
	modulate.a = 0.0
	show()
	var tween := create_tween()
	tween.tween_property(self, "modulate:a", 1.0, FADE_SECONDS)
	tween.tween_interval(SHOW_SECONDS)
	tween.tween_property(self, "modulate:a", 0.0, FADE_SECONDS)
	tween.tween_callback(hide)
