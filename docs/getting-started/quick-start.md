---
title: Quick Start
description: Install Godeco Git Version and display your project's version.
---

You need a Godot project inside a Git repository with at least one commit, and Git must be available to Godot.

<!-- godeco:steps -->

1. **Install the addon**

   Copy the addon's `addons/godeco_git_version` folder into your project's `addons` folder.

2. **Enable the plugin**

   Open **Project > Project Settings > Plugins** and enable **Godeco Git Version**. The plugin registers the `GodecoGitVersion` autoload.

3. **Run your project**

   When the project starts from the editor, the addon reads the Git repository containing your project and sets the version values for the running game.

4. **Read the display version**

   Read the formatted value from Project Settings wherever your UI displays the version:

   ```gdscript
   var value: Variant = ProjectSettings.get_setting("godeco/git_version/full_version", "")
   if value is String and not value.is_empty():
       print(value)
   else:
       push_warning("The Git display version is unavailable.")
   ```

Without a matching version tag, the numeric version starts at `0.0.0`. See [Git Versioning](../versioning/git-versioning.md) for tag and working-tree behavior.
