extends CanvasLayer

var _site: TurretSite = null
var _gate_box_place: Vector2
var _button_place: Vector2

@onready var _gate_box: Control = $GateBox
@onready var _gate_bar: HealthBar = $GateBox/GateBar
@onready var _build_button: Button = $BuildButton
@onready var _board: TurretBoard = $TurretBoard


func _ready() -> void:
	_build_button.pressed.connect(_on_build_pressed)
	_gate_box_place = _gate_box.position
	_button_place = Vector2(_build_button.offset_top, _build_button.offset_bottom)
	get_viewport().size_changed.connect(_keep_clear_of_notches)
	_keep_clear_of_notches()
	_bind_gate()


func _process(_delta: float) -> void:
	_site = _find_site()
	_build_button.visible = _site != null
	if _site != null:
		_build_button.text = "Turm bauen" if _site.get_turret() == null else "Turm ausbauen"


func _bind_gate() -> void:
	var gate := get_tree().get_first_node_in_group(CityGate.GATE_GROUP) as CityGate
	_gate_box.visible = gate != null
	if gate != null:
		gate.health_changed.connect(_gate_bar.show_health)
		_gate_bar.show_health(gate.health, gate.max_health)


func _find_site() -> TurretSite:
	var hero := get_tree().get_first_node_in_group("player") as Node3D
	if hero == null:
		return null
	for site: TurretSite in get_tree().get_nodes_in_group(TurretSite.GROUP):
		if site.is_in_reach(hero.global_position) and site.is_open():
			return site
	return null


func _on_build_pressed() -> void:
	if _site != null:
		_board.open(_site)


func _keep_clear_of_notches() -> void:
	apply_insets(SafeArea.get_insets(get_viewport().get_visible_rect().size))


func apply_insets(insets: Vector4) -> void:
	_gate_box.position = _gate_box_place + Vector2(insets.x, insets.y)
	_build_button.offset_top = _button_place.x - insets.w
	_build_button.offset_bottom = _button_place.y - insets.w
