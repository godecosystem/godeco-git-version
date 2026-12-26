extends SceneTree

const Resolver = preload("res://addons/godeco-git-version/scripts/version-resolver.gd")
const Builder = preload("res://addons/godeco-git-version/scripts/version-builder.gd")
const RuntimeVersion = preload("res://addons/godeco-git-version/scripts/runtime-version.gd")
const VERSION_SETTING: String = "application/config/version"


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var original_version: Variant = ProjectSettings.get_setting(VERSION_SETTING, null)
	var original_full: Variant = ProjectSettings.get_setting(Builder.FULL_VERSION_SETTING, null)
	var info := Resolver.resolve_info()
	var config := Builder.load_config()
	if info == null or config == null:
		push_error("Could not resolve runtime test configuration.")
		quit(1)
		return
	var expected: String = Builder.format_version(info, config, "editor", OS.get_name().to_lower())
	var runtime_version := RuntimeVersion.new()
	root.add_child(runtime_version)
	var actual: Variant = ProjectSettings.get_setting(Builder.FULL_VERSION_SETTING, null)
	var numeric: Variant = ProjectSettings.get_setting(VERSION_SETTING, null)
	runtime_version.queue_free()
	ProjectSettings.set_setting(VERSION_SETTING, original_version)
	ProjectSettings.set_setting(Builder.FULL_VERSION_SETTING, original_full)
	if actual != expected or numeric != info.version:
		push_error("Expected runtime versions '%s' and '%s', got '%s' and '%s'." % [
			expected, info.version, actual, numeric,
		])
		quit(1)
		return
	print("Runtime version probe passed.")
	quit()
