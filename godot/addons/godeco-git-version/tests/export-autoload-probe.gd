extends SceneTree

const EXPORT_PLUGIN_PATH: String = "res://addons/godeco-git-version/scripts/version-export-plugin.gd"
const RESOLVER_PATH: String = "res://addons/godeco-git-version/scripts/version-resolver.gd"
const AUTOLOAD_SETTING: String = "autoload/GitVersion"
const AUTOLOAD_VALUE: String = "*res://addons/godeco-git-version/scripts/runtime-version.gd"
const OTHER_AUTOLOAD_VALUE: String = "*res://other-runtime.gd"
const VERSION_SETTING: String = "application/config/version"
const ORIGINAL_TEST_VERSION: String = "9.9.9"


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var original_value: Variant = ProjectSettings.get_setting(AUTOLOAD_SETTING, null)
	var original_version: Variant = ProjectSettings.get_setting(VERSION_SETTING, null)
	ProjectSettings.set_setting(AUTOLOAD_SETTING, AUTOLOAD_VALUE)
	ProjectSettings.set_setting(VERSION_SETTING, ORIGINAL_TEST_VERSION)
	var expected_version: String = load(RESOLVER_PATH).resolve()
	var export_plugin: EditorExportPlugin = load(EXPORT_PLUGIN_PATH).new()
	export_plugin._export_begin(PackedStringArray(), false, "", 0)
	if ProjectSettings.has_setting(AUTOLOAD_SETTING):
		export_plugin._export_end()
		_finish(original_value, original_version, "GitVersion autoload was not removed for export.")
		return
	if ProjectSettings.get_setting(VERSION_SETTING) != expected_version:
		export_plugin._export_end()
		_finish(original_value, original_version, "The resolved version was not set for export.")
		return
	export_plugin._export_end()
	if ProjectSettings.get_setting(AUTOLOAD_SETTING, null) != AUTOLOAD_VALUE:
		_finish(original_value, original_version, "GitVersion autoload was not restored after export.")
		return
	if ProjectSettings.get_setting(VERSION_SETTING) != ORIGINAL_TEST_VERSION:
		_finish(original_value, original_version, "The project version was not restored after export.")
		return

	ProjectSettings.set_setting(AUTOLOAD_SETTING, null)
	export_plugin._export_begin(PackedStringArray(), false, "", 0)
	if ProjectSettings.get_setting(VERSION_SETTING) != expected_version:
		export_plugin._export_end()
		_finish(original_value, original_version, "The version was not set when the autoload was absent.")
		return
	export_plugin._export_end()
	if ProjectSettings.has_setting(AUTOLOAD_SETTING) or ProjectSettings.get_setting(VERSION_SETTING) != ORIGINAL_TEST_VERSION:
		_finish(original_value, original_version, "Export cleanup did not restore the original settings.")
		return

	ProjectSettings.set_setting(AUTOLOAD_SETTING, OTHER_AUTOLOAD_VALUE)
	export_plugin._export_begin(PackedStringArray(), false, "", 0)
	if ProjectSettings.get_setting(AUTOLOAD_SETTING) != OTHER_AUTOLOAD_VALUE or ProjectSettings.get_setting(VERSION_SETTING) != expected_version:
		export_plugin._export_end()
		_finish(original_value, original_version, "Export did not preserve the unrelated autoload and set the version.")
		return
	export_plugin._export_end()
	if ProjectSettings.get_setting(AUTOLOAD_SETTING) != OTHER_AUTOLOAD_VALUE or ProjectSettings.get_setting(VERSION_SETTING) != ORIGINAL_TEST_VERSION:
		_finish(original_value, original_version, "Export cleanup changed the unrelated autoload or project version.")
		return

	ProjectSettings.set_setting(AUTOLOAD_SETTING, 42)
	export_plugin._export_begin(PackedStringArray(), false, "", 0)
	if ProjectSettings.get_setting(AUTOLOAD_SETTING) != 42 or ProjectSettings.get_setting(VERSION_SETTING) != expected_version:
		export_plugin._export_end()
		_finish(original_value, original_version, "Export did not preserve the invalid autoload and set the version.")
		return
	export_plugin._export_end()
	if ProjectSettings.get_setting(AUTOLOAD_SETTING) != 42 or ProjectSettings.get_setting(VERSION_SETTING) != ORIGINAL_TEST_VERSION:
		_finish(original_value, original_version, "Export cleanup changed the invalid autoload or project version.")
		return
	ProjectSettings.set_setting(AUTOLOAD_SETTING, OTHER_AUTOLOAD_VALUE)

	ProjectSettings.set_setting(VERSION_SETTING, null)
	if ProjectSettings.has_setting(VERSION_SETTING):
		_finish(original_value, original_version, "Could not remove the version setting for the export probe.")
		return
	export_plugin._export_begin(PackedStringArray(), false, "", 0)
	if not ProjectSettings.has_setting(VERSION_SETTING):
		export_plugin._export_end()
		_finish(original_value, original_version, "The export did not set a version when the setting was absent.")
		return
	export_plugin._export_end()
	if ProjectSettings.has_setting(VERSION_SETTING):
		_finish(original_value, original_version, "Export cleanup did not restore the absent version setting.")
		return
	_finish(original_value, original_version)


func _finish(original_value: Variant, original_version: Variant, error: String = "") -> void:
	ProjectSettings.set_setting(AUTOLOAD_SETTING, original_value)
	ProjectSettings.set_setting(VERSION_SETTING, original_version)
	if not error.is_empty():
		push_error(error)
		quit(1)
		return
	print("Git version export autoload probe passed.")
	quit()