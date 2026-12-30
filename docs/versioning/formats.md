---
title: Version Formats
description: Customize how your game's version label looks in the editor and in exported builds.
---

## Configuration file

Godeco Git Version expects a project-owned `GodecoGitVersionConfig` resource (by default at `res://godeco_git_version.config.tres`) so you can control how your version label looks in the editor and in exported builds.

<!-- godeco:steps -->

1. **Create or copy the configuration file**

   In Godot's **FileSystem** dock, create a new `GodecoGitVersionConfig` resource and save it as `res://godeco_git_version.config.tres`—or copy `res://addons/godeco_git_version/default.config.tres` there. Keeping your file outside `addons/godeco_git_version` stops addon updates from overwriting your settings.

2. **Edit the formats in the Inspector**

   Open `res://godeco_git_version.config.tres` in Godot and edit any of the three format fields in the Inspector.

3. **Change the file location if you prefer another folder**

   If you prefer to keep the file somewhere else, open **Project > Project Settings** (turn on **Advanced Settings** if needed) and set **Godecosystem > Git Version > Config Path** (`godecosystem/git_version/config_path`) to your `.tres` or `.res` file.

> [!NOTE]
> If the configured file is missing, the addon logs a warning and falls back to its bundled default (`res://addons/godeco_git_version/default.config.tres`). Any custom resource must use the `GodecoGitVersionConfig` type. If both `godecosystem/git_version/config_path` and the older `godeco/git_version/config_path` setting exist, `godecosystem/git_version/config_path` is used first.

## Build type formats

The configuration resource has a separate display format for editor runs, debug exports, and release exports:

| Property | Used when | Default format | Example |
| --- | --- | --- | --- |
| `editor_format` | Running from the Godot editor | `{version}-{platform}[editor]+{commit}{dirty}` | `1.2.3-windows[editor]+fd1afde` |
| `debug_format` | Exporting a debug build | `{version}-{platform}[debug]+{commit}{dirty}` | `1.2.3-windows[debug]+fd1afde` |
| `release_format` | Exporting a release build | `{version}-{platform}+{commit}` | `1.2.3-windows+fd1afde` |

Editor runs use your computer's platform (such as `windows`, `macos`, or `linux`). Exports use the platform you are exporting for (`web`, `android`, `visionos`, `ios`, `windows`, `macos`, `linux`, or `bsd`).

## Format placeholders

Placeholders are words inside curly braces that the addon replaces with live details from Git and Godot:

| Placeholder | Replaced with | Example |
| --- | --- | --- |
| `{version}` | Numeric version from the latest `vMAJOR.MINOR.PATCH` tag, or `0.0.0` | `1.2.3` |
| `{commit}` | Short Git commit ID | `fd1afde` |
| `{platform}` | Your computer's platform in the editor, or the export target platform | `windows` |
| `{distance}` | Number of commits since the latest matching version tag | `4` |
| `{dirty}` | `.dirty` when tracked files have uncommitted edits, otherwise empty | `.dirty` |

Formats are plain display text—the addon does not check whether the result follows Semantic Versioning rules. However, leaving a format empty, using an unknown placeholder, or typing an unmatched `{` or `}` causes an error.

> [!NOTE]
> The default release format leaves out `{dirty}` and `{distance}` to keep player-facing labels clean. Release exports still warn in Godot's Output panel if tracked files have uncommitted edits or if there are commits after the latest version tag.
