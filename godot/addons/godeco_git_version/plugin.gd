@tool
extends EditorPlugin

const VersionExportPlugin := preload("res://addons/godeco_git_version/scripts/version_export_plugin.gd")
const VersionBuilder := preload("res://addons/godeco_git_version/scripts/version_builder.gd")
const AUTOLOAD_NAME: String = "GodecoGitVersion"
const AUTOLOAD_PATH: String = "res://addons/godeco_git_version/scripts/runtime_version.gd"

var _export_plugin: EditorExportPlugin


func _enter_tree() -> void:
	if not ProjectSettings.has_setting(VersionBuilder.CONFIG_PATH_SETTING):
		ProjectSettings.set_setting(VersionBuilder.CONFIG_PATH_SETTING, VersionBuilder.config_path_value())
	ProjectSettings.set_initial_value(VersionBuilder.CONFIG_PATH_SETTING, VersionBuilder.DEFAULT_CONFIG_PATH)
	ProjectSettings.add_property_info({
		"name": VersionBuilder.CONFIG_PATH_SETTING,
		"type": TYPE_STRING,
		"hint": PROPERTY_HINT_FILE,
		"hint_string": "*.tres,*.res",
	})
	if not ProjectSettings.has_setting("autoload/%s" % AUTOLOAD_NAME):
		add_autoload_singleton(AUTOLOAD_NAME, AUTOLOAD_PATH)
	_export_plugin = VersionExportPlugin.new()
	add_export_plugin(_export_plugin)


func _exit_tree() -> void:
	if _export_plugin != null:
		remove_export_plugin(_export_plugin)
		_export_plugin = null
	var autoload_setting: String = "autoload/%s" % AUTOLOAD_NAME
	if ProjectSettings.has_setting(autoload_setting):
		var configured_value: Variant = ProjectSettings.get_setting(autoload_setting)
		if not configured_value is String:
			push_error("Git Version: autoload/GodecoGitVersion must be a String.")
			return
		var configured_path: String = configured_value.trim_prefix("*")
		if configured_path == AUTOLOAD_PATH:
			remove_autoload_singleton(AUTOLOAD_NAME)
