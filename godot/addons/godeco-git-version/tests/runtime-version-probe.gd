extends SceneTree

const RESOLVER_PATH: String = "res://addons/godeco-git-version/scripts/version-resolver.gd"
const RUNTIME_VERSION_PATH: String = "res://addons/godeco-git-version/scripts/runtime-version.gd"
const VERSION_SETTING: String = "application/config/version"


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var original_version := String(ProjectSettings.get_setting(VERSION_SETTING, ""))
	var expected: String = load(RESOLVER_PATH).resolve()
	var runtime_version_script: Script = load(RUNTIME_VERSION_PATH)
	var runtime_version: Node = runtime_version_script.new()
	root.add_child(runtime_version)
	var actual := String(ProjectSettings.get_setting(VERSION_SETTING, ""))
	runtime_version.queue_free()
	ProjectSettings.set_setting(VERSION_SETTING, original_version)
	if actual != expected:
		push_error("Expected runtime version '%s', got '%s'." % [expected, actual])
		quit(1)
		return
	print("Runtime version probe passed.")
	quit()