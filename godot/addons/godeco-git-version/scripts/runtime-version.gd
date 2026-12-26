extends Node

const Resolver := preload("res://addons/godeco-git-version/scripts/version-resolver.gd")
const VERSION_SETTING: String = "application/config/version"


func _enter_tree() -> void:
	ProjectSettings.set_setting(VERSION_SETTING, Resolver.resolve())
