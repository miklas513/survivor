extends Node3D


func _ready() -> void:
	RunManager.start_run()
	QuestManager.start_run()
	var player := get_tree().get_first_node_in_group("player")
	var characters := CharacterCatalog.new()
	characters.apply_to_player(player)
	var start_weapon := characters.get_selected_definition().start_weapon
	get_tree().call_group("upgrade_system", "grant", start_weapon)
	PermanentUpgradeCatalog.new().apply_to_player(player)
