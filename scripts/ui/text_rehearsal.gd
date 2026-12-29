extends Node
class_name TextRehearsal

signal finished

const LETTERS := "ABCDEFGHIJKLMNOPQRSTUVWXYZÄÖÜabcdefghijklmnopqrstuvwxyzäöüß0123456789.,:!?·%/()+-„“"
const FRAMES := 2
const BARELY_DRAWN := 0.008

var _screen: CanvasItem = null
var _texts: Dictionary[Label, String] = {}
var _frames_left: int = FRAMES


func _init(screen: CanvasItem) -> void:
	_screen = screen


func _ready() -> void:
	for label: Label in _screen.find_children("*", "Label", true, false):
		_texts[label] = label.text
		label.text = LETTERS
	_screen.modulate.a = BARELY_DRAWN


func _process(_delta: float) -> void:
	_frames_left -= 1
	if _frames_left > 0:
		return
	_screen.modulate.a = 1.0
	for label in _texts:
		if label.text == LETTERS:
			label.text = _texts[label]
	finished.emit()
	queue_free()
