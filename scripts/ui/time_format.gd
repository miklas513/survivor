extends RefCounted
class_name TimeFormat

const SECONDS_PER_MINUTE := 60


static func minutes_and_seconds(total_seconds: int) -> String:
	var seconds := maxi(0, total_seconds)
	return "%02d:%02d" % [seconds / SECONDS_PER_MINUTE, seconds % SECONDS_PER_MINUTE]
