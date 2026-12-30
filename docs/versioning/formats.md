---
title: Version Formats
description: Configure display versions for editor runs and exports.
---

## Create a configuration

Copy `res://addons/godeco_git_version/default.config.tres` to `res://godeco_git_version.config.tres` and edit the copy in the Inspector. To use another resource, set **Godecosystem > Git Version > Config Path** in Project Settings.

If the configured resource is missing, the addon warns and uses its bundled default. An existing resource must be a `GodecoGitVersionConfig`. The current `godecosystem/git_version/config_path` setting takes precedence over the legacy `godeco/git_version/config_path` setting.

## Format fields

| Property | Default |
| --- | --- |
| `editor_format` | `{version}-{platform}[editor]+{commit}{dirty}` |
| `debug_format` | `{version}-{platform}[debug]+{commit}{dirty}` |
| `release_format` | `{version}-{platform}+{commit}` |

Editor runs use the editor format and host platform. Exports use the debug or release format and the target platform. For example, an editor run might display `1.2.3-windows[editor]+fd1afde`.

## Placeholders

| Placeholder | Value |
| --- | --- |
| `{version}` | Numeric version from the tag, or `0.0.0` |
| `{commit}` | Abbreviated Git commit hash |
| `{platform}` | Host or export target platform |
| `{distance}` | Commits since the resolved tag |
| `{dirty}` | `.dirty` for tracked changes, otherwise empty |

Formats are display strings, not automatically validated semantic versions. Empty formats and unknown or malformed placeholders are errors.

> [!NOTE]
> The default release format does not include `{dirty}` or `{distance}`. Release exports still warn about a dirty tree or commits after a tag.
