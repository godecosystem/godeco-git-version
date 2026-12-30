---
title: Quick Start
description: Install Godeco Git Version and display your project's version in-game.
---

## Requirements

- A Godot 4.8 project inside a Git repository with at least one commit.
- Git installed and available to Godot.
- The `addons/godeco_git_version` folder from the addon.

## Install and show your version

<!-- godeco:steps -->

1. **Copy the addon into your project**

   Copy the `addons/godeco_git_version` folder into your project's `addons` folder.

2. **Enable the plugin**

   In Godot, open **Project > Project Settings > Plugins** and enable **Godeco Git Version**.

   Enabling the plugin adds a `GodecoGitVersion` autoload (a script Godot starts automatically when your game runs), turns on the addon's export helper, and adds the `godecosystem/git_version/config_path` Project Setting.

3. **Create your Git Version config file**

   In Godot's **FileSystem** dock, create a new `GodecoGitVersionConfig` resource and save it at `res://godeco_git_version.config.tres` (or copy `res://addons/godeco_git_version/default.config.tres` there).

   Keep this file outside `addons/godeco_git_version/` so addon updates never overwrite your formats. To store it in another folder, open **Project > Project Settings** (turn on **Advanced Settings** if needed) and set **Godecosystem > Git Version > Config Path** (`godecosystem/git_version/config_path`) to the new path.

4. **Display the version on a `Label` node**

   Add a `Label` node to a scene (such as your title screen or HUD) and attach this script to read `godeco/git_version/full_version` from `ProjectSettings`:

   ```gdscript title="version_label.gd"
   extends Label


   func _ready() -> void:
       var display_version: Variant = ProjectSettings.get_setting("godeco/git_version/full_version", "")
       if display_version is String and not display_version.is_empty():
           text = display_version
       else:
           text = "Version unavailable"
           push_warning("The Git display version is unavailable.")
   ```

5. **Run the project from the editor**

   Press Play in Godot. The addon reads your project's Git repository and fills in both version settings for the running game without changing your saved `project.godot` file.

   Your `Label` should now display a build string such as `0.0.0-windows[editor]+fd1afde`.

## Why it starts with 0.0.0

> [!TIP]
> Seeing `0.0.0` is normal if your Git repository does not have a version tag like `v1.0.0` yet.

Read [Git Versioning](../versioning/git-versioning.md) to learn how tags, commits, and uncommitted edits affect your version, or visit [Version Formats](../versioning/formats.md) to customize what the label shows.
