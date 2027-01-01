extends CanvasLayer

var _player: Node = null
var _boss: Node = null
var _base_offsets: Dictionary = {}

@onready var _hp_box: Control = $HPBox
@onready var _hp_bar: HealthBar = $HPBox/HPBar
@onready var _timer_panel: Panel = $TimerPanel
@onready var _timer_label: Label = $TimerLabel
@onready var _current_wave_label: Label = $CurrentWaveLabel
@onready var _wave_label: Label = $WaveLabel
@onready var _kills_label: Label = $KillsLabel
@onready var _gold_label: Label = $GoldLabel
@onready var _pause_button: Button = $PauseButton
@onready var _minimap: Minimap = $Minimap
@onready var _material_counter: MaterialCounter = $MaterialCounter
@onready var _xp_bar: ProgressBar = $XPBar
@onready var _level_label: Label = $LevelLabel
@onready var _boss_box: Control = $BossBox
@onready var _boss_name: Label = $BossBox/BossName
@onready var _boss_bar: ProgressBar = $BossBox/BossBar
@onready var _quest_label: Label = $QuestLabel
@onready var _mission_panel: PanelContainer = $MissionPanel
@onready var _dash_indicator: DashIndicator = $DashIndicator


func _ready() -> void:
	RunManager.xp_changed.connect(_on_xp_changed)
	RunManager.level_changed.connect(_on_level_changed)
	RunManager.elapsed_changed.connect(_on_elapsed_changed)
	RunManager.kills_changed.connect(_on_kills_changed)
	RunManager.gold_changed.connect(_on_gold_changed)
	QuestManager.quests_changed.connect(_on_quests_changed)
	_pause_button.pressed.connect(_on_pause_pressed)

	_bind_player()
	_bind_wave_manager()
	_bind_boss()

	_on_xp_changed(RunManager.xp, RunManager.xp_to_next)
	_on_level_changed(RunManager.level)
	_on_elapsed_changed(RunManager.elapsed)
	_on_kills_changed(RunManager.kills)
	_on_gold_changed(RunManager.gold)
	_on_quests_changed()
	get_viewport().size_changed.connect(_on_viewport_size_changed)
	call_deferred("_apply_safe_area")
	_hide_dash_with_touch_controls.call_deferred()


func _hide_dash_with_touch_controls() -> void:
	var controls := get_tree().get_first_node_in_group("touch_controls") as CanvasLayer
	_dash_indicator.visible = controls == null or not controls.visible


func _process(_delta: float) -> void:
	if not is_instance_valid(_player):
		_bind_player()
	if not is_instance_valid(_boss):
		_bind_boss()


func _bind_player() -> void:
	_player = get_tree().get_first_node_in_group("player")
	if _player == null:
		return
	if _player.has_signal("health_changed"):
		_player.connect("health_changed", Callable(self, "_on_health_changed"))
		var current: float = float(_player.get("health"))
		var maximum: float = float(_player.get("max_health"))
		_on_health_changed(current, maximum)


func _bind_wave_manager() -> void:
	var wave_manager := get_tree().get_first_node_in_group("wave_manager")
	if wave_manager == null:
		return
	if wave_manager.has_signal("wave_started"):
		var on_wave := Callable(self, "_on_wave_started")
		if not wave_manager.is_connected("wave_started", on_wave):
			wave_manager.connect("wave_started", on_wave)
	var current_wave := wave_manager.get("current_wave") as WaveDefinition
	if current_wave != null:
		_on_wave_started(current_wave, int(wave_manager.get("current_index")))


func _bind_boss() -> void:
	_boss = get_tree().get_first_node_in_group("boss")
	if _boss == null:
		_boss_box.hide()
		return

	if _boss.has_signal("health_changed"):
		var on_health := Callable(self, "_on_boss_health_changed")
		if not _boss.is_connected("health_changed", on_health):
			_boss.connect("health_changed", on_health)

	var boss_name: Variant = _boss.get("display_name")
	_boss_name.text = str(boss_name) if boss_name != null else "Boss"
	var current: Variant = _boss.get("health")
	var maximum: Variant = _boss.get("max_health")
	if current != null and maximum != null:
		_on_boss_health_changed(float(current), float(maximum))
	_boss_box.show()

	if not _boss.tree_exiting.is_connected(_on_boss_removed):
		_boss.tree_exiting.connect(_on_boss_removed, CONNECT_ONE_SHOT)


func _on_boss_health_changed(current: float, maximum: float) -> void:
	_boss_bar.max_value = maxf(1.0, maximum)
	_boss_bar.value = clampf(current, 0.0, _boss_bar.max_value)
	_boss_box.show()


func _on_boss_removed() -> void:
	_boss = null
	_boss_box.hide()


func _on_wave_started(wave: WaveDefinition, _index: int) -> void:
	var suffix := ""
	match wave.wave_kind:
		WaveDefinition.KIND_ELITE:
			suffix = " — Elite!"
		WaveDefinition.KIND_MINIBOSS:
			suffix = " — Mini-Boss!"
		WaveDefinition.KIND_BOSS:
			suffix = " — Boss!"
	_current_wave_label.text = "Aktuelle Welle: %s%s" % [wave.display_name, suffix]


