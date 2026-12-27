@tool
## Formats applied to Git-derived versions for each build type.
class_name GodecoGitVersionConfig
extends Resource

## Display format when running the project from the editor.
@export var editor_format: String = "{version}-{platform}[editor]+{commit}{dirty}"

## Display format for debug exports.
@export var debug_format: String = "{version}-{platform}[debug]+{commit}{dirty}"

## Display format for release exports.
@export var release_format: String = "{version}-{platform}+{commit}"
