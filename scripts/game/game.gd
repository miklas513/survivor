extends Node3D


func _ready() -> void:
	RunManager.start_run()
	QuestManager.start_run()
	var player := get_tree().get_first_node_in_group("player")
	CharacterCatalog.new().apply_to_player(player)
	PermanentUpgradeCatalog.new().apply_to_player(player)
