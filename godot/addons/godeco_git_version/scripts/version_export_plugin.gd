@tool
extends EditorExportPlugin

const Resolver = preload("res://addons/godeco_git_version/scripts/version_resolver.gd")
const Builder = preload("res://addons/godeco_git_version/scripts/version_builder.gd")
const VERSION_SETTING: String = "application/config/version"
const ADDON_PREFIX: String = "res://addons/godeco_git_version/"
const AUTOLOAD_SETTING: String = "autoload/GodecoGitVersion"
const AUTOLOAD_PATH: String = "res://addons/godeco_git_version/scripts/runtime_version.gd"

var _original_values: Dictionary = {}
var _absent_settings: PackedStringArray = []


func _get_name() -> String:
	return "GitVersionExclusion"


func _export_begin(
	features: PackedStringArray,
	is_debug: bool,
	_path: String,
	_flags: int
) -> void:
	_override_version(features, is_debug)

	if not ProjectSettings.has_setting(AUTOLOAD_SETTING):
		return
	var configured_value: Variant = ProjectSettings.get_setting(AUTOLOAD_SETTING)
	if not configured_value is String:
		push_error("Git Version: autoload/GodecoGitVersion must be a String.")
		return
	var configured_path: String = configured_value.trim_prefix("*")
	if configured_path == AUTOLOAD_PATH:
		_override_setting(AUTOLOAD_SETTING, null)


func _export_end() -> void:
	for setting: String in _original_values:
		ProjectSettings.set_setting(setting, _original_values[setting])
	for setting: String in _absent_settings:
		ProjectSettings.set_setting(setting, null)
	_original_values.clear()
	_absent_settings.clear()


func _override_version(features: PackedStringArray, is_debug: bool) -> void:
	var config := Builder.load_config()
	if config == null:
		return
	var info := Resolver.resolve_info()
	if info == null:
		return
	var build: String = "debug" if is_debug else "release"
	var full_version: String = Builder.format_version(info, config, build, Builder.export_platform(features))
	if full_version.is_empty():
		return
	if not is_debug and not info.has_tag:
		push_warning("Git Version: release export has no version tag; using 0.0.0.")
	elif not is_debug and info.distance > 0:
		push_warning("Git Version: release export is %d commits past version tag v%s." % [
			info.distance, info.version,
		])
	if not is_debug and info.dirty:
		push_warning("Git Version: release export uses a dirty worktree.")
	_override_setting(VERSION_SETTING, info.version)
	_override_setting(Builder.FULL_VERSION_SETTING, full_version)


func _override_setting(setting: String, value: Variant) -> void:
	if ProjectSettings.has_setting(setting):
		_original_values[setting] = ProjectSettings.get_setting(setting)
	else:
		_absent_settings.append(setting)
	ProjectSettings.set_setting(setting, value)


func _export_file(path: String, _type: String, _features: PackedStringArray) -> void:
	var config_path: Variant = Builder.config_path_value()
	if path.begins_with(ADDON_PREFIX) or (config_path is String and path == config_path):
		skip()
