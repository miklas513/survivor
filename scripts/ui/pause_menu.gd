extends CanvasLayer

const MAIN_MENU_SCENE := "res://scenes/main_menu/main_menu.tscn"

@onready var _overview_panel: PanelContainer = $Center/Columns/OverviewPanel
@onready var _overview: UpgradeOverview = %UpgradeOverview
@onready var _resume_button: Button = $Center/Columns/Panel/VBox/Buttons/ResumeButton
@onready var _restart_button: Button = $Center/Columns/Panel/VBox/Buttons/RestartButton
@onready var _main_menu_button: Button = $Center/Columns/Panel/VBox/Buttons/MainMenuButton


func _ready() -> void:
	_resume_button.pressed.connect(_on_resume_pressed)
	_restart_button.pressed.connect(_on_restart_pressed)
	_main_menu_button.pressed.connect(_on_main_menu_pressed)
	RunManager.run_started.connect(_on_run_started)
	RunManager.run_ended.connect(_on_run_finished)
	RunManager.run_won.connect(_on_run_finished)
	hide()


func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed("pause"):
		return
	toggle()
	get_viewport().set_input_as_handled()


func toggle() -> void:
	if visible:
		close()
	else:
		open()


func open() -> void:
	if visible or not RunManager.run_active or get_tree().paused:
		return
	get_tree().paused = true
	_show_upgrades()
	show()
	_release_touch_controls()
	_resume_button.grab_focus()


func _show_upgrades() -> void:
	var system := get_tree().get_first_node_in_group("upgrade_system")
	_overview_panel.visible = system != null
	if system != null:
		_overview.show_upgrades(system)


func close() -> void:
	if not visible:
		return
	_release_touch_controls()
	hide()
	get_tree().paused = false


func _release_touch_controls() -> void:
	var controls := get_tree().get_first_node_in_group("touch_controls")
	if controls != null and controls.has_method("release"):
		controls.call("release")


func _on_resume_pressed() -> void:
	close()


func _leave_run() -> void:
	if RunManager.run_active and RunManager.endless:
		SaveManager.complete_run(RunManager.get_run_stats())
	RunManager.abort_run()


func _on_restart_pressed() -> void:
	_leave_run()
	get_tree().reload_current_scene()


func _on_main_menu_pressed() -> void:
	_leave_run()
	get_tree().change_scene_to_file(MAIN_MENU_SCENE)


func _on_run_started() -> void:
	hide()


func _on_run_finished(_stats: Dictionary) -> void:
	hide()
