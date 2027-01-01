extends RefCounted
class_name SiegeReport

const PREPARATION := "Vorbereitung"
const REST := "Pause: Zeit zum Bauen"

var _waves: Node
var _tree: SceneTree


func _init(waves: Node) -> void:
	_waves = waves
	_tree = waves.get_tree()


func get_title() -> String:
	var wave := _waves.get("current_wave") as WaveDefinition
	if wave == null:
		return PREPARATION
	if _waves.call("is_resting"):
		return REST
	var number := int(_waves.get("current_index")) + 1
	var count: int = (_waves.get("waves") as Array).size()
	return "Welle %d/%d: %s" % [number, count, wave.display_name]


func get_outlook() -> String:
	var enemies := "%d Gegner" % EnemyTargeting.get_living_enemies(_tree).size()
	if _waves.call("get_next_wave") == null:
		return "%s · Letzte Welle" % enemies
	var seconds := ceili(float(_waves.call("time_until_next_wave")))
	return "%s · Nächste Welle in %s" % [enemies, TimeFormat.minutes_and_seconds(seconds)]
