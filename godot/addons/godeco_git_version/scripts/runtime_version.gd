extends Node

const Resolver := preload("res://addons/godeco_git_version/scripts/version_resolver.gd")
const Builder := preload("res://addons/godeco_git_version/scripts/version_builder.gd")
const VERSION_SETTING: String = "application/config/version"


func _enter_tree() -> void:
	var config := Builder.load_config()
	if config == null:
		return
	var info := Resolver.resolve_info()
	if info == null:
		return
	var full_version: String = Builder.format_version(info, config, "editor", OS.get_name().to_lower())
	if full_version.is_empty():
		return
	ProjectSettings.set_setting(VERSION_SETTING, info.version)
	ProjectSettings.set_setting(Builder.FULL_VERSION_SETTING, full_version)
