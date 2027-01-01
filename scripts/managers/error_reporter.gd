extends Node

const DSN_SETTING := "sentry/options/dsn"
const HEADLESS_DISPLAY := "headless"


func _ready() -> void:
	RunManager.run_started.connect(_on_run_started)
	if not can_report(ProjectSettings.get_setting(DSN_SETTING, ""), DisplayServer.get_name()):
		return
	SentrySDK.init(configure)


func configure(options: SentryOptions) -> void:
	options.send_default_pii = false
	options.attach_log = false


func can_report(dsn: String, display: String) -> bool:
	return not dsn.is_empty() and display != HEADLESS_DISPLAY


func report_unexpected_exit(last_state: String) -> void:
	if SentrySDK.is_enabled():
		SentrySDK.capture_message(
			"Last session ended unexpectedly: %s" % last_state, SentrySDK.LEVEL_ERROR
		)


func get_run_tags() -> Dictionary:
	return {
		"map": str(RunManager.map.id),
		"hero": str(SaveManager.get_selected_character()),
		"difficulty": str(RunManager.difficulty.id),
	}


func _on_run_started() -> void:
	var tags := get_run_tags()
	for key: String in tags:
		SentrySDK.set_tag(key, tags[key])
