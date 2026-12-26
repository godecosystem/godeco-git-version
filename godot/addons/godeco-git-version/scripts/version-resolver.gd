@tool
class_name GitVersionResolver
extends RefCounted

const VERSION_SETTING: String = "application/config/version"
const DESCRIBE_PATTERN: String = "^v(\\d+\\.\\d+\\.\\d+)-(\\d+)-g([0-9a-f]+)(-dirty)?$"
const UNTAGGED_PATTERN: String = "^([0-9a-f]{4,64})(-dirty)?$"


static func resolve() -> String:
	var output: Array[String] = []
	var exit_code: int = OS.execute(
		"git",
		[
			"-C", ProjectSettings.globalize_path("res://"),
			"describe", "--tags", "--match", "v[0-9]*", "--long", "--dirty",
		],
		output,
		true
	)
	if exit_code == 0 and not output.is_empty():
		var parsed: String = parse_describe(output[0].strip_edges())
		if not parsed.is_empty():
			return parsed

	output.clear()
	exit_code = OS.execute(
		"git",
		[
			"-C", ProjectSettings.globalize_path("res://"),
			"describe", "--always", "--exclude", "*", "--dirty",
		],
		output,
		true
	)
	if exit_code == 0 and not output.is_empty():
		var parsed: String = parse_untagged(output[0].strip_edges())
		if not parsed.is_empty():
			return parsed
	return String(ProjectSettings.get_setting(VERSION_SETTING, "0.0.0"))


static func parse_untagged(description: String) -> String:
	var regex := RegEx.new()
	if regex.compile(UNTAGGED_PATTERN) != OK:
		push_error("Git Version: could not compile the untagged version pattern.")
		return ""
	var result := regex.search(description)
	if result == null:
		return ""
	var dirty_suffix: String = ".dirty" if not result.get_string(2).is_empty() else ""
	return "0.0.0-dev+%s%s" % [result.get_string(1), dirty_suffix]


static func parse_describe(description: String) -> String:
	var regex := RegEx.new()
	if regex.compile(DESCRIBE_PATTERN) != OK:
		push_error("Git Version: could not compile the tagged version pattern.")
		return ""
	var result := regex.search(description)
	if result == null:
		return ""

	var version: String = result.get_string(1)
	var distance: int = result.get_string(2).to_int()
	var commit: String = result.get_string(3)
	var dirty: bool = not result.get_string(4).is_empty()
	if distance == 0 and not dirty:
		return version

	var metadata: String = commit
	if dirty:
		metadata += ".dirty"
	return "%s-dev.%d+%s" % [version, distance, metadata]
