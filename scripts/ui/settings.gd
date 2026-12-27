extends Control

const MAIN_MENU_SCENE := "res://scenes/main_menu/main_menu.tscn"
const TouchControls := preload("res://scripts/ui/touch_controls.gd")

@onready var _back_button: Button = $Margin/Root/Header/BackButton
@onready var _master_slider: HSlider = $Margin/Root/Scroll/Content/AudioPanel/Audio/MasterSlider
@onready var _master_value_label: Label = $Margin/Root/Scroll/Content/AudioPanel/Audio/MasterRow/MasterValueLabel
@onready var _music_slider: HSlider = $Margin/Root/Scroll/Content/AudioPanel/Audio/MusicSlider
@onready var _music_value_label: Label = $Margin/Root/Scroll/Content/AudioPanel/Audio/MusicRow/MusicValueLabel
@onready var _sfx_slider: HSlider = $Margin/Root/Scroll/Content/AudioPanel/Audio/SfxSlider
@onready var _sfx_value_label: Label = $Margin/Root/Scroll/Content/AudioPanel/Audio/SfxRow/SfxValueLabel
@onready var _mute_check: CheckButton = $Margin/Root/Scroll/Content/AudioPanel/Audio/MuteCheck
@onready var _controls_panel: PanelContainer = $Margin/Root/Scroll/Content/ControlsPanel
@onready var _touch_check: CheckButton = $Margin/Root/Scroll/Content/ControlsPanel/Controls/TouchCheck
@onready var _message_label: Label = $Margin/Root/MessageLabel
@onready var _save_timer: Timer = $SaveTimer


func _ready() -> void:
	get_tree().paused = false
	_back_button.pressed.connect(_on_back_pressed)
	_master_slider.value_changed.connect(_on_master_changed)
	_music_slider.value_changed.connect(_on_music_changed)
	_sfx_slider.value_changed.connect(_on_sfx_changed)
	_mute_check.toggled.connect(_on_mute_toggled)
	_touch_check.toggled.connect(_on_touch_toggled)
	# Mobile always shows the touch controls, so the switch only makes sense on desktop.
	_controls_panel.visible = not TouchControls.is_mobile()
	_save_timer.timeout.connect(save_settings)
	SaveManager.audio_settings_changed.connect(_refresh_from_save)
	_refresh_from_save()
	AudioManager.apply_saved_settings()
	_back_button.grab_focus()


func set_master_volume(value: float) -> void:
	_master_slider.set_value_no_signal(clampf(value, 0.0, 1.0))
	_on_master_changed(_master_slider.value)
	save_settings()


func set_music_volume(value: float) -> void:
	_music_slider.set_value_no_signal(clampf(value, 0.0, 1.0))
	_on_music_changed(_music_slider.value)
	save_settings()


func set_sfx_volume(value: float) -> void:
	_sfx_slider.set_value_no_signal(clampf(value, 0.0, 1.0))
	_on_sfx_changed(_sfx_slider.value)
	save_settings()


func set_muted(value: bool) -> void:
	_mute_check.set_pressed_no_signal(value)
	_on_mute_toggled(value)


func save_settings() -> void:
	_save_timer.stop()
	SaveManager.set_audio_settings(
		_master_slider.value,
		_sfx_slider.value,
		_mute_check.button_pressed,
		_music_slider.value,
	)
	_message_label.text = "Gespeichert."


func get_master_slider() -> HSlider:
	return _master_slider


func get_music_slider() -> HSlider:
	return _music_slider


func get_sfx_slider() -> HSlider:
	return _sfx_slider


func get_mute_check() -> CheckButton:
	return _mute_check


func get_touch_check() -> CheckButton:
	return _touch_check


func get_master_value_text() -> String:
	return _master_value_label.text


func get_music_value_text() -> String:
	return _music_value_label.text


func get_sfx_value_text() -> String:
	return _sfx_value_label.text


func get_status_text() -> String:
	return _message_label.text


func _refresh_from_save() -> void:
	_master_slider.set_value_no_signal(SaveManager.get_master_volume())
	_music_slider.set_value_no_signal(SaveManager.get_music_volume())
	_sfx_slider.set_value_no_signal(SaveManager.get_sfx_volume())
	_mute_check.set_pressed_no_signal(SaveManager.is_audio_muted())
	_touch_check.set_pressed_no_signal(SaveManager.is_touch_controls_on_desktop())
	_update_labels()


func _update_labels() -> void:
	_master_value_label.text = _format_percent(_master_slider.value)
	_music_value_label.text = _format_percent(_music_slider.value)
	_sfx_value_label.text = _format_percent(_sfx_slider.value)


func _format_percent(value: float) -> String:
	return "%d %%" % roundi(clampf(value, 0.0, 1.0) * 100.0)


func _on_master_changed(value: float) -> void:
	AudioManager.set_master_volume(value)
	_update_labels()
	_save_timer.start()


func _on_music_changed(value: float) -> void:
	AudioManager.set_music_volume(value)
	_update_labels()
	_save_timer.start()


func _on_sfx_changed(value: float) -> void:
	AudioManager.set_sfx_volume(value)
	_update_labels()
	_save_timer.start()


func _on_mute_toggled(pressed: bool) -> void:
	AudioManager.set_muted(pressed)
	save_settings()


func _on_touch_toggled(pressed: bool) -> void:
	SaveManager.set_touch_controls_on_desktop(pressed)
	_message_label.text = "Gespeichert."


func _on_back_pressed() -> void:
	save_settings()
	get_tree().change_scene_to_file(MAIN_MENU_SCENE)