func _on_health_changed(current: float, maximum: float) -> void:
	_hp_bar.show_health(current, maximum)


func _on_xp_changed(current: float, needed: float) -> void:
	_xp_bar.max_value = maxf(needed, 1.0)
	_xp_bar.value = current


func _on_level_changed(new_level: int) -> void:
	_level_label.text = "Lv %d" % new_level


func _on_elapsed_changed(seconds: float) -> void:
	_timer_label.text = TimeFormat.minutes_and_seconds(int(seconds))
	_update_wave_label()


func _update_wave_label() -> void:
	if RunManager.map.is_defence:
		_report_siege()
		return
	if RunManager.endless:
		_current_wave_label.text = "Endlosmodus"
		_wave_label.text = "Gegner: %d %% Leben" % roundi(RunManager.get_health_factor() * 100.0)
		return
	if RunManager.map.is_expedition():
		var left := ceili(RunManager.get_expedition_time_left())
		_wave_label.text = "Heimkehr in %s" % TimeFormat.minutes_and_seconds(left)
		return
	var wave_manager := get_tree().get_first_node_in_group("wave_manager")
	if wave_manager == null:
		_wave_label.text = ""
		return

	var next_wave := wave_manager.call("get_next_wave") as WaveDefinition
	if next_wave != null:
		var remaining := int(ceil(float(wave_manager.call("time_until_next_wave"))))
		_wave_label.text = (
			"Nächste Welle: %s in %s"
			% [
				next_wave.display_name,
				TimeFormat.minutes_and_seconds(remaining),
			]
		)
		return

	var current_wave := wave_manager.get("current_wave") as WaveDefinition
	if current_wave != null:
		_wave_label.text = "Letzte Welle: %s" % current_wave.display_name
	else:
		_wave_label.text = ""


func _report_siege() -> void:
	var waves := get_tree().get_first_node_in_group("wave_manager")
	if waves == null:
		return
	var report := SiegeReport.new(waves)
	_current_wave_label.text = report.get_title()
	_wave_label.text = report.get_outlook()


func _on_kills_changed(kills: int) -> void:
	_kills_label.text = "Kills: %d" % kills


func _on_gold_changed(gold: int) -> void:
	_gold_label.text = "Gold: +%d" % gold


func _on_quests_changed() -> void:
	_quest_label.text = QuestManager.get_tracker_text()
	_quest_label.visible = not (_quest_label.text.is_empty() or RunManager.map.is_defence)


func _on_pause_pressed() -> void:
	var menu := get_tree().get_first_node_in_group("pause_menu")
	if menu != null and menu.has_method("open"):
		menu.call("open")


func _on_viewport_size_changed() -> void:
	call_deferred("_apply_safe_area")


func _apply_safe_area() -> void:
	if _base_offsets.is_empty():
		_capture_base_offsets()

	_apply_insets(SafeArea.get_insets(get_viewport().get_visible_rect().size))


func _apply_insets(insets: Vector4) -> void:
	_shift_offsets(_hp_box, insets.x, insets.y)
	_shift_offsets(_quest_label, insets.x, insets.y)
	_shift_offsets(_mission_panel, insets.x, insets.y)
	_shift_offsets(_timer_panel, 0.0, insets.y)
	_shift_offsets(_timer_label, 0.0, insets.y)
	_shift_offsets(_current_wave_label, 0.0, insets.y)
	_shift_offsets(_wave_label, 0.0, insets.y)
	_shift_offsets(_boss_box, 0.0, insets.y)
	_shift_offsets(_kills_label, -insets.z, insets.y)
	_shift_offsets(_gold_label, -insets.z, insets.y)
	_shift_offsets(_pause_button, -insets.z, insets.y)
	_shift_offsets(_minimap, -insets.z, insets.y)
	_shift_offsets(_material_counter, -insets.z, insets.y)
	_shift_offsets(_xp_bar, 0.0, -insets.w)
	_shift_offsets(_level_label, 0.0, -insets.w)
	_shift_offsets(_dash_indicator, -insets.z, -insets.w)


func _capture_base_offsets() -> void:
	for control in [
		_hp_box,
		_quest_label,
		_mission_panel,
		_timer_panel,
		_timer_label,
		_current_wave_label,
		_wave_label,
		_boss_box,
		_kills_label,
		_gold_label,
		_pause_button,
		_minimap,
		_material_counter,
		_xp_bar,
		_level_label,
		_dash_indicator,
	]:
		_base_offsets[control] = Vector4(
			control.offset_left,
			control.offset_top,
			control.offset_right,
			control.offset_bottom,
		)


func _shift_offsets(control: Control, x: float, y: float) -> void:
	var base: Vector4 = _base_offsets[control]
	control.offset_left = base.x + x
	control.offset_top = base.y + y
	control.offset_right = base.z + x
	control.offset_bottom = base.w + y
