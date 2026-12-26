extends SceneTree

const EXPORT_PLUGIN_PATH: String = "res://addons/godeco-git-version/scripts/version-export-plugin.gd"
const AUTOLOAD_SETTING: String = "autoload/GitVersion"
const AUTOLOAD_VALUE: String = "*res://addons/godeco-git-version/scripts/runtime-version.gd"


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var original_value: Variant = ProjectSettings.get_setting(AUTOLOAD_SETTING, null)
	ProjectSettings.set_setting(AUTOLOAD_SETTING, AUTOLOAD_VALUE)
	var export_plugin: EditorExportPlugin = load(EXPORT_PLUGIN_PATH).new()
	export_plugin._export_begin(PackedStringArray(), false, "", 0)
	if ProjectSettings.has_setting(AUTOLOAD_SETTING):
		_finish(original_value, "GitVersion autoload was not removed for export.")
		return
	export_plugin._export_end()
	if ProjectSettings.get_setting(AUTOLOAD_SETTING, null) != AUTOLOAD_VALUE:
		_finish(original_value, "GitVersion autoload was not restored after export.")
		return
	_finish(original_value)


func _finish(original_value: Variant, error: String = "") -> void:
	ProjectSettings.set_setting(AUTOLOAD_SETTING, original_value)
	if not error.is_empty():
		push_error(error)
		quit(1)
		return
	print("Git version export autoload probe passed.")
	quit()