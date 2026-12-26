@tool
extends EditorExportPlugin

const ADDON_PREFIX: String = "res://addons/godeco-git-version/"
const AUTOLOAD_SETTING: String = "autoload/GitVersion"
const AUTOLOAD_PATH: String = "res://addons/godeco-git-version/scripts/runtime-version.gd"

var _autoload_value: Variant
var _removed_autoload: bool = false


func _get_name() -> String:
	return "GitVersionExclusion"


func _export_begin(
	_features: PackedStringArray,
	_is_debug: bool,
	_path: String,
	_flags: int
) -> void:
	if not ProjectSettings.has_setting(AUTOLOAD_SETTING):
		return
	var configured_path: String = String(ProjectSettings.get_setting(AUTOLOAD_SETTING)).trim_prefix("*")
	if configured_path != AUTOLOAD_PATH:
		return
	_autoload_value = ProjectSettings.get_setting(AUTOLOAD_SETTING)
	_removed_autoload = true
	ProjectSettings.set_setting(AUTOLOAD_SETTING, null)


func _export_end() -> void:
	if not _removed_autoload:
		return
	ProjectSettings.set_setting(AUTOLOAD_SETTING, _autoload_value)
	_autoload_value = null
	_removed_autoload = false


func _export_file(path: String, _type: String, _features: PackedStringArray) -> void:
	if path.begins_with(ADDON_PREFIX):
		skip()
