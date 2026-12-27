extends RefCounted

const Instrument := preload("res://tools/music/instrument.gd")
const SectionMixer := preload("res://tools/music/section_mixer.gd")
const BEATS_PER_BAR := 4
const CHORDS := {
	"Dm": [50, 57, 62, 65],
	"Bb": [46, 58, 62, 65],
	"F": [41, 57, 60, 65],
	"C": [48, 55, 60, 64],
	"Gm": [43, 55, 58, 62],
	"Am": [45, 57, 60, 64],
	"A": [45, 57, 61, 64],
}
const HARP_ORDERS: Array[Array] = [
	[0, 1, 2, 3, 2, 1, 2, 1],
	[0, 2, 1, 3, 1, 2, 1, 2],
	[0, -1, 2, -1, 3, -1, 1, -1],
	[-1, 1, 2, 3, -1, 3, 2, 1],
]
const DRUM_BEATS := {
	"march": [0.0, 1.5, 2.0, 3.0],
	"pulse": [0.0, 2.0],
	"gallop": [0.0, 0.75, 1.5, 2.0, 3.5],
	"none": [],
}
const PAD_GAIN := 0.16
const BASS_GAIN := 0.3
const HARP_GAIN := 0.24
const FLUTE_GAIN := 0.2
const DRUM_GAIN := 0.5
const SHAKER_GAIN := 0.05

var _pad := Instrument.new([1.0, 0.45, 0.22, 0.1, 0.05], 0.9, 1.1, 0.0).with_detune(0.0022)
var _bass := Instrument.new([1.0, 0.35, 0.08], 0.03, 0.25, 0.7)
var _harp := Instrument.new([1.0, 0.4, 0.2, 0.1], 0.006, 0.5, 2.6)
var _flute := Instrument.new([1.0, 0.16, 0.06], 0.14, 0.35, 0.1).with_detune(0.0012)
var _beat: float


func _init(beats_per_minute: float) -> void:
	_beat = 60.0 / beats_per_minute


func compose(section: Dictionary, random_seed: int) -> AudioStreamWAV:
	var bar := _beat * BEATS_PER_BAR
	var chords: Array = section.chords
	var mixer := SectionMixer.new(bar * chords.size(), random_seed)
	for index in chords.size():
		var keys: Array = CHORDS[chords[index]]
		_add_harmony(mixer, keys, bar * index)
		if section.has("harp"):
			_add_harp(mixer, keys, HARP_ORDERS[section.harp], bar * index)
		_add_rhythm(mixer, DRUM_BEATS[section.drums], bar * index)
	for note: Array in section.get("melody", []):
		mixer.add_note(_flute, note[0], note[1] * _beat, note[2] * _beat, FLUTE_GAIN)
	return mixer.finish()


func _add_harmony(mixer: SectionMixer, keys: Array, start: float) -> void:
	var bar := _beat * BEATS_PER_BAR
	for key: int in keys.slice(1):
		mixer.add_note(_pad, key, start, bar - _pad.attack * 0.5, PAD_GAIN)
	mixer.add_note(_bass, keys[0], start, bar * 0.9, BASS_GAIN)


func _add_harp(mixer: SectionMixer, keys: Array, order: Array, start: float) -> void:
	for index in order.size():
		if order[index] < 0:
			continue
		var key: int = keys[order[index]] + 12
		mixer.add_note(_harp, key, start + index * _beat * 0.5, _beat, HARP_GAIN)


func _add_rhythm(mixer: SectionMixer, beats: Array, start: float) -> void:
	for beat: float in beats:
		var accent := 1.0 if is_zero_approx(beat) else 0.6
		mixer.add_drum(start + beat * _beat, DRUM_GAIN * accent)
	if beats.is_empty():
		return
	for half_beat in BEATS_PER_BAR:
		mixer.add_shaker(start + (half_beat + 0.5) * _beat, SHAKER_GAIN)
