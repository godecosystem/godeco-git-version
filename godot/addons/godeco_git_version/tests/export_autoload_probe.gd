extends SceneTree

const Resolver = preload("res://addons/godeco_git_version/scripts/version_resolver.gd")
const Builder = preload("res://addons/godeco_git_version/scripts/version_builder.gd")
const ExportPlugin = preload("res://addons/godeco_git_version/scripts/version_export_plugin.gd")
const AUTOLOAD_SETTING: String = "autoload/GodecoGitVersion"
const AUTOLOAD_VALUE: String = "*res://addons/godeco_git_version/scripts/runtime_version.gd"
const OTHER_AUTOLOAD_VALUE: String = "*res://other-runtime.gd"
const VERSION_SETTING: String = "application/config/version"


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var originals: Dictionary = {}
	for setting: String in [AUTOLOAD_SETTING, VERSION_SETTING, Builder.FULL_VERSION_SETTING]:
		originals[setting] = ProjectSettings.get_setting(setting, null)
	var info := Resolver.resolve_info()
	var config := Builder.load_config()
	if info == null or config == null:
		_finish(originals, "Could not resolve export test configuration.")
		return
	var export_plugin := ExportPlugin.new()
	for debug: bool in [true, false]:
		var build: String = "debug" if debug else "release"
		var expected: String = Builder.format_version(info, config, build, "windows")
		ProjectSettings.set_setting(AUTOLOAD_SETTING, AUTOLOAD_VALUE)
		ProjectSettings.set_setting(VERSION_SETTING, "9.9.9")
		ProjectSettings.set_setting(Builder.FULL_VERSION_SETTING, "original")
		export_plugin._export_begin(PackedStringArray(["windows"]), debug, "", 0)
		var valid: bool = (
			not ProjectSettings.has_setting(AUTOLOAD_SETTING)
			and ProjectSettings.get_setting(VERSION_SETTING) == info.version
			and ProjectSettings.get_setting(Builder.FULL_VERSION_SETTING) == expected
		)
		export_plugin._export_end()
		if not valid:
			_finish(originals, "%s export did not set the expected values." % build)
			return
		if ProjectSettings.get_setting(AUTOLOAD_SETTING) != AUTOLOAD_VALUE \
				or ProjectSettings.get_setting(VERSION_SETTING) != "9.9.9" \
				or ProjectSettings.get_setting(Builder.FULL_VERSION_SETTING) != "original":
			_finish(originals, "%s export did not restore existing settings." % build)
			return

	ProjectSettings.set_setting(AUTOLOAD_SETTING, OTHER_AUTOLOAD_VALUE)
	ProjectSettings.set_setting(VERSION_SETTING, null)
	ProjectSettings.set_setting(Builder.FULL_VERSION_SETTING, null)
	export_plugin._export_begin(PackedStringArray(["linux"]), true, "", 0)
	export_plugin._export_end()
	if ProjectSettings.get_setting(AUTOLOAD_SETTING) != OTHER_AUTOLOAD_VALUE \
			or ProjectSettings.has_setting(VERSION_SETTING) \
			or ProjectSettings.has_setting(Builder.FULL_VERSION_SETTING):
		_finish(originals, "Export cleanup did not restore absent settings or the unrelated autoload.")
		return

	ProjectSettings.set_setting(AUTOLOAD_SETTING, null)
	export_plugin._export_begin(PackedStringArray(["windows"]), true, "", 0)
	export_plugin._export_end()
	if ProjectSettings.has_setting(AUTOLOAD_SETTING) \
			or ProjectSettings.has_setting(VERSION_SETTING) \
			or ProjectSettings.has_setting(Builder.FULL_VERSION_SETTING):
		_finish(originals, "Export cleanup did not preserve absent settings.")
		return
	_finish(originals)


func _finish(originals: Dictionary, error: String = "") -> void:
	for setting: String in originals:
		ProjectSettings.set_setting(setting, originals[setting])
	if not error.is_empty():
		push_error(error)
		quit(1)
		return
	print("Git version export autoload probe passed.")
	quit()
