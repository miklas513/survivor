extends RefCounted
class_name Parchment

const INK := Color(0.13, 0.075, 0.035)
const FADED_INK := Color(0.18, 0.105, 0.05)
const RED_INK := Color(0.38, 0.03, 0.015)
const GREEN_INK := Color(0.05, 0.19, 0.035)
const SHEETS: Array[StringName] = [&"ParchmentPanel", &"TornParchmentPanel", &"WornParchmentPanel"]
const SEAL: Texture2D = preload("res://assets/menu/seal.webp")
const SEAL_SIZE := Vector2(60.0, 60.0)


static func get_sheet(number: int) -> StringName:
	return SHEETS[number % SHEETS.size()]


static func create_seal() -> TextureRect:
	var seal := TextureRect.new()
	seal.texture = SEAL
	seal.custom_minimum_size = SEAL_SIZE
	seal.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	seal.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	seal.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return seal
