extends PanelContainer

@onready var _title: Label = %MissionTitle
@onready var _status: Label = %MissionStatus

var _board: MissionBoard = null


func _ready() -> void:
	hide()
	_bind_board.call_deferred()


func _process(_delta: float) -> void:
	if visible:
		_status.text = (
			"%d/%d · %s · %s"
			% [
				_board.get_progress(),
				_board.mission.target,
				TimeFormat.minutes_and_seconds(ceili(_board.time_left)),
				_board.mission.get_reward_text()
			]
		)


func _bind_board() -> void:
	_board = get_tree().get_first_node_in_group("mission_board") as MissionBoard
	if _board != null:
		_board.mission_changed.connect(_on_mission_changed)


func _on_mission_changed() -> void:
	visible = _board.mission != null
	if visible:
		_title.text = _board.mission.title
		AudioManager.play_sfx(&"quest_complete", -6.0)
