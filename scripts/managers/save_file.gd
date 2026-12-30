extends RefCounted
class_name SaveFile

const BACKUP_SUFFIX := ".bak"
const DAMAGED_SUFFIX := ".damaged"
const UNFINISHED_SUFFIX := ".tmp"
const END_SECTION := "end"
const END_KEY := "complete"
const END_MARK := "complete=true"
const VERSIONS_WITHOUT_END_MARK: Array[String] = ["version=0", "version=1"]

var _path: String


func _init(path: String) -> void:
	_path = path


func exists() -> bool:
	return FileAccess.file_exists(_path) or FileAccess.file_exists(_path + BACKUP_SUFFIX)


func read() -> ConfigFile:
	var saved := _read_complete(_path)
	if saved != null:
		return saved
	_set_damaged_file_aside()
	var backup := _read_complete(_path + BACKUP_SUFFIX)
	if backup != null:
		push_warning("SaveFile: %s is missing or damaged, using its backup" % _path)
	return backup


func write(content: ConfigFile) -> Error:
	content.set_value(END_SECTION, END_KEY, true)
	var unfinished := _path + UNFINISHED_SUFFIX
	var error := content.save(unfinished)
	if error != OK:
		return error
	if _read_complete(unfinished) == null:
		return ERR_FILE_CANT_WRITE
	if FileAccess.file_exists(_path):
		error = DirAccess.rename_absolute(_path, _path + BACKUP_SUFFIX)
		if error != OK:
			return error
	return DirAccess.rename_absolute(unfinished, _path)


func _set_damaged_file_aside() -> void:
	if not FileAccess.file_exists(_path):
		return
	var error := DirAccess.rename_absolute(_path, _path + DAMAGED_SUFFIX)
	if error != OK:
		push_warning("SaveFile: could not set %s aside (%s)" % [_path, error_string(error)])


func _read_complete(path: String) -> ConfigFile:
	if not FileAccess.file_exists(path):
		return null
	var text := FileAccess.get_file_as_string(path)
	if not _is_complete(text):
		return null
	var content := ConfigFile.new()
	return content if content.parse(text) == OK else null


func _is_complete(text: String) -> bool:
	if text.strip_edges().ends_with(END_MARK):
		return true
	var lines := text.split("\n")
	return VERSIONS_WITHOUT_END_MARK.any(func(version: String) -> bool: return version in lines)
