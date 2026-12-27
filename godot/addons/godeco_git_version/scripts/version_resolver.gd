@tool
class_name GodecoGitVersionResolver
extends RefCounted

const VERSION_SETTING: String = "application/config/version"
const DESCRIBE_PATTERN: String = "^v(\\d+\\.\\d+\\.\\d+)-(\\d+)-g([0-9a-f]+)(-dirty)?$"
const UNTAGGED_PATTERN: String = "^([0-9a-f]{4,64})(-dirty)?$"


class GodecoVersionInfo extends RefCounted:
	var version: String = "0.0.0"
	var commit: String = ""
	var distance: int = 0
	var dirty: bool = false
	var has_tag: bool = false


static func resolve_info() -> GodecoVersionInfo:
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
		var tagged: GodecoVersionInfo = parse_info(output[0].strip_edges(), true)
		if tagged != null:
			return tagged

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
		var untagged: GodecoVersionInfo = parse_info(output[0].strip_edges(), false)
		if untagged != null:
			return untagged
	push_error("Git Version: could not resolve a Git commit for the project.")
	return null


static func parse_info(description: String, tagged: bool) -> GodecoVersionInfo:
	var regex := RegEx.new()
	var pattern: String = DESCRIBE_PATTERN if tagged else UNTAGGED_PATTERN
	if regex.compile(pattern) != OK:
		push_error("Git Version: could not compile the Git description pattern.")
		return null
	var result := regex.search(description)
	if result == null:
		return null
	var info := GodecoVersionInfo.new()
	info.has_tag = tagged
	if tagged:
		info.version = result.get_string(1)
		info.distance = result.get_string(2).to_int()
		info.commit = result.get_string(3)
		info.dirty = not result.get_string(4).is_empty()
	else:
		info.commit = result.get_string(1)
		info.dirty = not result.get_string(2).is_empty()
	return info


static func resolve() -> String:
	var info: GodecoVersionInfo = resolve_info()
	if info == null:
		return String(ProjectSettings.get_setting(VERSION_SETTING, "0.0.0"))
	return _legacy_version(info)


static func parse_untagged(description: String) -> String:
	var info: GodecoVersionInfo = parse_info(description, false)
	return _legacy_version(info) if info != null else ""


static func parse_describe(description: String) -> String:
	var info: GodecoVersionInfo = parse_info(description, true)
	return _legacy_version(info) if info != null else ""


static func _legacy_version(info: GodecoVersionInfo) -> String:
	if info.has_tag and info.distance == 0 and not info.dirty:
		return info.version
	var metadata: String = info.commit + (".dirty" if info.dirty else "")
	if info.has_tag:
		return "%s-dev.%d+%s" % [info.version, info.distance, metadata]
	return "0.0.0-dev+%s" % metadata
