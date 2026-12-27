extends SceneTree

const PROBE_DIRECTORY: String = "res://addons/godeco_git_version/tests"
const PROBE_TIMEOUT_SECONDS: float = 60.0


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var directory := DirAccess.open(PROBE_DIRECTORY)
	if directory == null:
		_fail("Could not open %s." % PROBE_DIRECTORY)
		return
	var probes: PackedStringArray = []
	for file_name: String in directory.get_files():
		if file_name.ends_with("-probe.gd"):
			probes.append(file_name)
	probes.sort()

	var failed: PackedStringArray = []
	for probe: String in probes:
		var arguments: PackedStringArray = ["--headless"]
		if probe == "export_autoload_probe.gd":
			arguments.append("--editor")
		arguments.append_array([
			"--path", ProjectSettings.globalize_path("res://"),
			"--script", PROBE_DIRECTORY.path_join(probe),
		])
		var process_id: int = OS.create_process(OS.get_executable_path(), arguments, false)
		if process_id < 0:
			failed.append(probe)
			print("FAIL: Could not start %s" % probe)
			continue
		var deadline_msec := Time.get_ticks_msec() + int(PROBE_TIMEOUT_SECONDS * 1000.0)
		var timed_out := false
		while OS.is_process_running(process_id):
			if Time.get_ticks_msec() >= deadline_msec:
				timed_out = true
				OS.kill(process_id)
				break
			await create_timer(0.05).timeout
		if timed_out:
			failed.append(probe)
			print("FAIL: %s timed out after %.0f seconds" % [probe, PROBE_TIMEOUT_SECONDS])
		elif OS.get_process_exit_code(process_id) == 0:
			print("PASS: %s" % probe)
		else:
			failed.append(probe)
			print("FAIL: %s exited with code %d" % [probe, OS.get_process_exit_code(process_id)])
	if failed.is_empty():
		quit()
	else:
		_fail("Godeco Git Version probes failed: %s" % ", ".join(failed))


func _fail(message: String) -> void:
	push_error(message)
	quit(1)