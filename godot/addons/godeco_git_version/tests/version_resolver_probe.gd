extends SceneTree

const RESOLVER_PATH: String = "res://addons/godeco_git_version/scripts/version_resolver.gd"


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var resolver: Script = load(RESOLVER_PATH)
	var cases: Array[Array] = [
		["v1.2.3-0-gabc1234", "1.2.3"],
		["v1.2.3-4-gabc1234", "1.2.3-dev.4+abc1234"],
		["v1.2.3-4-gabc1234-dirty", "1.2.3-dev.4+abc1234.dirty"],
		["v1.2.3-0-gabc1234-dirty", "1.2.3-dev.0+abc1234.dirty"],
		["1.2.3-4-gabc1234", ""],
		["v1.2-4-gabc1234", ""],
	]
	for test_case: Array in cases:
		var actual: String = resolver.parse_describe(test_case[0])
		if actual != test_case[1]:
			push_error("Expected '%s' from '%s', got '%s'." % [
				test_case[1], test_case[0], actual,
			])
			quit(1)
			return
	var untagged_cases: Array[Array] = [
		["abc1234", "0.0.0-dev+abc1234"],
		["abc1234-dirty", "0.0.0-dev+abc1234.dirty"],
		["fatal: not a git repository", ""],
		["abc1234-invalid", ""],
	]
	for test_case: Array in untagged_cases:
		var actual: String = resolver.parse_untagged(test_case[0])
		if actual != test_case[1]:
			push_error("Expected '%s' from untagged description '%s', got '%s'." % [
				test_case[1], test_case[0], actual,
			])
			quit(1)
			return
	print("Git version resolver probe passed.")
	quit()