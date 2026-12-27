@tool
extends RefCounted

const Config = preload("res://addons/godeco_git_version/scripts/git_version_config.gd")
const Resolver = preload("res://addons/godeco_git_version/scripts/version_resolver.gd")
const CONFIG_PATH_SETTING: String = "godecosystem/git_version/config_path"
const LEGACY_CONFIG_PATH_SETTING: String = "godeco/git_version/config_path"
const DEFAULT_CONFIG_PATH: String = "res://godeco_git_version.config.tres"
const FALLBACK_CONFIG_PATH: String = "res://addons/godeco_git_version/default.config.tres"
const FULL_VERSION_SETTING: String = "godeco/git_version/full_version"


static func config_path_value() -> Variant:
	if ProjectSettings.has_setting(CONFIG_PATH_SETTING):
		return ProjectSettings.get_setting(CONFIG_PATH_SETTING)
	return ProjectSettings.get_setting(LEGACY_CONFIG_PATH_SETTING, DEFAULT_CONFIG_PATH)


static func load_config() -> Config:
	var value: Variant = config_path_value()
	if not value is String or value.is_empty():
		push_error("Git Version: config_path must be a non-empty resource path.")
		return null
	if not ResourceLoader.exists(value):
		push_warning("Git Version: configuration not found at '%s'; using '%s'." % [
			value, FALLBACK_CONFIG_PATH,
		])
		value = FALLBACK_CONFIG_PATH
	var config: Config = load(value) as Config
	if config == null:
		push_error("Git Version: configuration must be a GodecoGitVersionConfig: %s" % value)
	return config


static func format_version(
	info: Resolver.GodecoVersionInfo,
	config: Config,
	build: String,
	platform: String
) -> String:
	var template: String
	match build:
		"editor":
			template = config.editor_format
		"debug":
			template = config.debug_format
		"release":
			template = config.release_format
		_:
			push_error("Git Version: unknown build type '%s'." % build)
			return ""
	if template.is_empty():
		push_error("Git Version: the %s format is empty." % build)
		return ""
	if template.contains("{platform}") and platform.is_empty():
		push_error("Git Version: could not determine the target platform.")
		return ""
	var values: Dictionary[String, String] = {
		"version": info.version,
		"commit": info.commit,
		"platform": platform,
		"distance": str(info.distance),
		"dirty": ".dirty" if info.dirty else "",
	}
	for key: String in values:
		template = template.replace("{%s}" % key, values[key])
	if template.contains("{") or template.contains("}"):
		push_error("Git Version: the %s format contains an unknown or malformed placeholder." % build)
		return ""
	if template.is_empty():
		push_error("Git Version: the %s format produced an empty version." % build)
		return ""
	return template


static func export_platform(features: PackedStringArray) -> String:
	for platform: String in ["web", "android", "visionos", "ios", "windows", "macos", "linux", "bsd"]:
		if features.has(platform):
			return platform
	return ""
