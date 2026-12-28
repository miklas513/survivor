extends Node

const DSN := "https://key@example.invalid/1"

var _failures: Array[String] = []


func _ready() -> void:
	_expect(ErrorReporter.can_report(DSN, "Windows"), "reports in a normal game")
	_expect(not ErrorReporter.can_report("", "Windows"), "no reports without an address")
	_expect(not ErrorReporter.can_report(DSN, "headless"), "no reports from tests")
	_expect(not SentrySDK.is_enabled(), "Sentry stays off in this test")
	_expect(
		not ProjectSettings.get_setting("sentry/options/auto_init"), "Sentry never starts by itself"
	)
	var options := SentryOptions.new()
	ErrorReporter.configure(options)
	_expect(not options.send_default_pii, "no personal data")
	_expect(not options.attach_log, "no log file")
	_expect(not options.attach_screenshot, "no screenshots")
	var tags: Dictionary = ErrorReporter.get_run_tags()
	_expect(tags.map == "cursed_forest", "map tag is %s" % tags.map)
	_expect(tags.has("hero") and tags.has("difficulty"), "hero and difficulty tags")
	if _failures.is_empty():
		print("TEST_ERROR_REPORTER OK")
	else:
		push_error("TEST_ERROR_REPORTER FAILED: " + ", ".join(_failures))
	get_tree().quit(0 if _failures.is_empty() else 1)


func _expect(condition: bool, message: String) -> void:
	if not condition:
		_failures.append(message)
