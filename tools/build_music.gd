extends SceneTree

const Composer := preload("res://tools/music/composer.gd")
const MUSIC_DIRECTORY := "res://assets/audio/music"
const FADE_SECONDS := 0.05
const COMBAT_TEMPO := 92.0
const MENU_TEMPO := 72.0
const COMBAT_SECTIONS: Array[Dictionary] = [
	{"chords": ["Dm", "Dm", "Bb", "C", "Dm", "Dm", "Gm", "A"], "drums": "pulse", "harp": 0},
	{
		"chords": ["Dm", "F", "C", "Gm", "Dm", "F", "C", "Dm"],
		"drums": "march",
		"harp": 1,
		"melody":
		[
			[69, 0, 3], [72, 3, 1], [72, 4, 2], [69, 6, 2], [67, 8, 3], [64, 11, 1], [62, 12, 4],
			[69, 16, 3], [74, 19, 1], [72, 20, 4], [67, 24, 2], [64, 26, 2], [65, 28, 3.5]
		],
	},
	{"chords": ["Bb", "C", "Dm", "Dm", "Bb", "C", "Am", "Dm"], "drums": "gallop", "harp": 3},
	{"chords": ["Dm", "Bb", "Gm", "Am", "Dm", "Bb", "Gm", "Dm"], "drums": "none", "harp": 2},
	{
		"chords": ["Gm", "Dm", "Gm", "A", "Bb", "F", "Gm", "Dm"],
		"drums": "pulse",
		"melody":
		[
			[70, 0, 3], [69, 3, 1], [69, 4, 4], [74, 8, 2], [70, 10, 2], [69, 12, 4],
			[70, 16, 2], [74, 18, 2], [72, 20, 4], [70, 24, 2], [67, 26, 2], [69, 28, 3.5]
		],
	},
	{"chords": ["Dm", "C", "Bb", "A", "Dm", "C", "Bb", "Dm"], "drums": "march", "harp": 3},
	{"chords": ["F", "C", "Dm", "Bb", "F", "C", "Gm", "Dm"], "drums": "pulse", "harp": 1},
	{"chords": ["Dm", "Am", "Bb", "F", "Gm", "Dm", "Am", "Dm"], "drums": "none"},
]
const MENU_SECTIONS: Array[Dictionary] = [
	{"chords": ["Dm", "Bb", "F", "C", "Dm", "Bb", "Gm", "Dm"], "drums": "none", "harp": 2},
	{
		"chords": ["Dm", "F", "Gm", "Dm", "Bb", "F", "C", "Dm"],
		"drums": "none",
		"harp": 0,
		"melody":
		[
			[69, 0, 4], [72, 4, 3], [69, 7, 1], [70, 8, 3], [67, 11, 1], [69, 12, 4],
			[74, 16, 4], [72, 20, 4], [67, 24, 3], [64, 27, 1], [65, 28, 3.5]
		],
	},
	{"chords": ["Gm", "Dm", "Bb", "F", "Gm", "Dm", "Am", "Dm"], "drums": "none"},
	{"chords": ["F", "C", "Dm", "Am", "Bb", "F", "Gm", "Dm"], "drums": "none", "harp": 1},
	{
		"chords": ["Bb", "F", "Gm", "Dm", "Bb", "C", "Dm", "Dm"],
		"drums": "none",
		"melody":
		[[65, 0, 4], [69, 4, 4], [70, 8, 4], [69, 12, 4], [74, 16, 4], [72, 20, 4], [69, 24, 7]],
	},
]


func _init() -> void:
	_build_track("combat", COMBAT_SECTIONS, COMBAT_TEMPO)
	_build_track("menu", MENU_SECTIONS, MENU_TEMPO)
	quit()


func _build_track(track_name: String, sections: Array[Dictionary], tempo: float) -> void:
	var composer := Composer.new(tempo)
	var playlist := AudioStreamPlaylist.new()
	playlist.stream_count = sections.size()
	playlist.shuffle = true
	playlist.fade_time = FADE_SECONDS
	for index in sections.size():
		var path := "%s/%s_%d.res" % [MUSIC_DIRECTORY, track_name, index + 1]
		_save(_compress(composer.compose(sections[index], index + 1)), path)
		playlist.set_list_stream(index, load(path))
	_save(playlist, "%s/%s_theme.tres" % [MUSIC_DIRECTORY, track_name])


func _compress(plain: AudioStreamWAV) -> AudioStreamWAV:
	var path := "user://section.wav"
	plain.save_to_wav(path)
	return AudioStreamWAV.load_from_file(path, {"compress/mode": 2})


func _save(resource: Resource, path: String) -> void:
	var error := ResourceSaver.save(resource, path)
	if error != OK:
		push_error("build_music: cannot save %s (error %d)" % [path, error])
