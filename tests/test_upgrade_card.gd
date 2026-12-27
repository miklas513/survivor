extends Node

const UPGRADE_DIRECTORY := "res://data/upgrades"
const CARD_SCENE := preload("res://scenes/ui/upgrade_card.tscn")

var _failures: Array[String] = []


func _ready() -> void:
	var definitions: Array[UpgradeDefinition] = []
	definitions.assign(ResourceDirectory.load_of_type(UPGRADE_DIRECTORY, UpgradeDefinition))
	for definition in definitions:
		_check_card(definition)
	_check_icons_differ(definitions)
	_check_category_colors()
	_check_level_text()

	if _failures.is_empty():
		print("TEST_UPGRADE_CARD OK cards=", definitions.size())
	else:
		push_error("TEST_UPGRADE_CARD FAILED: " + ", ".join(_failures))


func _check_card(definition: UpgradeDefinition) -> void:
	var card := _create_card(definition, 2)
	_expect(definition.icon != null, "%s has an icon" % definition.id)
	_expect(
		_label(card, "NameLabel") == definition.display_name, "%s shows its name" % definition.id
	)
	_expect(
		_label(card, "DescriptionLabel") == definition.description,
		"%s shows its description" % definition.id
	)
	var steps := card.get_node("%LevelSteps").get_child_count()
	_expect(steps == definition.max_level, "%s shows one step per level" % definition.id)
	card.free()


func _check_icons_differ(definitions: Array[UpgradeDefinition]) -> void:
	var icons := {}
	for definition in definitions:
		icons[definition.icon] = true
	_expect(icons.size() == definitions.size(), "every upgrade has its own icon")


func _check_category_colors() -> void:
	var weapon := _create_card(load("res://data/upgrades/fireball.tres"), 1)
	var passive := _create_card(load("res://data/upgrades/vitality.tres"), 1)
	_expect(_label(weapon, "CategoryLabel") == "WAFFE", "weapons are labelled in German")
	_expect(_label(passive, "CategoryLabel") == "PASSIV", "passives are labelled in German")
	_expect(weapon.accent_color != passive.accent_color, "weapons and passives differ in colour")
	weapon.free()
	passive.free()


func _check_level_text() -> void:
	var unlocked := _create_card(load("res://data/upgrades/fireball.tres"), 1)
	var improved := _create_card(load("res://data/upgrades/fireball.tres"), 3)
	_expect(_label(unlocked, "LevelLabel") == "Neu!", "a first level is marked as new")
	_expect(_label(improved, "LevelLabel") == "Stufe 3 von 5", "later levels show their number")
	unlocked.free()
	improved.free()


func _create_card(definition: UpgradeDefinition, next_level: int) -> UpgradeCard:
	var card := CARD_SCENE.instantiate() as UpgradeCard
	add_child(card)
	card.show_upgrade(definition, next_level)
	return card


func _label(card: UpgradeCard, node_name: String) -> String:
	return (card.get_node("%" + node_name) as Label).text


func _expect(condition: bool, description: String) -> void:
	if not condition:
		_failures.append(description)
