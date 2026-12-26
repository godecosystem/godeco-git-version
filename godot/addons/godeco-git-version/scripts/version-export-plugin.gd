@tool
extends EditorExportPlugin

const VERSION_RESOLVER: Script = preload("res://addons/godeco-git-version/scripts/version-resolver.gd")
const VERSION_SETTING: String = "application/config/version"
const ADDON_PREFIX: String = "res://addons/godeco-git-version/"
const AUTOLOAD_SETTING: String = "autoload/GitVersion"
const AUTOLOAD_PATH: String = "res://addons/godeco-git-version/scripts/runtime-version.gd"

var _autoload_value: Variant
var _removed_autoload: bool = false
var _version_value: String
var _had_version_value: bool = false
var _version_overridden: bool = false


func _get_name() -> String:
	return "GitVersionExclusion"


func _export_begin(
	_features: PackedStringArray,
	_is_debug: bool,
	_path: String,
	_flags: int
) -> void:
	_override_version()

	if not ProjectSettings.has_setting(AUTOLOAD_SETTING):
		return
	var configured_value: Variant = ProjectSettings.get_setting(AUTOLOAD_SETTING)
	if not configured_value is String:
		push_error("Git Version: autoload/GitVersion must be a String.")
		return
	var configured_path: String = configured_value.trim_prefix("*")
	if configured_path != AUTOLOAD_PATH:
		return
	_autoload_value = configured_value
	_removed_autoload = true
	ProjectSettings.set_setting(AUTOLOAD_SETTING, null)


func _export_end() -> void:
	if _removed_autoload:
		ProjectSettings.set_setting(AUTOLOAD_SETTING, _autoload_value)
		_autoload_value = null
		_removed_autoload = false
	if _version_overridden:
		if _had_version_value:
			ProjectSettings.set_setting(VERSION_SETTING, _version_value)
		else:
			ProjectSettings.set_setting(VERSION_SETTING, null)
		_version_value = ""
		_had_version_value = false
		_version_overridden = false


func _override_version() -> void:
	_had_version_value = ProjectSettings.has_setting(VERSION_SETTING)
	if _had_version_value:
		var current_value: Variant = ProjectSettings.get_setting(VERSION_SETTING)
		if not current_value is String:
			push_error("Git Version: application/config/version must be a String.")
			return
		_version_value = current_value
	_version_overridden = true
	ProjectSettings.set_setting(VERSION_SETTING, VERSION_RESOLVER.resolve())


func _export_file(path: String, _type: String, _features: PackedStringArray) -> void:
	if path.begins_with(ADDON_PREFIX):
		skip()
