extends SceneTree

const Resolver = preload("res://addons/godeco_git_version/scripts/version_resolver.gd")
const Builder = preload("res://addons/godeco_git_version/scripts/version_builder.gd")
const Config = preload("res://addons/godeco_git_version/scripts/git_version_config.gd")


func _initialize() -> void:
	var info := Resolver.parse_info("v1.2.3-4-gfd1afde-dirty", true)
	var config := Config.new()
	config.editor_format = "{version}-editor-{platform}+{commit}{dirty}"
	config.debug_format = "{version}-debug.{distance}+{commit}{dirty}"
	config.release_format = "{version}-beta"
	var cases: Array[Array] = [
		["editor", "windows", "1.2.3-editor-windows+fd1afde.dirty"],
		["debug", "linux", "1.2.3-debug.4+fd1afde.dirty"],
		["release", "web", "1.2.3-beta"],
	]
	for test_case: Array in cases:
		var actual: String = Builder.format_version(info, config, test_case[0], test_case[1])
		if actual != test_case[2]:
			push_error("Expected '%s', got '%s'." % [test_case[2], actual])
			quit(1)
			return
	var untagged := Resolver.parse_info("fd1afde", false)
	if untagged == null or untagged.has_tag or untagged.version != "0.0.0" or untagged.dirty:
		push_error("Untagged Git description was not resolved correctly.")
		quit(1)
		return
	if Builder.export_platform(PackedStringArray(["linux", "android"])) != "android" \
			or Builder.export_platform(PackedStringArray(["windows"])) != "windows":
		push_error("Export target platform was not resolved correctly.")
		quit(1)
		return
	var original_path: Variant = ProjectSettings.get_setting(Builder.CONFIG_PATH_SETTING, null)
	var original_legacy_path: Variant = ProjectSettings.get_setting(Builder.LEGACY_CONFIG_PATH_SETTING, null)
	ProjectSettings.set_setting(Builder.CONFIG_PATH_SETTING, null)
	ProjectSettings.set_setting(Builder.LEGACY_CONFIG_PATH_SETTING, "res://old-version-config.tres")
	var legacy_path: Variant = Builder.config_path_value()
	ProjectSettings.set_setting(Builder.CONFIG_PATH_SETTING, "res://new-version-config.tres")
	var new_path: Variant = Builder.config_path_value()
	var fallback: Config = Builder.load_config()
	ProjectSettings.set_setting(Builder.CONFIG_PATH_SETTING, original_path)
	ProjectSettings.set_setting(Builder.LEGACY_CONFIG_PATH_SETTING, original_legacy_path)
	if legacy_path != "res://old-version-config.tres" or new_path != "res://new-version-config.tres" or fallback == null:
		push_error("The Git Version config path did not preserve legacy settings or prefer the new setting.")
		quit(1)
		return
	print("Git version builder probe passed.")
	quit()
